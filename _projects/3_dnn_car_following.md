---
layout: page
title: DNN-Based Anticipatory Car Following
description: Distilling a Model Predictive Controller into neural networks for real-time, fuel-efficient anticipatory driving.
img: assets/img/publication_preview/final_environment.jpg
importance: 5
category: research
writeup: true
related_publications: true
facts:
  - { label: Methods, value: "Deep neural networks · Model Predictive Control" }
  - { label: Input, value: "Road-Speed Profile from a few connected vehicles" }
  - { label: Benefit, value: "**Fuel savings**, near-instant decisions", highlight: true }
  - { label: Published, value: "**IEEE IV 2021**", highlight: true }
citation:
  title: "A DNN Based Driving Scheme for Anticipatory Car Following Using Road-Speed Profile"
  authors: ["Isha, Most Kaniz Fatema", "Shawon, Md Nazirul Hasan", "Shamim, Md", "Shakib, Md Nazmus", "Hashem, MMA", "Kamal, Md Abdus Samad"]
  date: "2021"
  conference: "2021 IEEE Intelligent Vehicles Symposium (IV)"
---

{% include site/project_parts/facts.liquid %}

{% include site/project_parts/sectionnav.liquid %}

An anticipatory driver looks ahead: it eases off before the car in front brakes and accelerates early and smoothly when traffic clears. Model Predictive Control (MPC) does this well but needs heavy computation at every step. This project trains neural networks to make the same decisions almost instantly {% cite isha2021dnn %}.

## The problem

MPC chooses the host vehicle's control input by minimizing a cost over a prediction horizon. A typical objective of this kind is

$$
\min_{u_0,\dots,u_{H-1}} \sum_{k=0}^{H-1} \Big( w_1\, (\Delta s_k)^2 + w_2\, (\Delta v_k)^2 + w_3\, u_k^2 \Big),
$$

<div class="pj-where" markdown="1">
- $$H$$: prediction horizon (number of future steps); $$k$$: step within it
- $$u_k$$: host vehicle's acceleration command at step $$k$$; large $$u_k$$ means wasted fuel
- $$\Delta s_k$$: deviation of the gap to the preceding car from a safe gap
- $$\Delta v_k$$: speed difference to the preceding car
- $$w_1, w_2, w_3$$: weights trading off safety, speed tracking and fuel
</div>

The paper uses an objective of this form that reflects the costs of inefficient driving. Solving it again at every step forces a long control step to match the computation time.

## Method

{% include site/project_parts/figure.liquid src="/assets/img/projects/dnn_car_following/architecture.webp" n=1 caption="System overview. Connected vehicles share position, speed and acceleration over V2V. The host builds a Road-Speed Profile over road cells of length $$D_c$$, predicts the preceding car's future speed $$v_p(t+\tau)$$ and acceleration $$a_p(t)$$, and a trained network outputs the host's acceleration $$a_h(t)$$." %}

Two deep neural networks replace the online optimization:

1. **Preceding-vehicle predictor.** Uses the **Road-Speed Profile**, an approximate speed field along the road built from a limited number of connected vehicles, to predict the future speed of the car ahead.
2. **Policy network.** Trained on MPC solutions to output the host vehicle's control input directly from the predicted speed and the current state.

<div class="pj-caption">Table 1. Signals in Fig. 1</div>

| Symbol | Meaning |
|:--|:--|
| $$v_p(t)$$ | preceding vehicle's current speed |
| $$v_p(t+\tau)$$ | its speed predicted $$\tau$$ seconds ahead, from the Road-Speed Profile |
| $$a_p(t)$$ | its estimated acceleration |
| $$a_h(t)$$ | host vehicle's acceleration command (the network's output) |
| $$d_{hp}$$ | gap between host and preceding vehicle |
| $$D_c$$ | length of one road cell of the Road-Speed Profile |
{: .pj-table}

## Results

- The DNN driver **changes acceleration early and optimally**, especially when traffic conditions change.
- This leads to a **significant reduction in fuel consumption** compared with traditional (reactive) driving.
- Decisions are made **almost in real time**, removing the need for MPC's long discrete control step.
- The scheme was also tested in extreme cases.

## Takeaways

- Learning an optimal controller's policy keeps most of its efficiency at a fraction of the computation.
- Sparse connected-vehicle data is enough to anticipate the car ahead.

{% include site/lightbox.liquid %}
