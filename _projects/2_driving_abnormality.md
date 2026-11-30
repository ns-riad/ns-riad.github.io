---
layout: page
title: Driver-Adaptive Abnormality Detection
description: Soft-clustering each driver's own style to flag when they drive unlike themselves. Best Paper Award, ICEEICT 2021.
img: assets/img/publication_preview/driving_abnormality.png
importance: 3
category: research
writeup: true
related_publications: true
facts:
  - { label: Methods, value: "Gaussian Mixture Model · MIC feature selection" }
  - { label: Data, value: "Reconstructed NGSIM I-80 traffic data" }
  - { label: Driving styles, value: "Aggressive · Moderate · Protective" }
  - { label: Recognition, value: "**Best Paper Award**, 1st of 103 papers", highlight: true }
  - { label: Published, value: "**ICEEICT 2021**, IEEE", highlight: true }
citation:
  title: "An adaptive system for detecting driving abnormality of individual drivers using Gaussian mixture model"
  authors: ["Shakib, Md Nazmus", "Shamim, Md", "Shawon, Md Nazirul Hasan", "Isha, Most Kaniz Fatema", "Hashem, MMA", "Kamal, MAS"]
  date: "2021"
  conference: "2021 5th International Conference on Electrical Engineering and Information Communication Technology (ICEEICT)"
---

{% include site/project_parts/facts.liquid %}

{% include site/project_parts/sectionnav.liquid %}

Fixed thresholds treat every driver the same, yet "normal" driving differs from person to person. This system learns **each driver's own style** and flags moments when they drive unlike themselves, which is often the earliest sign of fatigue, distraction or stress.

## The idea

1. Describe driving with kinematic statistics.
2. Learn the driver's **long-term style** as a soft mixture of three behaviours.
3. Compare the **real-time style** with it; a large deviation means abnormal driving.
4. Keep updating the long-term style, so the system adapts as the driver's skill changes.

## Method

### Features

Statistics of velocity, space and time headway, acceleration and jerk, with the most informative ones selected by the **Maximal Information Coefficient (MIC)**.

### Soft clustering

A **Gaussian Mixture Model** assigns each driving window a probability of belonging to each style $$k \in \{\text{aggressive}, \text{moderate}, \text{protective}\}$$:

$$
p(\mathbf x) = \sum_{k=1}^{3} \pi_k\, \mathcal N(\mathbf x \mid \boldsymbol\mu_k, \boldsymbol\Sigma_k).
$$

Soft membership matters: a driver is rarely purely one style. GMM outperformed FCM and K-means for this task.

### Adaptive profile

The actual style comes from the driver's long-term history and is updated each cycle with a **learning factor**, so the reference evolves with the driver instead of staying fixed.

## Validation

The system was built and validated on the reconstructed **NGSIM I-80** dataset, real vehicle trajectories recorded on a California freeway, so the styles reflect genuine human decisions rather than simulated ones.

## Takeaways

- Personal baselines beat one-size-fits-all thresholds for spotting abnormal driving.
- Soft clustering captures mixed behaviour that hard clusters miss.
- The work received **1st prize in the Best Paper category** out of 103 accepted papers at ICEEICT 2021.

## Reference

{% cite shakib2021adaptive %}
