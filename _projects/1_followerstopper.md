---
layout: page
title: String Stability of Followerstopper
description: Does a wave-dampening controller actually stop phantom traffic jams in a mixed-autonomy platoon? A time-domain string-stability study in SUMO and CARLA.
importance: 2
category: research
img: assets/img/projects/fs_block.jpg
writeup: true
related_publications: true
github: https://github.com/nsriad/FollowerStopper-String-Stability
code_label: Code (SUMO framework)
facts:
  - { label: Tools, value: "SUMO · CARLA · Python" }
  - { label: Platoon, value: "1 human-driven leader + 7 automated followers" }
  - { label: Leader input, value: "Real-world speed profile" }
  - { label: Head-to-tail amplification, value: "**≈ 0.994** in both simulators", highlight: true }
  - { label: Published, value: "**IEEE IV 2026**, Detroit", highlight: true }
citation:
  title: "String Stability Analysis of Followerstopper for Mixed-Autonomy Vehicle Platoons"
  authors: ["Shakib, Md Nazmus", "Uddin, Shihab", "Bhadani, Rahul"]
  date: "2026"
  conference: "2026 IEEE Intelligent Vehicles Symposium (IV)"
---

{% include site/project_parts/facts.liquid %}

{% include site/project_parts/sectionnav.liquid %}

Stop-and-go waves, the "phantom traffic jams" that appear without any obstacle, grow as small speed changes are amplified from one car to the next. *Followerstopper* is an adaptive cruise control law designed to absorb those waves. This project asks whether it does so in a realistic platoon where a human drives the lead car.

## The question

A platoon is **string stable** if disturbances shrink, rather than grow, as they travel from the leader to the last vehicle. With speeds $$v_0$$ (leader) to $$v_N$$ (last follower), the key measure is the head-to-tail amplification

$$
\gamma = \frac{\lVert v_N \rVert_2}{\lVert v_0 \rVert_2}, \qquad \gamma < 1 \;\Rightarrow\; \text{disturbances attenuate}.
$$

## Setup

- **Platoon:** eight vehicles: one human-driven leader replaying a real-world speed profile, followed by seven vehicles running Followerstopper.
- **Two simulators** so the result doesn't depend on one tool's vehicle model:
  - **SUMO**, a microscopic traffic simulator;
  - **CARLA**, a high-fidelity physics-engine simulator.
- **Framework:** an open SUMO setup supporting ring, straight and circular networks, exporting speed, headway and spacing-error plots.

## Evaluation

A **time-domain** framework, so it applies to real, non-sinusoidal traffic rather than idealized frequency responses:

- **Head-to-tail velocity amplification** $$\gamma$$ (above).
- **$$L_2$$-norm disturbance attenuation**, the "energy" of speed errors at each position $$i$$ in the platoon, for example:

$$
E_i = \lVert v_i - \bar v \rVert_2 , \qquad \text{attenuation if } E_{i+1} \le E_i .
$$

- **Relative-speed** and **spacing-error** statistics between neighbouring vehicles.

## Results

- **Amplification:** $$\gamma \approx 0.994$$ in **both SUMO and CARLA**. The leader's perturbations are slightly *attenuated* rather than amplified.
- **Energy:** the $$L_2$$ disturbance energy decreases downstream along the platoon.
- **Transients:** once Followerstopper engages, large relative-speed oscillations and spacing deviations are damped quickly.
- **Consistency:** the same behaviour in both simulators shows the result holds under realistic vehicle dynamics, not just in one model.

## Takeaways

- Followerstopper effectively **stabilizes mixed-autonomy traffic** by dissipating disturbances along the platoon.
- **Time-domain metrics** make string stability measurable on real speed traces.
- Cross-checking two simulators is a cheap guard against simulator-specific artefacts.

## Reference

<div class="pj-note pj-ref" markdown="1">
<i class="fa-solid fa-book"></i> Presented at the **2026 IEEE Intelligent Vehicles Symposium (IV)**, Detroit, Michigan. A related study was presented at the TRB Annual Meeting 2026, Washington, D.C.
</div>

{% cite shakib2026iv %}
