---
layout: page
title: "Radix-4 Booth vs. Array Multiplier: RTL to Layout"
description: An 8-bit signed radix-4 Booth multiplier and a Baugh-Wooley array baseline, taken from SystemVerilog to routed layout in 90 nm and compared on area, delay and power.
img: assets/img/projects/booth-multiplier/card.webp
importance: 0
category: coursework
writeup: true
github: https://github.com/nsriad/signed-booth-multiplier-8bit
code_label: Code (SystemVerilog · TCL flow)
facts:
  - { label: Tools, value: "SystemVerilog · VCS · Design Compiler · Formality · IC Compiler · PrimeTime PX" }
  - { label: Technology, value: "SAED 90 nm standard cells, 20 ns clock" }
  - { label: Verified, value: "**All 65,536 input pairs** at RTL, post-synthesis and post-layout; formal equivalence 48/48", highlight: true }
  - { label: Booth wins, value: "**−25.9 %** cell area, **−35.2 %** wire length", highlight: true }
  - { label: Array wins, value: "**29.6 % shorter** critical path, **36.2 % lower** power-delay product", highlight: true }
---

{% include site/project_parts/facts.liquid %}

{% include site/project_parts/sectionnav.liquid %}

Radix-4 **Booth encoding** is the textbook way to speed up a multiplier: it halves the number of partial-product rows the adder tree has to sum. But each of those rows now passes through an encoder and a selector instead of a single AND gate. This project measures the net effect for **8-bit signed** operands, building on earlier work on Booth-encoded multipliers <a class="pj-cite" href="#ref-1">[1]</a>, <a class="pj-cite" href="#ref-2">[2]</a>. Two multipliers are built so that the **only** difference between them is the partial-product stage, then both are taken through the full standard-cell flow, from SystemVerilog to a routed layout and power analysis.

## The question

Both designs share the same input and output registers, the same carry-save (CSA) cell and the same 16-bit final adder (CPA). Only the block that forms the partial products changes:

- **Radix-4 Booth:** a Booth encoder and partial-product (PP) generator produce **4 rows** plus a row of correction bits, **5 rows** in total.
- **Array baseline:** an AND array with Baugh-Wooley sign handling produces **8 rows** plus a constant row, **9 rows** in total.

Any difference in area, delay or power can therefore be traced to that one stage and to the size of the tree it feeds.

{% include site/project_parts/figure.liquid src="/assets/img/projects/booth-multiplier/overview.webp" n=1 width=1000 caption="Top level. The registers, CSA tree and CPA are shared; only the partial-product stage differs (Booth, top; array, bottom). The product appears two clock cycles after its inputs. Dashed blocks mark where an approximate version could simplify the low-order columns (future work)." %}

## Radix-4 Booth encoding

Booth encoding reads the multiplier $$B$$ as a base-4 number whose digits may be negative. A zero is appended below the least significant bit ($$b_{-1} = 0$$), and the bits are read in four overlapping groups of three. Each group gives one digit:

$$
d_i = -2\,b_{2i+1} + b_{2i} + b_{2i-1} \;\in\; \{-2, -1, 0, +1, +2\}
$$

$$
P = A \times B = \sum_{i=0}^{3} d_i \, A \, 4^{i}
$$

<div class="pj-where" markdown="1">
- $$A$$: the multiplicand; $$B$$: the multiplier, with bits $$b_7 \dots b_0$$ and the appended $$b_{-1} = 0$$
- $$i = 0, \dots, 3$$: the group index; group $$G_i = (b_{2i+1}, b_{2i}, b_{2i-1})$$ gives digit $$d_i$$
- $$d_i A\,4^i$$: partial-product row $$i$$, which is $$0$$, $$\pm A$$ or $$\pm 2A$$ shifted left by $$2i$$ bits
- $$P$$: the 16-bit signed product
</div>

The encoder turns each digit into three control bits, **neg**, **one** and **two**, so the four digits leave on 12 wires:

<div class="pj-caption">Table 1. Radix-4 Booth recoding</div>

| $$b_{2i+1}\,b_{2i}\,b_{2i-1}$$ | $$d_i$$ | neg | one | two | Row $$i$$ |
|:-:|:-:|:-:|:-:|:-:|:-:|
| 000 | 0 | 0 | 0 | 0 | 0 |
| 001 | +1 | 0 | 1 | 0 | +A |
| 010 | +1 | 0 | 1 | 0 | +A |
| 011 | +2 | 0 | 0 | 1 | +2A |
| 100 | −2 | 1 | 0 | 1 | −2A |
| 101 | −1 | 1 | 1 | 0 | −A |
| 110 | −1 | 1 | 1 | 0 | −A |
| 111 | 0 | 0 | 0 | 0 | 0 |
{: .pj-table}

Each bit of a row is then picked from $$A$$ or $$2A$$ (a one-bit shift) and inverted for a negative digit:

$$
pp_{ij} = \big( (one_i \wedge a_j) \vee (two_i \wedge a_{j-1}) \big) \oplus neg_i
$$

<div class="pj-where" markdown="1">
- $$pp_{ij}$$: bit $$j$$ of partial-product row $$i$$; $$a_j$$: bit $$j$$ of the multiplicand $$A$$
- $$one_i$$, $$two_i$$: select $$A$$ or $$2A$$ (both 0 gives a zero row); $$neg_i$$: the digit is negative
- $$\wedge$$, $$\vee$$, $$\oplus$$: AND, OR, XOR
</div>

Inverting a row gives the one's complement, so a negative row also needs **+1** in its lowest column, $$2i$$. Those correction bits land in columns 0, 2, 4 and 6, never collide, and are collected into one extra row. The tree therefore receives **five** rows.

{% include site/project_parts/figure.liquid src="/assets/img/projects/booth-multiplier/booth.webp" n=2 width=1000 caption="Partial products. Left: the recoding table and the logic of one Booth bit. Right: the Booth array (4 rows plus neg correction bits) and the baseline AND array (8 rows plus Baugh-Wooley constants). Each dot is one bit; rows are shifted by their weight." %}

### A worked example

{% include site/project_parts/figure.liquid src="/assets/img/projects/booth-multiplier/booth_example.webp" n=3 width=900 caption="Booth encoding of B = 5 and B = 7, with A = 8. The ellipses mark the four overlapping groups; a bit shared by two groups belongs to both. Each group becomes one digit and three control bits." %}

For $$A = 8$$ and $$B = 7$$, the digits are $$d_0 = -1$$ and $$d_1 = +2$$. Row 0 is $$A$$ inverted and sign-extended ($$-9$$), with the $$+1$$ correction in column 0; row 1 is $$2A$$ shifted by two bits ($$+64$$):

<div class="pj-caption">Table 2. Rows for A = 8, B = 7</div>

| Row | Bits (15 … 0) | Value |
|:--|:-:|--:|
| PP0 | `1111111111110111` | −9 |
| PP1 | `0000000001000000` | +64 |
| PP2 | `0000000000000000` | 0 |
| PP3 | `0000000000000000` | 0 |
| corr | `0000000000000001` | +1 |
| **P** | `0000000000111000` | **+56** |
{: .pj-table}

## The baseline and the reduction tree

### Baugh-Wooley array

The baseline forms the eight rows $$a_i b_j$$, each shifted by $$j$$. With signed operands, the terms that involve exactly one sign bit ($$a_7 b_j$$ for $$j < 7$$ and $$a_i b_7$$ for $$i < 7$$) carry negative weight. Following Baugh and Wooley <a class="pj-cite" href="#ref-4">[4]</a>, these terms are **inverted** and two constant 1s are added in columns 8 and 15 (the constant row `16'h8100`). The signed product is then a plain sum of **nine** rows.

### Carry-save tree

Both trees are built from the same **3:2 compressor** <a class="pj-cite" href="#ref-3">[3]</a>, a full adder that takes three bits of one column and returns a sum bit in that column and a carry bit in the next:

$$
s = x \oplus y \oplus z
$$

$$
c = xy + xz + yz
$$

<div class="pj-where" markdown="1">
- $$x, y, z$$: three bits of the same column $$j$$
- $$s$$: sum bit, stays in column $$j$$; $$c$$: carry bit, goes to column $$j+1$$
</div>

One layer of these cells turns three rows into two **with no carry rippling inside the layer**, so each layer costs one full-adder delay however wide the rows are. Five rows need **three layers**; nine rows need **four**. The final sum and carry rows go to a 16-bit carry-propagate adder (CPA).

{% include site/project_parts/figure.liquid src="/assets/img/projects/booth-multiplier/csa_tree.webp" n=4 width=1000 caption="The 3:2 compressor, and the row count after each layer: 5 → 4 → 3 → 2 for Booth (three layers) and 9 → 6 → 4 → 3 → 2 for the array (four layers)." %}

At the architecture level the comparison comes down to one question: **do four fewer rows and one fewer tree layer save more than the encoder and selectors cost?**

## Design flow and verification

Both designs go through the same flow with identical scripts, clock and library corner. The scripts differ only in file names and one macro that selects the array core.

<div class="pj-caption">Table 3. Design flow</div>

| Step | Tool | Output |
|:--|:--|:--|
| RTL design | SystemVerilog | one module per block, shared top level |
| RTL simulation | VCS | self-checking testbench |
| Synthesis | Design Compiler | SAED 90 nm netlist, area / timing / power reports |
| Equivalence | Formality | netlist vs. RTL |
| Place and route | IC Compiler | floorplan (0.6 utilization), power rails, placement, clock tree, routing, RC extraction |
| Gate-level simulation | VCS | post-synthesis and post-layout netlists, switching activity |
| Power | PrimeTime PX | averaged and time-based power from post-layout activity |
{: .pj-table}

An 8-bit multiplier has only $$2^{16} = 65{,}536$$ input pairs, so it is verified **exhaustively**, not by random sampling. The testbench first runs 12 directed corner cases (largest positive and negative operands, ±1, zero, a −2 digit, alternating bits) and then checks every input pair against the product computed in the testbench. The same testbench runs at every step:

<div class="pj-caption">Table 4. Verification at each step</div>

| Step | Booth | Array |
|:--|:-:|:-:|
| RTL simulation | 0 errors | 0 errors |
| Formal equivalence (compare points) | 48 / 48 | 48 / 48 |
| Post-synthesis simulation | 0 errors | 0 errors |
| Post-layout simulation | 0 errors | 0 errors |
{: .pj-table}

The two designs are compared on four metrics:

$$
\text{PDP} = P_{avg} \cdot t_d
$$

<div class="pj-where" markdown="1">
- **Area**: total standard-cell area from the area report
- $$t_d$$: critical-path delay, from the clock edge at an input register to the setup point of the output register
- $$P_{avg}$$: averaged power from PrimeTime PX, using post-layout switching activity and extracted parasitics
- **PDP**: power-delay product, the energy of one operation if the design were clocked at its critical path
</div>

## Results

### Area

<div class="pj-caption">Table 5. Cell area by block after synthesis (µm²)</div>

| Block | Booth | Array |
|:--|--:|--:|
| Registers (32 flip-flops) | 1034.0 | 1032.2 |
| Partial-product generation | 1255.2 | 433.2 |
| CSA tree | 1874.5 (3 cells) | 4315.9 (7 cells) |
| 16-bit CPA | 456.2 | 456.2 |
| **Total** | **4620.0** | **6237.4** |
{: .pj-table}

{% include site/project_parts/figure.liquid src="/assets/img/projects/booth-multiplier/plot_area.webp" n=5 caption="Cell area by block. The array's CSA tree alone is 69 % of its area." %}

The Booth design is **25.9 % smaller**. Its encoders and selectors cost **822 µm²** more than the AND gates, but its smaller tree saves **2441 µm²**, about three times as much. Layout keeps this result: the Booth design has 133 fewer cells and **35.2 % less wire**.

### Delay

Synthesis estimates were replaced by extracted wires after layout, which roughly halved both critical paths. Even so, the **array stays faster**:

<div class="pj-caption">Table 6. Critical path after layout (ns), both ending at product[15]</div>

| Segment | Booth | Array |
|:--|--:|--:|
| Input register, clock to Q | 0.71 | 0.74 |
| Partial-product generation | 2.20 | 0.62 |
| CSA tree | 1.89 (3 layers) | 2.59 (4 layers) |
| 16-bit CPA | 5.62 (bits 1–15) | 4.09 (bits 5–15) |
| **Total** | **10.42** | **8.04** |
{: .pj-table}

{% include site/project_parts/figure.liquid src="/assets/img/projects/booth-multiplier/plot_path.webp" n=6 caption="Critical path after layout, split by segment. The CPA is the longest segment in both designs." %}

Three effects decide the result:

- **Tree:** each layer costs about 0.65 ns, so one fewer layer saves Booth **0.70 ns**.
- **Partial products:** the encoder and selector cost **1.58 ns** more than one AND gate.
- **Final adder:** the tool built a ripple-carry CPA to save area. The Booth path enters it at bit 1 instead of bit 5, so it ripples through four more full adders (**+1.53 ns**).

### Power

<div class="pj-caption">Table 7. Power after layout (µW, PrimeTime PX)</div>

| | Booth | Array |
|:--|--:|--:|
| Internal | 27.2 | 19.8 |
| Switching | 8.73 | 8.63 |
| Leakage | 16.0 | 21.0 |
| Glitch | 4.76 | 2.58 |
| **Averaged total** | **51.9** | **49.4** |
| Peak (mW) | 3.64 | 10.8 |
{: .pj-table}

{% include site/project_parts/figure.liquid src="/assets/img/projects/booth-multiplier/plot_power.webp" n=7 caption="Averaged power by block. The Booth partial-product stage uses almost three times the power of the AND array." %}

Two effects pull in opposite directions. Leakage follows the cell count, so Booth leaks **23.8 % less**. But a negative digit inverts its whole row and sign extension copies the top bit up to column 15, so many bits switch together; the deeper logic also glitches more. Dynamic power wins by a small margin, and Booth uses **5.1 % more** averaged power. Its peak power, on the other hand, is about **three times lower**.

<div class="pj-fig-row">
{% include site/project_parts/figure.liquid src="/assets/img/projects/booth-multiplier/layout_booth.webp" n=8 caption="Routed layout, Booth design." %}
{% include site/project_parts/figure.liquid src="/assets/img/projects/booth-multiplier/layout_array.webp" n=9 caption="Routed layout, array baseline. Both meet timing with no setup, hold or design-rule violations. (Not to the same scale.)" %}
</div>

## Comparison

<div class="pj-caption">Table 8. Final comparison after layout (SAED 90 nm, 20 ns clock)</div>

| Metric | Booth | Array | Booth vs. array |
|:--|--:|--:|--:|
| Cell area (µm²) | 4620.0 | 6237.4 | **−25.9 %** |
| Net length (µm) | 9103.0 | 14049.7 | **−35.2 %** |
| Critical path $$t_d$$ (ns) | 10.42 | 8.04 | +29.6 % |
| Average power $$P_{avg}$$ (µW) | 51.9 | 49.4 | +5.1 % |
| PDP (pJ) | 0.541 | 0.397 | +36.2 % |
{: .pj-table}

{% include site/project_parts/figure.liquid src="/assets/img/projects/booth-multiplier/plot_compare.webp" n=10 caption="Booth relative to the array baseline after layout. Bars below the dashed line favour Booth." %}

The answer to the opening question is **yes for area, no for delay and energy**. The reason is how each quantity scales with the number of rows $$m$$:

$$
\text{tree layers} = \left\lceil \log_{3/2} \tfrac{m}{2} \right\rceil
$$

$$
\text{tree area} \propto m
$$

For $$m = 5$$ this gives 3 layers and for $$m = 9$$ it gives 4. Halving the rows removes more than half of the tree's area, but only **one** layer of its depth at 8 bits, about 0.65 ns. The encoder adds a fixed cost of about 1.6 ns that does not shrink with fewer rows.

## Takeaways

- At 8 bits, radix-4 Booth is an **area optimization**: about a quarter smaller with a third less wire. For a delay- or energy-constrained design, the simpler **array multiplier** is the better choice.
- The final adder matters as much as the partial-product stage. With a carry-lookahead or parallel-prefix adder instead of a ripple-carry one, the Booth delay penalty would shrink to the encoder cost minus the saved layer.
- **Limits:** both designs were synthesized for minimum area at a relaxed clock, and power comes from 12 directed cases rather than typical data.
- **Next steps:** synthesis under a tight clock with a fast adder, power with random inputs, a 16-bit version (where Booth saves more layers), and an **approximate Booth** design that simplifies the low-order columns <a class="pj-cite" href="#ref-1">[1]</a>.

## References

<ol class="pj-refs">
<li id="ref-1">W. Liu, L. Qian, C. Wang, H. Jiang, J. Han and F. Lombardi, "Design of approximate radix-4 Booth multipliers for error-tolerant computing," <em>IEEE Transactions on Computers</em>, vol. 66, no. 8, pp. 1435–1441, 2017.</li>
<li id="ref-2">W.-C. Yeh and C.-W. Jen, "High-speed Booth encoded parallel multiplier design," <em>IEEE Transactions on Computers</em>, vol. 49, no. 7, pp. 692–701, 2000.</li>
<li id="ref-3">C. S. Wallace, "A suggestion for a fast multiplier," <em>IEEE Transactions on Electronic Computers</em>, vol. EC-13, no. 1, pp. 14–17, 1964.</li>
<li id="ref-4">C. R. Baugh and B. A. Wooley, "A two's complement parallel array multiplication algorithm," <em>IEEE Transactions on Computers</em>, vol. C-22, no. 12, pp. 1045–1047, 1973.</li>
</ol>

{% include site/lightbox.liquid %}
