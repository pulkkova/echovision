# Phase 1, Step 7 — Selection and handoff

**Procedure:** [Phase 1 plan](plan.md), Step 7 · **Requirements:** [Step 1](step1-requirements.md) · **Parts and rules:** [Step 2](step2-components-and-rules.md) · **Tools:** [Step 3](step3-models-and-tests.md) · **Designs:** [Step 4](step4-array-optimisation.md) · **Passive results:** [Step 5](step5-passive-verification.md) · **Active results:** [Step 6](step6-active-verification.md)

**Question:** Which single design is chosen, and what must the build check?

**Inputs:** the results of Steps 1–6.

**Code and results:** [step7_selection.m](../../simulation/scripts/step7_selection.m) reads the tables of Steps 2, 4, 5 and 6 and writes every table and the board figure to [results/step7](../../simulation/results/step7/). It runs in seconds; nothing is simulated again.

## 7A. Choice

- **Candidates:** the designs that meet every requirement of Steps 5 and 6.
- **Margin:** for each requirement with a limit, the distance from the worst value to the limit, as a share of the limit. For example, P4 allows 30°; a worst width of 28.2° leaves 6 %.
- **Rule:** the design whose thinnest margin is the largest is chosen. Every requirement with a limit counts: the Step 4 widths, unwanted peaks and pattern measure (P4, A4, P5, A5, F5), every Step 5 and Step 6 result including the part spreads, and the speeds (S1, S2).

## 7B. Upper frequency (O1)

O1 is the only open Step 1 option. It is decided from the evidence named in Step 1: the passive results (Step 5), the active results (Step 6) and audibility (Step 2, 2F).

## 7C. Microphone numbers

Step 2 (2H) fixes the connections: 32 data lines, two microphones on each (one sends after the falling clock edge, SELECT low; the other after the rising edge, SELECT high), and one 1:8 clock buffer, so each output feeds 8 microphones. Step 7 gives each board position its number:
- **Data lines:** the 32 pairs with the shortest total distance, found exactly over every possible pair (integer programming).
- **Clock outputs:** the pairs in clockwise order of their midpoints, seen from behind the board and starting straight up; every 4 pairs in turn share one output.
- **Numbers:** data line *k* carries microphones 2*k*−1 and 2*k*. On each line the first microphone clockwise is the odd one, SELECT low.
- **Check:** every group fits the clock-trace rule of Step 2 (2C: at most 51 pF of trace per buffer output, so the edge stays within 13 ns). The trace is the shortest chain through the group's 8 microphones, at 130 pF/m; its clock edge is 2.2 × 45 Ω × the load.

This is the channel map the FPGA uses (Phase 3). Connector positions and routing are PCB layout, in Phase 2.

## 7D. Parts and cost

Every part the device needs that Phase 1 selected, with its quantity and its price on 2026-12-26 (Digi-Key US; the transmitter from Parts Express). Each price says where it was read: the product page, or Digi-Key's listing as a web search shows it where the page could not be read. Where no price at the quantity needed was found, the single-unit price is used, an upper bound. The Zybo Z7-20, its 5 V power adapter and the HDMI cable are already owned: they are listed without a price and are not in the total. The board, its assembly and the supply and amplifier circuits are drawn and quoted in Phase 2. Capacitor dielectrics: C0G stable, X7R and X5R for larger values.

## 7E. Handoff

Every assumption of Steps 2–6 that only hardware can confirm, and every requirement still to be measured, is listed with the build phase of the [roadmap](../roadmap.md) that checks it.

## Required results

| Result | Content | File |
|---|---|---|
| Comparison table | Every requirement with a limit, for each candidate: worst value and margin | `step7_comparison.csv` |
| Requirement trace | Every Step 1 requirement: value, result of the chosen design, met, evidence | `step7_trace.csv` |
| Decision table | Every design decision: value, step, evidence, assumption, remaining risk | `step7_decisions.csv` |
| Design card | The Step 4 card of the chosen design | [step4_card_rings_o1.png](../../simulation/results/step4/step4_card_rings_o1.png) |
| Channel table | Every microphone: number, position, rotation (direction of the cell's long end, counterclockwise from +Y, seen from behind), data line, SELECT, clock output, Pmod port and pin, FPGA pin | `step7_channels.csv` |
| Clock-group table | Every clock output: microphones, data lines, longest pair, shortest chain, clock edge | `step7_groups.csv` |
| Board figure | Microphone numbers, data lines and clock groups on the board | `step7_board.png` |
| Parts list | Every part: use, quantity, price, its basis and where it was read; owned parts marked | `step7_parts.csv` |
| Build-check table | Every check left for the hardware, with its source and build phase | `step7_build_checks.csv` |

## Results

**Choice: rings_o1** ([step7_comparison.csv](../../simulation/results/step7/step7_comparison.csv)). Three designs meet every requirement of both modes. For each, its three thinnest margins:

| Design | P4 passive width (limit 30°) | P8 level difference (limit 1 dB) | Third thinnest | Largest part spread meeting every limit |
|---|---|---|---|---|
| **rings_o1** | **28.2°, 6.1 %** | 0.85 dB, 15 % | A6 distance, true speed of sound: 3.96 cm, 21 % | 8× |
| grid_rc_o1 | 29.3°, 2.4 % | 0.94 dB, 6 % | F5 pattern: Q = 0.88, 17 % | 4× |
| sunflower_o1 | 30.0°, 0.0 % | 0.98 dB, 2 % | A6 distance, true speed of sound: 3.96 cm, 21 % | 8× |

P4 is the thinnest requirement of every design, and P8 the second. rings_o1 has 2.5 times the margin of grid_rc_o1 on P4; sunflower_o1 meets P4 by less than 0.01°. rings_o1 also has the lowest unwanted peaks of both modes (−16.0 dB passive, −15.8 dB active) and keeps every limit at 8 times the part spreads.

**Upper frequency: 20 kHz** (passive 2–20 kHz, active 14–20 kHz).
- Passive: every 15 kHz design fails P7 and P8; their spots are 15–20° wide (Step 5).
- Active: the 20 kHz option gives the narrower spots (5–9° against 8–12°) and pulses (2.8 cm against 3.4 cm) (Step 6).
- Audibility: both options are audible, which A9 allows, and both meet the public exposure limits (Step 2, 2F).

**The chosen design:** 3 rings of 9, 22 and 33 microphones at 15.4, 49.6 and 94.8 mm from the centre, cells along the rings. Its design card: [step4_card_rings_o1.png](../../simulation/results/step4/step4_card_rings_o1.png).

**Requirement trace** ([step7_trace.csv](../../simulation/results/step7/step7_trace.csv)): every Step 1 requirement is met; the cost (L4), which has no target, is reported and judged below. Each row gives the value, the result and the file that shows it. The thinnest results:

| Requirement | Limit | rings_o1 |
|---|---|---|
| P4 passive width at 5 kHz | ≤ 30° | 28.2° |
| P8 relative power | ±1 dB | 0.85 dB |
| P10 noise-only map | ≤ 1 dB | 0.72 dB |
| A6 distance, 18–25 °C and 20–80 % humidity | ≤ 5 cm | 3.96 cm |
| C2 overlay | ≤ 5 % | 0.82 %, with the calibration at 2 m |
| S1 and S2 speed | 100 and 200 ms per map | 43 and 26 ms, with the FPGA doing the sums |

P5 and A5 have the same value at every frequency, −12.3 dB: Step 4 measures the unwanted peak over the region set by the top of each band, and both bands end at 20 kHz.

**Microphone numbers** ([step7_board.png](../../simulation/results/step7/step7_board.png), [step7_channels.csv](../../simulation/results/step7/step7_channels.csv), [step7_groups.csv](../../simulation/results/step7/step7_groups.csv)):
- 30 of the 32 data lines join two neighbours on one ring, 18 mm apart at most.
- The rings hold odd numbers of microphones (9 and 33), so two lines must cross between rings: 3–4 (inner to middle, 34 mm) and 59–60 (middle to outer, 45 mm).
- Each clock output serves one sector of the board. The shortest chain through its 8 microphones is 142–166 mm, 18–22 pF; the clock edge is then 9.7–10.1 ns. Step 2 (2C) allows 51 pF of trace per output, about 395 mm, so at least 229 mm is left for the run from the buffer.

**Parts** ([step7_parts.csv](../../simulation/results/step7/step7_parts.csv)), prices of 2026-12-26:

| Part | Use | Quantity | Unit price (USD) | Total (USD) | Price read from |
|---|---|---|---|---|---|
| IM72D128V01XTMA1 | microphone | 64 | 1.82 (at 50 or more) | 116.53 | product page |
| 1 µF 0402 X5R | microphone supply | 64 | 0.19 (single unit) | 12.16 | search listing |
| 100 nF 0402 X7R | microphone supply | 64 | 0.0136 (at 50 or more) | 0.87 | product page |
| CDCLVC1108PWR | clock buffer, 1:8 | 1 | 5.55 | 5.55 | product page |
| 100 Ω resistor, 0402 | end of the clock cable | 1 | 0.10 | 0.10 | estimate |
| 100 pF capacitor, 0402 C0G | end of the clock cable | 1 | 0.10 | 0.10 | estimate |
| PAM8302AASCR | transmitter amplifier | 1 | 0.66 | 0.66 | search listing |
| ND16FA-6 | transmitter | 1 | 8.98 | 8.98 | product page (Parts Express) |
| Pmod cable, 2 × 6 pins, 7 inch (240-109) | board to Zybo | 5 | 5.00 | 25.00 | product page |
| Pcam 5C (410-358) | camera | 1 | 53.00 | 53.00 | search listing |
| Zybo Z7-20 | processing and video output | 1 | owned | – | – |
| Zybo power adapter, 5 V | power (L2) | 1 | owned | – | – |
| HDMI cable | video to the display | 1 | owned | – | – |
| **Total to buy** | | | | **222.95** | |

For one prototype the cost is acceptable (L4). The microphones and the camera are set by the requirements (F1, F3) and are three quarters of the total; every other part together costs 53 USD. The 7-inch cables (0.18 m) are shorter than the 0.3 m Step 2 assumed, which only adds timing margin.

**Decisions** ([step7_decisions.csv](../../simulation/results/step7/step7_decisions.csv)): 17 decisions, each with its value, the step that made it, the evidence, the assumption it rests on and the remaining risk. The layout, the upper frequency and the microphone numbers are made here; every other decision was made in Steps 2–6.

**Build checks** ([step7_build_checks.csv](../../simulation/results/step7/step7_build_checks.csv)):

| Phase | Check | Source |
|---|---|---|
| 2 | Connector positions, routing and trace lengths; data traces within the 0.3 m assumed (1.3 m allowed) | Step 2 (2C, 2H) |
| 2 | Clock trace load of each buffer output at most 51 pF, chain included (about 395 mm at 130 pF/m) | Step 2 (2C, 2H), Step 7 |
| 2 | Camera mount: lens within 0.5 mm of the centre, entrance at most 12 mm behind the front face, tilt at most 1° | Step 2 (2G) |
| 2 | Transmitter mount at its drawn centre, flange 2 mm above the top edge | Step 2 (2C) |
| 2 | Space behind the board for the rear isolation | plan (simulation assumptions) |
| 2 | PCB maker: 4 layers, 0.3 mm holes, sound holes within 0.1 mm | Step 2 (2A) |
| 2 | Zybo 3.3 V regulator accuracy (at most 3.6 V at the board) and the rail's own load | Step 2 (2H) |
| 2 | FPGA output resistance at most 47 Ω (from the FPGA maker's electrical model of the pin, IBIS), or a different termination; 10 pF clock input, 100 Ω cable, up to 1 kΩ in series on JA | Step 2 (2H) |
| 2 | Stock and quote, including the board, its assembly and the supply and amplifier circuits | roadmap, Step 7 |
| 2 | Live 1280 × 720 video at 30 frames/s through the lens hole | Step 1 (C1) |
| 3 | Every channel comes from the microphone of the channel table | Step 7 |
| 3 | PDM timing from the final FPGA constraints (margin: Step 2, 2H) | Step 2 (2H) |
| 3 | Clock settings confirmed by the FPGA tools | Step 2 (2H) |
| 3 | Noise floor after the filters matches the datasheet signal-to-noise ratio | Step 2 (2E) |
| 3 | Microphone performance at 3.3 V equals its 1.8 V data | Step 2 (2B) |
| 3 | Fixed delay of the PDM filters, measured once and subtracted | Step 6 (unknowns) |
| 4 | ARM speed (2 multiply-adds per clock, a third usable) | Step 5 (5E) |
| 4 | Camera calibration at 2 m | Step 1 (C2), Step 2 (2G) |
| 4 | Gain and phase spreads of the real microphones (assumed ±1.5 dB, ±5°) | Step 2 (2A) |
| 4 | Rear sound and room reflections, not simulated | plan (simulation assumptions) |
| 4 | Passive requirements P4–P10 and S1 measured | Step 5 |
| 5 | Amplifier wake-up within 100 ms and its switch-off click | Step 2 (2F) |
| 5 | Chirp level 70 dB SPL at 1 m | Step 1 (A9), Step 2 (2F) |
| 5 | Transmitter ringing ends within the gap between the device's direct-sound cut and the nearest echo (Step 2, 2F) | Step 6 (unknowns) |
| 5 | Fixed delay of the amplifier, measured once and subtracted | Step 6 (unknowns) |
| 5 | Echoes of real reflectors: shape, edges, surface | Step 6 (unknowns) |
| 5 | Microphone rise of up to 3.5 dB near 19 kHz: range width and side peaks | Step 6 (unknowns) |
| 5 | Transmitter position as mounted | Step 6 (unknowns) |
| 5 | Active requirements A4–A8 and S2 measured | Step 6 |
| 6 | Both modes over 18–25 °C and 20–80 % humidity, mode switching, long operation, safe transmitter output; actual cost | roadmap |

**Conclusion.**
- **rings_o1 with the 20 kHz option** is the Phase 1 design: every requirement of both modes is met, with the largest margin on the thinnest requirement (P4, 6.1 %, against 2.4 % for the next design).
- Its microphones are numbered for the FPGA; 30 of 32 data lines join ring neighbours, and the clock edge stays within 13 ns with wide room for the routing.
- The parts to buy cost 223 USD, without the board, its assembly and the Phase 2 circuit parts; the Zybo, its power adapter and the HDMI cable are owned.
- 30 checks are left for the hardware, each with its build phase.

**Finish when:** one consistent design is selected, its evidence is documented, and every physical check is assigned to a build phase. **Met.**
