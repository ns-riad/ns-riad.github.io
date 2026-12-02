---
layout: page
title: String Stability of Followerstopper
description: Does a wave-dampening controller actually stop phantom traffic jams in a mixed-autonomy platoon? A time-domain string-stability study in SUMO and CARLA.
importance: 2
category: research
img: assets/img/projects/followerstopper/graphical_abstract_card.jpg
writeup: true
related_publications: true
github: https://github.com/nsriad/FollowerStopper-String-Stability
code_label: Code (SUMO framework)
facts:
  - { label: Tools, value: "SUMO · CARLA · Python" }
  - { label: Platoon, value: "1 human-driven leader + 7 automated followers" }
  - { label: Leader input, value: "Real-world speed profile" }
  - { label: Head-to-tail amplification, value: "**≈ 0.994** in both simulators", highlight: true }
  - { label: Mean flow speed, value: "**12.83 → 15.68 m/s** once Followerstopper engages", highlight: true }
  - { label: Published, value: "**IEEE IV 2026**, Detroit", highlight: true }
  - { label: Also presented, value: "TRB Annual Meeting 2026, Washington, D.C." }
citation:
  title: "String Stability Analysis of Followerstopper for Mixed-Autonomy Vehicle Platoons"
  authors: ["Shakib, Md Nazmus", "Uddin, Shihab", "Bhadani, Rahul"]
  date: "2026"
  conference: "2026 IEEE Intelligent Vehicles Symposium (IV)"
---

{% include site/project_parts/facts.liquid %}

{% include site/project_parts/sectionnav.liquid %}

Stop-and-go waves, the "phantom traffic jams" that appear without any obstacle, grow as small speed changes are amplified from one car to the next. *Followerstopper* is an adaptive cruise control law designed to absorb those waves. This project asks whether it does so in a realistic platoon where a human drives the lead car {% cite shakib2026iv %}.

{% include site/project_parts/figure.liquid src="/assets/img/projects/followerstopper/graphical_abstract.webp" n=1 width=1000 caption="Graphical abstract: the eight-vehicle platoon, the two simulators and the Followerstopper loop, the string-stability metrics, and the key results. Click to enlarge." %}

## The question

A platoon is **string stable** if a disturbance shrinks, rather than grows, as it travels back from the leader. In terms of each follower's speed error,

$$
\lvert \Delta v_i(t) \rvert \le \lvert v_{i-1}(t) \rvert \quad \forall\, i \ge 1,
\qquad
\Delta v_i(t) = v_{i-1}(t) - v_i(t) .
$$

The headline measure is the **head-to-tail amplification**, the last follower's largest speed swing compared with the first follower's:

$$
A_{ht} = \max_t \frac{\lvert v_n(t) - v_{eq} \rvert}{\lvert v_1(t) - v_{eq} \rvert}
$$

A value $$A_{ht} < 1$$ means disturbances **attenuate** on their way down the platoon.

<div class="pj-where" markdown="1">
- $$v_i(t)$$: speed of vehicle $$i$$ ($$i = 0$$ is the human-driven leader, $$i = 1, \dots, n$$ the followers, $$n = 7$$)
- $$\Delta v_i(t)$$: relative speed to the car ahead; positive when the follower is slower than its leader
- $$v_{eq}$$: equilibrium (mean) speed of the platoon
- $$A_{ht}$$: head-to-tail amplification; above 1 the wave grows down the platoon, below 1 it fades
</div>

## The controller

Followerstopper (Stern et al., 2018) turns the gap to the car ahead into a **commanded speed**. It keeps a safety buffer that widens when the car ahead is closing in, and drives no faster than a reference speed $$r$$:

$$
v_{\text{cmd}} =
\begin{cases}
0, & \Delta x \le \Delta x_1 \\[2pt]
v\,\dfrac{\Delta x - \Delta x_1}{\Delta x_2 - \Delta x_1}, & \Delta x_1 < \Delta x \le \Delta x_2 \\[8pt]
v + (r - v)\,\dfrac{\Delta x - \Delta x_2}{\Delta x_3 - \Delta x_2}, & \Delta x_2 < \Delta x \le \Delta x_3 \\[8pt]
r, & \Delta x > \Delta x_3
\end{cases}
$$

$$
\Delta x_k = \Delta x_k^0 + \frac{(\Delta v_-)^2}{2 d_k}, \qquad k = 1, 2, 3
$$

<div class="pj-where" markdown="1">
- $$\Delta x$$: gap (space headway) to the vehicle ahead; $$\Delta v = v_{\text{lead}} - v_{\text{ego}}$$: relative speed
- $$v = \min\!\big(\max(v_{\text{lead}}, 0),\, r\big)$$: the leader's speed, capped at the reference speed $$r$$
- $$\Delta x_1 < \Delta x_2 < \Delta x_3$$: stop, adapt and free-flow boundaries of the gap
- $$\Delta x_k^0$$: their values at equal speeds (4.5, 5.25 and 6.0 m); $$d_k$$: assumed decelerations (1.5, 1.0 and 0.5 m/s²)
- $$\Delta v_- = \min(\Delta v, 0)$$: closing speed only, so the buffer widens only when the gap is shrinking
</div>

Between the boundaries the command blends smoothly from a full stop to the leader's speed and then to $$r$$. That blending is what lets the car **absorb** a wave instead of copying it.

## Setup

- **Platoon:** eight vehicles. One human-driven leader replays a real-world speed profile (Fig. 2), followed by seven automated vehicles.
- **Human baseline:** before Followerstopper is switched on, and in the all-human comparison run, followers use the Intelligent Driver Model (IDM), a standard model of human car following:

$$
\dot v = a_{\max}\left[1 - \left(\frac{v}{v_0}\right)^{\delta} - \left(\frac{s^*(v, \Delta v)}{s}\right)^{2}\right]
$$

$$
s^*(v, \Delta v) = s_0 + vT + \frac{v\,\Delta v}{2\sqrt{a_{\max} b}}
$$

<div class="pj-where" markdown="1">
- $$v$$, $$\dot v$$: the follower's speed and acceleration; $$s$$: its gap to the car ahead
- $$\Delta v = v - v_{\text{lead}}$$: approach rate (positive when closing in)
- $$v_0$$: desired speed; $$T$$: desired time gap; $$s_0$$: minimum standstill gap
- $$a_{\max}$$: maximum acceleration; $$b$$: comfortable deceleration; $$\delta$$: acceleration exponent (usually 4)
- $$s^*$$: the gap the driver wants at the current speeds
</div>

- **Two simulators**, so the result doesn't depend on one tool's vehicle model:
  - **SUMO**, a microscopic traffic simulator;
  - **CARLA**, a high-fidelity physics-engine simulator.
- **Time step:** 0.02 s (50 Hz). Followers drive as humans (IDM) for the first 120 s, then switch to Followerstopper.
- **Framework:** an open SUMO setup supporting ring, straight and circular networks, exporting speed, headway and spacing-error plots.

{% include site/project_parts/figure.liquid src="/assets/img/projects/followerstopper/leader_speed_profile.webp" n=2 caption="Real-world speed profile replayed by the human-driven leader: repeated stops, slowdowns and accelerations up to about 30 m/s." %}

## What changes

The same leader drives the same profile twice: once with all-human (IDM) followers, and once with Followerstopper switched on at $$t \approx 120$$ s.

<div class="pj-fig-row">
{% include site/project_parts/figure.liquid src="/assets/img/projects/followerstopper/speeds_human.webp" n=3 caption="All followers human-driven (IDM): every slowdown is passed on, and later vehicles lag further and further behind." %}
{% include site/project_parts/figure.liquid src="/assets/img/projects/followerstopper/speeds_fs.webp" n=4 caption="Followerstopper switched on at 120 s: the followers' speeds collapse onto one smooth curve." %}
</div>

<div class="pj-fig-row">
{% include site/project_parts/figure.liquid src="/assets/img/projects/followerstopper/relative_speed.webp" n=5 caption="Relative speed $$\Delta v_i(t)$$ between neighbours: large oscillations under manual driving, near zero once Followerstopper is on." %}
{% include site/project_parts/figure.liquid src="/assets/img/projects/followerstopper/space_headway.webp" n=6 caption="Space headway $$\Delta x_i(t)$$: after activation each gap settles to a steady value instead of oscillating." %}
</div>

## Evaluation

A **time-domain** framework, so it applies to real, non-sinusoidal traffic rather than idealized frequency responses:

- **Head-to-tail amplification** $$A_{ht}$$ (above).
- **Relative-speed energy** between each pair of neighbours. Disturbances attenuate when it shrinks down the platoon:

$$
E_n = \lVert v_{n-1}(t) - v_n(t) \rVert_2
$$

The platoon is string stable in this sense if $$E_{n+1} \le E_n$$ for every $$n$$.

<div class="pj-where" markdown="1">
- $$v_n(t)$$: speed of vehicle $$n$$ ($$n = 0$$ is the leader)
- $$E_n$$: $$L_2$$ "energy" of the speed difference between vehicle $$n$$ and the car ahead of it
</div>

- **Spacing error**, how far each gap is from the gap the follower should keep:

$$
e_i(t) = x_{i-1}(t) - x_i(t) - d_i^{des}(t), \qquad d_i^{des}(t) = d_0 + h\, v_i(t)
$$

<div class="pj-where" markdown="1">
- $$x_i(t)$$: position of vehicle $$i$$; $$x_{i-1}(t) - x_i(t)$$: its actual gap
- $$d_i^{des}(t)$$: desired gap, growing with speed; $$d_0$$: standstill distance; $$h$$: time headway
</div>

{% include site/project_parts/figure.liquid src="/assets/img/projects/followerstopper/l2_norm.webp" n=7 caption="$$L_2$$ norm of the relative speed for each pair of neighbours (SUMO). Every bar is smaller than the one before it: the disturbance loses energy at each step." %}

<div class="pj-caption">Table 1. Relative-speed energy down the platoon (values from Fig. 7)</div>

| Pair | $$E_n$$ | $$E_n / E_{n-1}$$ |
|:--|--:|--:|
| Leader → 1 | 169.67 | – |
| 1 → 2 | 101.92 | 0.60 |
| 2 → 3 | 85.42 | 0.84 |
| 3 → 4 | 74.58 | 0.87 |
| 4 → 5 | 66.49 | 0.89 |
| 5 → 6 | 58.75 | 0.88 |
| 6 → 7 | 53.43 | 0.91 |
{: .pj-table}

Every ratio is below 1, so each vehicle passes on less disturbance than it received. The energy reaching the last car is less than a third of what the first follower saw.

## Results

- **Amplification:** $$A_{ht} \approx 0.994$$ in **both SUMO and CARLA**. The leader's perturbations are slightly *attenuated* rather than amplified.
- **Energy:** the $$L_2$$ disturbance energy decreases downstream along the platoon (Table 1).
- **Flow:** the mean flow speed rises from about **12.83 to 15.68 m/s**, and space headways settle around **35–40 m**.
- **Transients:** once Followerstopper engages, large relative-speed oscillations and spacing deviations are damped quickly (Figs. 5 and 6).
- **Consistency:** the same behaviour in both simulators shows the result holds under realistic vehicle dynamics, not just in one model.

<div class="pj-fig-row">
{% include site/project_parts/figure.liquid src="/assets/img/projects/followerstopper/heatmap_human.webp" n=8 caption="Time–space diagram, all-human platoon: trajectories fan out as the wave spreads." %}
{% include site/project_parts/figure.liquid src="/assets/img/projects/followerstopper/heatmap_fs.webp" n=9 caption="With Followerstopper: the platoon moves as one tight band." %}
</div>

## Takeaways

- Followerstopper effectively **stabilizes mixed-autonomy traffic** by dissipating disturbances along the platoon.
- **Time-domain metrics** make string stability measurable on real speed traces.
- Cross-checking two simulators is a cheap guard against simulator-specific artefacts.

{% include site/lightbox.liquid %}
