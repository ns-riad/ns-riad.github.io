---
layout: page
title: Multimodal Headway Estimation in CARLA + ROS 2
description: A camera–LiDAR simulation pipeline in CARLA and ROS 2, and a lightweight fusion model that stays accurate when one sensor degrades.
img: assets/img/projects/carla_ros2/card.jpg
importance: 1
category: research
writeup: true
related_publications: true
github: https://github.com/nsriad/carla_ros2_simulation
code_label: Code (CARLA + ROS 2)
facts:
  - { label: Tools, value: "CARLA 0.9.16 · ROS 2 Humble · PyTorch · ONNX" }
  - { label: Sensors, value: "RGB camera · 32-channel LiDAR · IMU · GNSS" }
  - { label: Estimators, value: "LiDAR · Camera (YOLO + depth) · Learned fusion" }
  - { label: Faults studied, value: "Dropout · Noise · Drift" }
  - { label: Goal, value: "**Headway that degrades gracefully** when a sensor fails", highlight: true }
  - { label: Status, value: "Paper **under review**; follow-up work ongoing" }
---

{% include site/project_parts/facts.liquid %}

{% include site/project_parts/sectionnav.liquid %}

Car-following controllers need a reliable estimate of the gap, the **headway**, to the vehicle ahead. Cameras struggle in poor light, and LiDAR returns get sparse at range or vanish when the leader leaves the sensor's view. A robust estimate should fuse both and **degrade gracefully** when one of them fails. This project builds a simulation pipeline to study that, and a lightweight fusion model that runs online in ROS 2 {% cite shakib2026iccps shakib2026fusion %}.

## The setup

An ego vehicle (Tesla Model 3) follows a leader (Lincoln MKZ) in CARLA, running in synchronous mode at 10 Hz and bridged to ROS 2. The ego carries a front RGB camera, a 32-channel roof LiDAR, an IMU and GNSS. The simulator knows both vehicles' exact positions, so the **true headway** is available at every step:

$$
d(t) = \lVert P_E(t) - P_L(t) \rVert_2 - \delta_v
$$

<div class="pj-where" markdown="1">
- $$P_E(t), P_L(t)$$: positions of the ego and leader vehicle centres at time $$t$$
- $$\delta_v$$: sum of the two vehicles' half-lengths, so $$d(t)$$ is bumper-to-bumper spacing
- $$d_i = d(t_i)$$: the sampled headway at step $$i$$, used as training target and test reference
</div>

On a real road $$d_i$$ cannot be measured directly. In simulation it is exact, which makes every estimator measurable in metres.

{% include site/project_parts/figure.liquid src="/assets/img/projects/carla_ros2/system_overview.webp" n=1 width=920 caption="Pipeline. CARLA streams LiDAR and camera data at 10 Hz. Each sensor has its own headway estimator, both publish to a ROS 2 fusion node, and a small neural network combines them. Faults are injected on the two readings just before fusion; the simulator's ground truth is used for training and evaluation." %}

## Two estimators

### LiDAR

The point cloud is cropped to a box in front of the ego (the lane ahead, at bumper height), which leaves mostly points on the leader's rear. Headway is the horizontal distance to the closest of them:

$$
\hat d^{L}_i = \min_{p \in \mathcal R_i} \sqrt{x_p^2 + y_p^2} \; - \; c_L
$$

<div class="pj-where" markdown="1">
- $$\mathcal R_i$$: LiDAR points inside the region of interest at frame $$i$$
- $$x_p, y_p$$: forward and lateral coordinates of point $$p$$ (height is ignored: headway lies in the road plane)
- $$c_L$$: fixed offset from the sensor to the ego's front bumper
- an empty region gives no reading
</div>

### Camera

A YOLO detector finds the leader, and a monocular depth network gives a per-pixel depth map. The raw distance $$d^{C}_i$$ is the median depth in a small patch at the bottom centre of the leader's box. Monocular depth carries a systematic scale bias outside its training domain, so an affine calibration fitted on a small share of frames corrects it:

$$
\tilde d^{C}_i = a\, d^{C}_i + b
$$

<div class="pj-where" markdown="1">
- $$d^{C}_i$$: raw camera distance (patch median of the depth map)
- $$a, b$$: scale and offset, fitted by ordinary least squares against ground truth
- $$\tilde d^{C}_i$$: calibrated camera headway
</div>

{% include site/project_parts/figure.liquid src="/assets/img/projects/carla_ros2/camera_pipeline.webp" n=2 caption="Camera pipeline on one frame. Top: raw image and the detected leader. Bottom: depth maps from a small and a large depth model (red is near, blue is far)." %}

{% include site/project_parts/figure.liquid src="/assets/img/projects/carla_ros2/calibration.webp" n=3 caption="Camera estimate against ground truth before and after calibration (dashed line = perfect estimate). The affine map removes the constant offset but not the frame-to-frame spread, which is why the camera alone is the weaker sensor." %}

### Missing readings

Either sensor can fail to produce a value: an empty LiDAR region, a frame with no detection, or a dropped message. Each raw estimate is therefore

$$
\hat d^{m}_i =
\begin{cases}
g_m(d_i) + \epsilon^{m}_i, & \text{if a reading is available} \\
-1, & \text{otherwise}
\end{cases}
$$

<div class="pj-where" markdown="1">
- $$m \in \{C, L\}$$: the modality, camera ($$C$$) or LiDAR ($$L$$)
- $$g_m(\cdot)$$: the sensor's response: close to identity for LiDAR, affine for the camera
- $$\epsilon^{m}_i$$: residual measurement error
- $$-1$$: a sentinel; headway is never negative, so it tells the fusion model "no reading"
</div>

## Sensor faults

To study degraded sensing, three corruption operators act on a clean reading sequence $$x_i$$:

$$
\Psi_\sigma(x_i) = x_i + \varepsilon_i,\quad \varepsilon_i \sim \mathcal N(0, \sigma^2)
$$

$$
\Gamma_\beta(x_i; t_i) = x_i + t_i\,\beta
$$

$$
\Phi_p(x_i, v_i) =
\begin{cases}
(-1,\, 0) & \text{with probability } p, \text{ if } v_i = 1 \\
(x_i,\, v_i) & \text{otherwise}
\end{cases}
$$

<div class="pj-where" markdown="1">
- $$\Psi_\sigma$$: **noise**, zero-mean Gaussian with standard deviation $$\sigma$$
- $$\Gamma_\beta$$: **drift**, a bias that grows linearly to $$\beta$$ by the end of a run ($$t_i$$ is normalized time, 0 to 1)
- $$\Phi_p$$: **dropout**, removes each valid reading with probability $$p$$
- $$v_i$$: validity flag (1 = real reading); already-missing samples are never overwritten
</div>

{% include site/project_parts/figure.liquid src="/assets/img/projects/carla_ros2/fault_types.webp" n=4 caption="The three faults on a synthetic headway signal: (a) nominal, (b) dropout, (c) noise, (d) drift. The gray line is the clean signal." %}

Faults can hit the LiDAR, the camera or both, alone or combined, and every draw is seeded so runs are reproducible.

## Fusion

The fusion model maps the two readings to one headway, $$f_\theta : \mathbb R^2 \to \mathbb R$$, and is trained by empirical risk minimization:

$$
\hat d_i = f_\theta\big(\tilde d^{C}_i,\, \hat d^{L}_i\big)
$$

$$
\theta^* = \arg\min_\theta \frac{1}{N_{\text{train}}} \sum_{i=1}^{N_{\text{train}}} L\big(f_\theta(\tilde d^{C}_i, \hat d^{L}_i),\, d_i\big)
$$

<div class="pj-where" markdown="1">
- $$f_\theta$$: the fusion model with parameters $$\theta$$
- $$L(\hat y, y)$$: training loss (mean squared error); $$N_{\text{train}}$$: number of training frames
- $$\hat d_i$$: fused headway, always a valid prediction even when an input is $$-1$$
</div>

Two choices of $$f_\theta$$ are compared: a **linear least-squares** combination, the classical way to merge two estimates of one quantity, and a **small neural network** with two hidden layers that can combine them nonlinearly, for example by learning to ignore a reading that is missing or implausible. The network is small enough to run inside the 10 Hz loop.

## Offline and online

Accuracy is measured with mean absolute error and root mean squared error against $$d_i$$, for each fault condition separately, and compared with each sensor alone. The same pipeline also runs **live in ROS 2**, where timing matters as much as accuracy:

$$
\tau_i = \big\lvert t_{\text{publish}}(i) - t_{\text{gt}}(i) \big\rvert
$$

<div class="pj-where" markdown="1">
- $$t_{\text{publish}}(i)$$: when the fused estimate for frame $$i$$ is published
- $$t_{\text{gt}}(i)$$: timestamp of the ground-truth sample it is compared with
- $$\tau_i$$: staleness; a late estimate is of little use to a controller even if it is accurate
</div>

Running live shaped the design: the first depth network was accurate but far too slow for the loop, so it was replaced by a much faster one, trading a little camera accuracy for estimates that arrive on time.

<div class="pj-fig-row">
{% include site/project_parts/figure.liquid src="https://raw.githubusercontent.com/nsriad/carla_ros2_simulation/HEAD/asset/lidar_headway_timelapse.gif" n=5 caption="LiDAR region-of-interest headway estimate as the leader moves." %}
{% include site/project_parts/figure.liquid src="/assets/img/projects/carla_ros2/straight_space_headway.webp" n=6 caption="Straight road, stop-and-go leader: the LiDAR estimate $$\hat d$$ (dashed) lies on top of the ground truth $$d_{\text{gt}}$$." %}
</div>

## Takeaways

- The two sensors fail in different ways, and a **small learned fusion model** can exploit that, beating either sensor alone in most conditions.
- **Missing readings** are handled well; **noise and slow drift** are harder, because nothing marks a drifting reading as wrong.
- **Offline accuracy is not enough**: latency and live timing change which models are usable.
- A reproducible CARLA + ROS 2 pipeline makes sensor-degradation studies repeatable. This work feeds my doctoral research on reliable multimodal learning under degraded sensing.

More previews, including camera views on the straight road and in Town04, are in the [repository README](https://github.com/nsriad/carla_ros2_simulation).

{% include site/lightbox.liquid %}
