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

Car-following controllers need a reliable estimate of the gap, the **headway**, to the vehicle ahead. Cameras struggle in poor light, and LiDAR returns get sparse at range. A robust estimate should fuse both and **degrade gracefully** when one of them fails. This project builds the simulation pipeline to study that, and a fusion model that runs in real time.

## The setup

- **Scenario:** an ego Tesla Model 3 follows a Lincoln MKZ leader along a 1 km route. The ego uses a PID gap-tracking controller; the leader can run stop-and-go waves on a custom straight road or in Town04.
- **Sensors:** a front RGB camera, a 32-channel roof LiDAR, IMU and GNSS, all synchronized and logged with ground truth.
- **One-command runs:** `run_simulation.sh` starts the CARLA server, the ROS 2 bridge and live `rqt_plot` traces, then shuts everything down in order.

## Three estimators

Each runs as its own ROS 2 node, so they can be compared side by side on the same drive:

1. **LiDAR:** 3-D region-of-interest filtering around the lane ahead, then the radial distance to the leader.
2. **Camera:** YOLO vehicle detection plus a monocular depth model, with an affine calibration fitted offline.
3. **Fusion:** a small MLP, trained offline and exported to ONNX, that combines both readings in real time.

<div class="row mt-3">
  <div class="col-sm-6 mt-3 mt-md-0">
    <img class="img-fluid rounded z-depth-1" src="https://raw.githubusercontent.com/nsriad/carla_ros2_simulation/HEAD/asset/lidar_headway_timelapse.gif" alt="LiDAR headway estimate over time" loading="lazy">
  </div>
  <div class="col-sm-6 mt-3 mt-md-0">
    <img class="img-fluid rounded z-depth-1" src="https://raw.githubusercontent.com/nsriad/carla_ros2_simulation/HEAD/asset/town04_space_headway.png" alt="Estimated vs. ground-truth space headway in Town04" loading="lazy">
  </div>
</div>
<div class="caption">Left: LiDAR region-of-interest headway estimate as the leader moves. Right: estimated vs. ground-truth space headway on the Town04 highway.</div>

## Why fusion

The fused estimate $$\hat d$$ is learned from both sensors' readings,

$$
\hat d = f_\theta\big(d_{\text{lidar}},\, d_{\text{camera}}\big),
$$

with the aim that when one input becomes unreliable (darkness, sparse returns, occlusion), the estimate stays usable instead of failing outright. The full degradation-aware design is in the submitted ICCPS paper. Keeping the network small makes it fast enough for the control loop.

## Takeaways

- A reproducible CARLA + ROS 2 pipeline makes sensor-degradation studies repeatable.
- Lightweight learned fusion can run in real time alongside the controller.
- This work feeds my doctoral research on reliable multimodal learning under missing sensing.

More previews, including camera views on the straight road and in Town04, are in the [repository README](https://github.com/nsriad/carla_ros2_simulation).

## Related papers

{% cite shakib2026iccps shakib2026fusion %}
