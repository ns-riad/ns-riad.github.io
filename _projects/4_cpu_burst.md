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
  - { label: Models, value: "Decision tree · Random forest · MLP" }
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

Schedulers such as Shortest-Job-First make good decisions only if they know how long each job will run, its **burst time**, before it runs. The classic estimate breaks down on modern, multi-user workloads. This project predicts burst time with machine learning, using only what is known when a job is submitted.

## The baseline

Operating systems traditionally predict the next burst $$\tau_{n+1}$$ by exponential averaging of past bursts $$t_n$$:

$$
\tau_{n+1} = \alpha\, t_n + (1 - \alpha)\, \tau_n , \qquad 0 \le \alpha \le 1 .
$$

It reacts slowly to changing workloads and knows nothing about the job itself.

## Method

- **Features available at submission time only**, so predictions are ready before scheduling.
- **Models:** decision trees, random forests and multi-layer perceptrons, trained and tuned on real scheduling traces.
- **Reliability:** results are reported with 95% confidence intervals.

## Results

<div class="pj-caption">Table 1. Prediction error</div>

| Model | MAE (ms) | RAE |
|:--|--:|--:|
| Exponential averaging | 14 833 | 53.3% |
| **Decision tree** | **3 514** | **12.6%** |
{: .pj-table}

- The decision tree gives the best trade-off between accuracy and speed, with error about **4× lower** than the baseline.
- Inference takes about **0.0033 ms per job**, fast enough to run inside a real-time scheduler.
- Learning-based models stay more accurate across a variety of workload conditions.

## Takeaways

- Early, accurate predictions let schedulers reduce waiting time and improve CPU utilization without adding delay.
- Simple, fast models can be the right choice when inference sits on the critical path.

## Reference

{% cite shakib2025informs shakib2026southeastcon %}
