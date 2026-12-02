---
layout: page
title: Multimodal Headway Estimation in CARLA + ROS 2
description: A camera–LiDAR simulation pipeline in CARLA and ROS 2, and a lightweight fusion model that stays accurate when one sensor degrades.
img: assets/img/projects/carla_ros2.jpg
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
  - { label: Goal, value: "**Headway that degrades gracefully** when a sensor fails", highlight: true }
  - { label: Status, value: "Paper **submitted to ICCPS**" }
---

{% include site/project_parts/facts.liquid %}

{% include site/project_parts/sectionnav.liquid %}

Car-following controllers need a reliable estimate of the gap, the **headway**, to the vehicle ahead. Cameras struggle in poor light, and LiDAR returns get sparse at range. A robust estimate should fuse both and **degrade gracefully** when one of them fails. This project builds the simulation pipeline to study that, and a fusion model that runs in real time {% cite shakib2026iccps shakib2026fusion %}.

## The setup

- **Scenario:** an ego Tesla Model 3 follows a Lincoln MKZ leader along a 1 km route. The leader can run stop-and-go waves on a custom straight road or in Town04.
- **Sensors:** a front RGB camera, a 32-channel roof LiDAR, IMU and GNSS, all synchronized and logged with ground truth.
- **Ego controller:** a PID loop that tracks a desired gap,

$$
u(t) = K_p\, e(t) + K_i \int_0^t e(\tau)\, d\tau + K_d\, \frac{de(t)}{dt},
\qquad e(t) = d(t) - d_{\text{ref}} .
$$

<div class="pj-where" markdown="1">
- $$d(t)$$: measured headway to the leader; $$d_{\text{ref}}$$: desired headway; $$e(t)$$: gap error
- $$u(t)$$: throttle/brake command sent to the ego vehicle
- $$K_p, K_i, K_d$$: proportional, integral and derivative gains
</div>

- **One-command runs:** `run_simulation.sh` starts the CARLA server, the ROS 2 bridge and live `rqt_plot` traces, then shuts everything down in order.

{% include site/project_parts/figure.liquid src="/assets/img/projects/carla_ros2/acceleration.webp" n=1 caption="Ego acceleration in a stop-and-go run: forward $$a_x$$ (purple) shows hard braking whenever the leader stops; lateral $$a_y$$ (green) stays small." %}

## Three estimators

Each runs as its own ROS 2 node, so they can be compared side by side on the same drive:

1. **LiDAR:** 3-D region-of-interest filtering around the lane ahead, then the radial distance to the leader.
2. **Camera:** YOLO vehicle detection plus a monocular depth model. The raw depth inside the detected box is corrected with an affine calibration fitted offline against ground truth:

$$
d_{\text{camera}} = a\, \hat z + b
$$

<div class="pj-where" markdown="1">
- $$\hat z$$: depth predicted by the monocular model at the leader's bounding box
- $$a, b$$: scale and offset, fitted offline on logged drives where the true headway is known
</div>

3. **Fusion:** a small MLP, trained offline and exported to ONNX, that combines both readings in real time.

<div class="pj-fig-row">
{% include site/project_parts/figure.liquid src="https://raw.githubusercontent.com/nsriad/carla_ros2_simulation/HEAD/asset/lidar_headway_timelapse.gif" n=2 caption="LiDAR region-of-interest headway estimate as the leader moves." %}
{% include site/project_parts/figure.liquid src="/assets/img/projects/carla_ros2/straight_space_headway.webp" n=3 caption="Straight road, stop-and-go leader: the LiDAR estimate $$\hat d$$ (dashed) lies on top of the ground truth $$d_{\text{gt}}$$." %}
</div>

{% include site/project_parts/figure.liquid src="https://raw.githubusercontent.com/nsriad/carla_ros2_simulation/HEAD/asset/town04_space_headway.png" n=4 caption="Estimated against ground-truth space headway on the Town04 highway." %}

## Why fusion

The fused estimate is learned from both sensors' readings,

$$
\hat d = f_\theta\big(d_{\text{lidar}},\, d_{\text{camera}}\big),
$$

<div class="pj-where" markdown="1">
- $$d_{\text{lidar}}, d_{\text{camera}}$$: headway from the LiDAR and camera estimators above
- $$f_\theta$$: the small MLP; $$\theta$$: its weights, trained offline against ground-truth headway
- $$\hat d$$: fused headway passed to the controller
</div>

The aim is that when one input becomes unreliable (darkness, sparse returns, occlusion), the estimate stays usable instead of failing outright. The full degradation-aware design is in the submitted ICCPS paper. Keeping the network small makes it fast enough for the control loop.

## Takeaways

- A reproducible CARLA + ROS 2 pipeline makes sensor-degradation studies repeatable.
- Lightweight learned fusion can run in real time alongside the controller.
- This work feeds my doctoral research on reliable multimodal learning under missing sensing.

More previews, including camera views on the straight road and in Town04, are in the [repository README](https://github.com/nsriad/carla_ros2_simulation).

{% include site/lightbox.liquid %}
