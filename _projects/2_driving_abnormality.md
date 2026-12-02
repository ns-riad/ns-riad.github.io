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

Fixed thresholds treat every driver the same, yet "normal" driving differs from person to person. This system learns **each driver's own style** and flags moments when they drive unlike themselves, which is often the earliest sign of fatigue, distraction or stress {% cite shakib2021adaptive %}.

## The idea

1. Describe driving with kinematic statistics.
2. Learn the driver's **long-term style** as a soft mixture of three behaviours.
3. Compare the **real-time style** with it; a large deviation means abnormal driving.
4. Keep updating the long-term style, so the system adapts as the driver's skill changes.

{% include site/project_parts/figure.liquid src="/assets/img/projects/driving_abnormality/system.webp" n=1 caption="The two units. **Left:** onboard speed, acceleration and space headway are summarized over 30-step windows, and a GMM turns each window into style probabilities $$P_1, P_2, P_3$$. **Right:** the deviation $$d$$ between this instantaneous style and the driver's actual style $$G_1, G_2, G_3$$ raises an alert when $$d \ge d_{\text{th}}$$; both $$G$$ and $$d_{\text{th}}$$ keep updating." %}

## Method

### Features

From velocity $$v(t)$$, acceleration $$a(t)$$ and space headway $$\text{SH}(t)$$ the system computes statistics of velocity, space and time headway, acceleration and jerk over sliding windows. The **Maximal Information Coefficient (MIC)** then keeps the most informative ones:

<div class="pj-caption">Table 1. Features kept by MIC (per 30-step window)</div>

| Feature | Meaning |
|:--|:--|
| TH mean | average **time headway**, the gap to the car ahead in seconds |
| TH std | how much that time gap varies |
| SH std | how much the **space headway** (gap in metres) varies |
{: .pj-table}

### Soft clustering

A **Gaussian Mixture Model** assigns each driving window a probability of belonging to each style $$k \in \{\text{aggressive}, \text{moderate}, \text{protective}\}$$:

$$
p(\mathbf x) = \sum_{k=1}^{3} \pi_k\, \mathcal N(\mathbf x \mid \boldsymbol\mu_k, \boldsymbol\Sigma_k),
\qquad
P_k(\mathbf x) = \frac{\pi_k\, \mathcal N(\mathbf x \mid \boldsymbol\mu_k, \boldsymbol\Sigma_k)}{p(\mathbf x)} .
$$

<div class="pj-where" markdown="1">
- $$\mathbf x$$: feature vector of one window (TH mean, TH std, SH std)
- $$\pi_k$$: share of style $$k$$ across all driving ($$\sum_k \pi_k = 1$$)
- $$\boldsymbol\mu_k, \boldsymbol\Sigma_k$$: centre and spread (covariance) of style $$k$$ in feature space
- $$\mathcal N(\cdot)$$: multivariate Gaussian density
- $$P_k(\mathbf x)$$: probability that the window belongs to style $$k$$, i.e. the instantaneous style $$P_1, P_2, P_3$$ in Fig. 1
</div>

Soft membership matters: a driver is rarely purely one style. GMM outperformed FCM and K-means for this task.

### Adaptive profile

The actual style $$G_1, G_2, G_3$$ comes from the driver's long-term history. Each cycle:

- the deviation $$d$$ between the instantaneous style $$P$$ and the actual style $$G$$ is measured;
- if $$d \ge d_{\text{th}}$$, the alert system flags abnormal driving;
- $$G$$ is updated with a **learning factor**, and the threshold $$d_{\text{th}}$$ is updated too, so the reference evolves with the driver instead of staying fixed.

## Validation

The system was built and validated on the reconstructed **NGSIM I-80** dataset, real vehicle trajectories recorded on a California freeway, so the styles reflect genuine human decisions rather than simulated ones.

## Takeaways

- Personal baselines beat one-size-fits-all thresholds for spotting abnormal driving.
- Soft clustering captures mixed behaviour that hard clusters miss.
- The work received **1st prize in the Best Paper category** out of 103 accepted papers at ICEEICT 2021.

{% include site/lightbox.liquid %}
