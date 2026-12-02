---
layout: page
title: Learning-Based CPU Burst Prediction
description: Predicting a process's run time at submission so CPU schedulers can make better decisions, with millisecond-free inference.
img: assets/img/publication_preview/informs_placeholder.jpg
importance: 4
category: research
writeup: true
related_publications: true
github: https://github.com/nsriad/Burst-Time-Prediction-Using-Machine-Learning
facts:
  - { label: Models, value: "Decision tree · Random forest · k-NN · MLP" }
  - { label: Data, value: "Real-world scheduling traces" }
  - { label: Error vs. baseline, value: "RAE **12.6%** vs. 53.3%", highlight: true }
  - { label: Inference, value: "**≈ 0.003 ms** per job", highlight: true }
  - { label: Presented, value: "INFORMS 2025 · IEEE SoutheastCon 2026" }
citation:
  title: "Learning-Based CPU Burst Prediction for Efficient Scheduling in Operating Systems"
  authors: ["Shakib, Md Nazmus", "Bhadani, Rahul"]
  date: "2025"
  conference: "INFORMS Annual Meeting"
---

{% include site/project_parts/facts.liquid %}

{% include site/project_parts/sectionnav.liquid %}

Schedulers such as Shortest-Job-First make good decisions only if they know how long each job will run, its **burst time**, before it runs. The classic estimate breaks down on modern, multi-user workloads. This project predicts burst time with machine learning, using only what is known when a job is submitted {% cite shakib2025informs shakib2026southeastcon %}.

## The baseline

Operating systems traditionally predict the next burst by exponential averaging of past bursts:

$$
\tau_{n+1} = \alpha\, t_n + (1 - \alpha)\, \tau_n , \qquad 0 \le \alpha \le 1 .
$$

<div class="pj-where" markdown="1">
- $$t_n$$: measured length of the $$n$$-th CPU burst
- $$\tau_n$$: the prediction that was made for it; $$\tau_{n+1}$$: the prediction for the next one
- $$\alpha$$: smoothing factor: near 1 trusts the latest burst, near 0 trusts the long-run history
</div>

It reacts slowly to changing workloads and knows nothing about the job itself. No single $$\alpha$$ fixes that (Fig. 1): a small $$\alpha$$ lags behind changes, and a large one overreacts to every outlier.

{% include site/project_parts/figure.liquid src="/assets/img/projects/cpu_burst/ea_alpha.webp" n=1 caption="Exponential averaging for $$\alpha$$ = 0.1 to 0.9 (dashed) against the actual burst times (red): every setting either lags or overshoots." %}

## Method

{% include site/project_parts/figure.liquid src="/assets/img/projects/cpu_burst/system_overview.webp" n=2 caption="Workflow. Process attributes known at submission are filtered and used to train and compare four models. The best model then predicts the burst time of each new process before it enters the ready queue." %}

- **Features available at submission time only**, so predictions are ready before scheduling.
- **Models:** decision trees, random forests, $$k$$-nearest neighbours and multi-layer perceptrons, trained and tuned on real scheduling traces.
- **Reliability:** results are reported with 95% confidence intervals.
- **Metrics:** mean absolute error and relative absolute error,

$$
\text{MAE} = \frac{1}{N}\sum_{i=1}^{N} \lvert y_i - \hat y_i \rvert ,
\qquad
\text{RAE} = \frac{\sum_{i} \lvert y_i - \hat y_i \rvert}{\sum_{i} \lvert y_i - \bar y \rvert} \times 100\% .
$$

<div class="pj-where" markdown="1">
- $$y_i$$: actual run time of job $$i$$; $$\hat y_i$$: predicted run time; $$N$$: number of test jobs
- $$\bar y$$: mean actual run time, so RAE compares the model with simply guessing the average (100% = no better)
</div>

## Results

<div class="pj-caption">Table 1. Prediction error on the test traces</div>

| Model | MAE (ms) | RAE |
|:--|--:|--:|
| Exponential averaging | 14 833 | 53.3% |
| **Decision tree** | **3 514** | **12.6%** |
{: .pj-table}

<div class="pj-fig-row">
{% include site/project_parts/figure.liquid src="/assets/img/projects/cpu_burst/burst_comparison.webp" n=3 caption="Actual burst times (red) against exponential averaging (blue) and the four learned models. The learned models track the jumps; exponential averaging trails behind them." %}
{% include site/project_parts/figure.liquid src="/assets/img/projects/cpu_burst/dt_actual_vs_pred.webp" n=4 caption="Decision tree: predicted against actual run time. Most jobs sit on the dashed line (a perfect prediction); only a few very long jobs are missed." %}
</div>

{% include site/project_parts/figure.liquid src="/assets/img/projects/cpu_burst/metric_comparison.webp" n=5 caption="All models on four metrics: MAE, $$R^2$$, correlation coefficient (CC) and RAE. Exponential averaging (blue) is worst on every one." %}

- The decision tree gives the best trade-off between accuracy and speed, with error about **4× lower** than the baseline.
- Inference takes about **0.0033 ms per job**, fast enough to run inside a real-time scheduler.
- Learning-based models stay more accurate across a variety of workload conditions.

## Takeaways

- Early, accurate predictions let schedulers reduce waiting time and improve CPU utilization without adding delay.
- Simple, fast models can be the right choice when inference sits on the critical path.

{% include site/lightbox.liquid %}
