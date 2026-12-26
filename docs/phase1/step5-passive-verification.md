# Phase 1, Step 5 — Passive verification

**Procedure:** [Phase 1 plan](plan.md), Step 5 · **Requirements:** [Step 1](step1-requirements.md) · **Parts and rules:** [Step 2](step2-components-and-rules.md) · **Tools:** [Step 3](step3-models-and-tests.md) · **Designs:** [Step 4](step4-array-optimisation.md)

**Question:** With which processing do the shortlisted layouts meet the passive requirements, computed in time?

**Inputs:** the Step 4 shortlist (12 designs: 6 families, 2 upper-frequency options), the Step 1 passive test conditions, the Step 2 microphone response, spreads and 48 kHz sample rate, the Step 3 tools.

**Kept fixed:** only direct sound from in front, no reflections (plan, simulation assumptions).

**Physical basis:**
- A passive map is the power over the whole band, 2 kHz to the upper frequency of the option. Low frequencies give a wide spot and high frequencies a narrow one, so the full-band spot lies between; unwanted peaks fall at different places at different frequencies, so in the full-band map they partly average out.
- A source at 0.5 m sends a curved sound front across the 200 mm board. A map that assumes a flat front (a source at infinity) is then misaligned: the spot widens and the level drops. The misalignment grows with the difference in curvature 1/r between the source and the distance the map assumes.
- 64 microphones with independent noise give 10 log₁₀ 64 ≈ 18 dB more signal than noise in the map. A noise-only map is flat on average; the window sets how far one map strays from flat, since a longer window holds more tones to average.

**Code and results:** [step5_passive_verification.m](../../simulation/scripts/step5_passive_verification.m) runs every design and writes its figures and tables to [results/step5](../../simulation/results/step5/).

## 5A. Sounds and microphones

**Maps.** Each map is the power over the whole passive band (P1) from the Step 3 beamformer, on the Step 3 scan grid (0.5°), in dB relative to the fixed power reference P_ref. A map is never rescaled to its own maximum.

**Sounds.** A source is a set of tones, one at every frequency the window holds a whole number of times (every 10 Hz for the 100 ms window), across the band. Over a whole window the power of each tone adds on its own, so their phases do not matter. Two spectra:
- **flat:** every tone the same power;
- **falling:** power falling as 1/frequency, −3 dB per octave, like speech and music.

Two independent sources use alternate tones (odd and even), so they share no frequency. A source's level is its mean power at the board centre; 0 dB equals P_ref.

**Microphones.** Each sound reaches every microphone from a point at 0.5 m or 5 m:
- delayed by its travel time, as a phase shift at each tone (exact, since each tone fits the window);
- weakened as 1/distance, relative to the board centre;
- weighted by the microphone's average response (Step 2, rising to +3.5 dB at 20 kHz).

The PDM filters are left out: they are the same for every microphone and flat within ±0.1 dB (Step 2).

**Noise.** Flat over the band, independent between microphones, mean power 1 (the level of a 0 dB source). One fixed record per design (random generator setting 2). The input SNR is the source level against this noise, at each microphone.

**Exact noise levels.** Map power is the square of a sum, so for noise scaled by a:

map(sound + a·noise) = map(sound) + a²·map(noise) + a·(cross part),

with the cross part = map(sound + noise) − map(sound) − map(noise). One noisy map per source therefore gives every input SNR exactly.

## 5B. Settings fixed here

Each setting is fixed once, for every design.

| Setting | Rule |
|---|---|
| Window | The shortest of 25, 50, 100 and 200 ms whose noise-only map varies by at most 1 dB (P10) for every design and each of 10 fixed noise records (settings 2 to 11), so the choice does not rest on one record. S1 counts the delay from the end of the window, so the window does not limit S1. |
| Aiming distance | Passive mode does not know the source distance, so the maps are aimed at one fixed distance. Plane-wave steering (aimed at infinity) is tried first on the 0.5 m pairs (P7, P8). If any fails, the maps are aimed at the distance whose curvature 1/r is the mean of 1/0.5 m and 1/5 m: 1/r = 1.1 per metre, r = 0.91 m. The curvature error is then 0.9 per metre at both ends of the range, the smallest one distance allows (aimed at infinity: 2.0 at 0.5 m; at 1 m: 1.0; at 2 m: 1.5). |
| Map step of the device | A quarter of the narrowest main response of any map. A peak between grid points then loses at most about 0.4 dB. It sets the processing load (5E); the measures use the 0.5° scan grid. |
| Speed of sound | 343 m/s in the processing, fixed; the true speed follows the room (5C). |

## 5C. Cases

Every case is at 0.5 m and 5 m (P3) and with both spectra, unless stated.

| Requirement | Case |
|---|---|
| P6, P9; unwanted peak | One source at each of the 9 standard positions (centre, 4 edge midpoints, 4 corners), input SNR 0, 10 and 20 dB. The unwanted peak is measured without noise. |
| V2 | One source in the worst outside direction of each design (Step 4 design card); its unwanted peaks inside the view. |
| P7, P8 | Four pairs 30° apart: horizontal and vertical about the centre, from the right edge midpoint and from the top-right corner toward the centre. The second source at 0 dB and at −6 dB; input SNR 20 dB. P8 reads the known level difference. |
| P10 | Noise only. |
| Part spreads | 10 boards. Each microphone gets a gain, phase and position error, spread evenly within the Step 2 limits: gain ±1.5 dB (the value at 20 kHz, used at every frequency), phase ±5°, sound-hole position ±0.1 mm. Microphone m has the same errors in every design (random generator setting 1). Cases: a source at the centre and at the top-right corner and the centre pair at −6 dB, at 5 m, flat spectrum, no noise. The spread starts at the Step 2 size and doubles until a Step 1 limit fails (up to 16 times). |
| Speed of sound | The slowest and fastest speed in the room (L3: 18–25 °C, 20–80 % humidity), 342.3 and 347.5 m/s (Step 2); a source at the centre and at the top-right corner. The direction error is checked against P6. |

**P5 and the unwanted peak.** Step 1 states P5 for the ideal response at every frequency; Step 4 has met it for every design. Step 5 measures the unwanted peak of the real full-band map, without noise, against the same −6 dB limit.

**Calibration** is studied only if the Step 2 spread size fails.

## 5D. Measures

The Step 3 measures (3D), on each map:
- **Main peak and direction error:** the local maximum nearest the true source, refined between grid points; the angle to the source.
- **Main response:** along rays from the peak, out to the first dip from which the map rises again by more than 0.1 % of the peak. A map that falls steadily to the edge of the view has **no unwanted peak** ("none" in the tables).
- **Unwanted peak:** the highest point of the view outside the main response, in dB relative to the main peak.
- **Width:** the −3 dB width of the horizontal and vertical cuts through the peak, in degrees of horizontal and vertical angle (the horizontal angle at 20° elevation overstates the true angle by up to 6 %, as in Steps 3 and 4). Not measured for the source outside the view.
- **Two sources:** the peaks nearest each source; the dip is the lowest point on the great circle between the two peaks below the weaker peak ("not separated" if both are one peak); the level error is the peak difference minus the true difference.
- **Noise floor:** the mean of the noise-only map over the view. **Contrast:** the main peak at 0 dB input SNR minus the noise floor. **Variation:** the highest minus the lowest point of the noise-only map in the view.

## 5E. Processing load (S1)

The device computes delay-and-sum over the view at its map step, at every tone of the window, 10 maps per second:

multiply-adds per second = 10 × (8 × 64 × directions × tones + 64 × 2.5 × n log₂ n),

the first term for the steering sums, the second for one FFT of n samples per microphone. Per microphone, direction and tone the sum takes one complex multiply-add (4 real ones), and one complex multiply (4 more) makes the next steering factor from the last; stored factors, at 16 bits for each part, would need 456 MB per map. The 20 kHz band is used, the larger of the two options.

| Processor | Speed | Source |
|---|---|---|
| ARM, peak | 667 MHz × 2 cores × 2 multiply-adds per clock | Step 2 (2A); the 2 per clock is **not confirmed**: the ARM timing tables (DDI0409) could not be read |
| ARM, usable | one third of the peak | **assumed**: real code with memory traffic reaches a fraction of the peak |
| FPGA | (220 − 3) multiplier blocks × 98.304 MHz | Step 2: 3 blocks go to the PDM filters |

**Verdict:** if the usable ARM speed covers the load, the ARM is enough; otherwise the FPGA must help, and its share of the multiplier blocks is reported. The time per map is for the processor that does the sums; the delay is that time plus one camera frame (1/30 s), against S1 (≤ 300 ms).

## Assumptions

- Direct sound only, from in front; no reflections (plan).
- Omnidirectional microphones with the Step 2 average response; the PDM filters are ideal (flat within ±0.1 dB).
- The phase spread is ±5° at every frequency. Step 2 gives ±5° up to 20 kHz, a ±0.7 µs delay spread, which is less than 5° below 20 kHz, so this is on the safe side.
- Air absorption is left out: it is the same at every microphone and only tilts the spectrum, which the two spectra already cover.
- Processing speed: the ARM figures above (2 multiply-adds per clock not confirmed; one third usable assumed).

## Required results

| Result | Content | File |
|---|---|---|
| Window table | For each window tried and design: lowest and highest variation over the 10 noise records, meets P10 | `step5_window.csv` |
| Aiming table | The 0.5 m pairs with each aiming distance tried: dip, peak error, level error, meets P7 and P8 | `step5_focus.csv` |
| Settings table | Window, aiming distance, map step of the device, speed of sound, each with its rule | `step5_settings.csv` |
| Single-source table | Every design, distance, spectrum and position: unwanted peak, widths, direction error without noise and at each input SNR, peak, contrast, noise floor | `step5_single.csv` |
| Two-source table | Every design, distance, spectrum, pair and level: errors, dip, level error, peaks | `step5_pairs.csv` |
| Noise table | Noise floor and variation of each design | `step5_noise.csv` |
| Spread table | Every design, spread size and board: unwanted peaks, direction errors, two-source dip and level error | `step5_spreads.csv` |
| Speed-of-sound table | Direction error at each true speed | `step5_sound_speed.csv` |
| Load table | Map step, directions, tones, load, processor speeds, verdict, time per map, delay, meets S1 | `step5_load.csv` |
| Summary | Every requirement of every design: worst value, pass | `step5_summary.csv` |
| Position maps | Each design: one source at each standard position, rows 0.5 m and 5 m with both spectra | `step5_maps_<design>.png` |
| Two-source maps | Each design: every pair and level, rows as above | `step5_pairs_<design>.png` |
| Noise maps | The noise-only map of every design | `step5_noise.png` |
| Spread figure | Worst unwanted peak, direction error, dip and level error against spread size | `step5_spreads.png` |
| Window figure | Worst variation of the 10 noise records against the window | `step5_window.png` |

## Results

Full run: 12 designs, 278 min.

**Settings.**
- **Window: 100 ms.** At 50 ms only grid_rc_o1 (0.98 dB) and rings_o1 (0.99 dB) meet P10; the others reach 1.00–1.26 dB. At 100 ms every design meets it, at 0.64–0.84 dB.
- **Aiming distance: 0.91 m.** Aimed at infinity, every design fails at least one 0.5 m pair: the dip falls to 0.01–0.60 dB and the level error reaches 2.1 dB. Aimed at 0.91 m, grid_rc_o1, rings_o1 and sunflower_o1 pass all 16 pairs.
- **Device map step: 1.99°**, which gives 989 directions.

**Requirements per design.** Each value is the worst over every case of that requirement. Bold marks a value that fails.

| Design | Unwanted peak (dB) | Unwanted peak, source outside the view (dB) | Direction error (°) | Direction error, true speed of sound (°) | Two-source dip (dB) | Level-difference error (dB) | Contrast (dB) | Noise-map variation (dB) | Largest spread meeting every limit | Result |
|---|---|---|---|---|---|---|---|---|---|---|
| *Requirement* | *P5: ≤ −6* | *V2: ≤ −6* | *P6: ≤ 5* | *P6: ≤ 5* | *P7: ≥ 0.5* | *P8: within ±1* | *P9: ≥ 10* | *P10: ≤ 1* | *at least 1× the Step 2 size* | |
| grid_sep_o1 | −9.1 | −9.1 | 0.38 | 1.03 | **0.49** | **1.83** | 17.7 | 0.64 | 1× | fails P7, P8 |
| grid_rc_o1 | −13.5 | −13.6 | 0.43 | 1.17 | 0.90 | 0.94 | 17.5 | 0.69 | 4× | **meets all** |
| rings_o1 | −16.0 | −16.4 | 0.47 | 1.23 | 0.97 | 0.85 | 17.3 | 0.72 | 8× | **meets all** |
| spiral1_o1 | −13.5 | −13.5 | 0.77 | 0.98 | 0.86 | **1.17** | 17.8 | 0.65 | 4× | fails P8 |
| spiralN_o1 | −13.5 | −13.7 | 0.33 | 1.02 | 0.95 | **1.05** | 17.8 | 0.79 | 4× | fails P8 |
| sunflower_o1 | −15.3 | −15.2 | 0.39 | 0.94 | 0.88 | 0.98 | 17.7 | 0.65 | 8× | **meets all** |
| grid_sep_o2 | −10.6 | −10.6 | 0.35 | 0.94 | **0.11** | **1.92** | 17.9 | 0.71 | none | fails P7, P8, spreads |
| grid_rc_o2 | −15.5 | −14.1 | 0.36 | 0.97 | **0.25** | **1.42** | 17.8 | 0.78 | 4× | fails P7, P8 |
| rings_o2 | −17.4 | −17.3 | 0.44 | 1.21 | **0.28** | **1.18** | 17.7 | 0.84 | 8× | fails P7, P8 |
| spiral1_o2 | −15.7 | −16.1 | 0.81 | 1.05 | **0.23** | **1.28** | 17.8 | 0.77 | 8× | fails P7, P8 |
| spiralN_o2 | −17.2 | −17.2 | 0.36 | 0.97 | **0.21** | **1.43** | 17.9 | 0.69 | 8× | fails P7, P8 |
| sunflower_o2 | −15.8 | −15.9 | 0.39 | 0.94 | **0.31** | **1.22** | 17.9 | 0.78 | 8× | fails P7, P8 |

In every design the two peaks of a pair lie within 2.8° of their sources (P7 allows 10°).

**Spot width, near against far.** The −3 dB width of the spot for a source at the centre, horizontal × vertical. It is the same at 0.5 m and at 5 m to within 0.1°. The main peak of a 0 dB source sits slightly below 0 dB; the column gives the lowest value over all positions and both spectra.

| Design | Width, flat spectrum (°) | Width, falling spectrum (°) | Lowest main peak at 0.5 m (dB) | Lowest main peak at 5 m (dB) |
|---|---|---|---|---|
| grid_sep_o1 | 8.1 × 11.2 | 12.3 × 17.1 | −0.43 | −0.37 |
| grid_rc_o1 | 9.0 × 8.1 | 13.7 × 12.4 | −0.66 | −0.59 |
| rings_o1 | 8.8 × 8.8 | 13.6 × 13.6 | −0.76 | −0.68 |
| spiral1_o1 | 8.6 × 9.7 | 13.0 × 14.8 | −0.33 | −0.22 |
| spiralN_o1 | 8.6 × 10.0 | 13.0 × 15.0 | −0.32 | −0.25 |
| sunflower_o1 | 8.8 × 8.9 | 13.3 × 13.6 | −0.38 | −0.30 |
| grid_sep_o2 | 10.9 × 14.7 | 15.2 × 20.5 | −0.21 | −0.14 |
| grid_rc_o2 | 11.7 × 13.7 | 16.2 × 19.0 | −0.24 | −0.18 |
| rings_o2 | 12.2 × 12.2 | 17.0 × 17.0 | −0.39 | −0.32 |
| spiral1_o2 | 11.9 × 13.1 | 16.5 × 18.2 | −0.25 | −0.15 |
| spiralN_o2 | 11.9 × 14.1 | 16.5 × 19.6 | −0.21 | −0.15 |
| sunflower_o2 | 11.8 × 12.1 | 16.4 × 16.7 | −0.24 | −0.16 |

Near and far give the same widths, and peaks within 0.11 dB of each other. That is what aiming at 0.91 m is meant to do: the same error at both ends of the range.

**Where the failures come from.**
- Every P7 and P8 failure is a pair whose second source is 6 dB weaker, almost always with the falling spectrum.
- Almost the same pairs fail at 0.5 m and at 5 m, with nearly the same values, so the cause is the width of the spot, not the distance.
- The weaker source sits on the side of the stronger source's spot. That fills the dip between them and lifts the weaker peak, so the weaker source always reads too strong.
- The falling spectrum puts most of its power at low frequencies, where the spot is widest. It is the case that decides.
- With the falling spectrum, every design whose spot is wider than 14.5° in any direction fails, and every design within 13.7° passes:
  - All 15 kHz designs are 15–20° wide, so all fail. **Passive mode needs the 20 kHz option;** O1 itself is decided in Step 7, with the active results.
  - At 20 kHz, grid_sep (17.1° vertical) and the two spirals (14.8° and 15.0° vertical) fail. Their spots are taller than they are wide, so the vertical pair fails in all three; spiral1 also fails the corner pair.
  - grid_rc, rings and sunflower are at most 13.7° wide and pass.
- spiral1 also has a direction error of 0.51–0.52° at the centre, even without noise: in opposite directions at 0.5 m and 5 m, from the aiming distance combined with its asymmetric layout. This is well within P6.

**Part spreads.**
- At the Step 2 size, every design meets every limit except grid_sep_o2, whose level error is 1.19 dB. No calibration is needed for the designs that pass.
- Margin above the Step 2 size: rings_o1 and sunflower_o1 still meet every limit at 8 times that size. grid_rc_o1 does at 4 times; at 8 times its level error reaches 1.02 dB on two of the 10 boards.

**Noise.**
- In every design the noise floor is −18.0 dB, as predicted (10 log₁₀ 64).
- The contrast is 17.3–17.9 dB, well above the 10 dB limit.

**Processing load (S1).**
- 989 directions × 1801 tones (2–20 kHz, every 10 Hz) need 9.21 × 10⁹ multiply-adds per second.
- That is 10.4 times the usable ARM speed (0.89 × 10⁹), so **the FPGA must help**. It needs 43 % of the FPGA's speed (21.3 × 10⁹).
- The ARM speed is not confirmed (5E), but the verdict does not depend on it: even the full peak speed, 2.67 × 10⁹ with no allowance for real code, is below the load.
- With all the free multiplier blocks doing the sums, each map takes 43 ms and the delay is 77 ms. With only the 43 % share, a map takes 100 ms and the delay is 133 ms. Both meet S1 (≤ 300 ms).

**Conclusion.**
- Three designs meet every passive requirement: rings_o1, sunflower_o1 and grid_rc_o1.
- In order of margin:
  - rings_o1: the lowest unwanted peak, the deepest dips, and every limit still met at 8 times the part spreads;
  - sunflower_o1: close behind, also within every limit at 8 times the spreads, with the smallest level errors under spreads;
  - grid_rc_o1: within every limit only up to 4 times the spreads.
- The settings are a 100 ms window and maps aimed at 0.91 m, with the 20 kHz option. The FPGA must help with the sums.
- The only thin margin is the level-difference error, P8: 0.85–0.98 dB against the 1 dB limit, on the 6 dB weaker pair with the falling spectrum. The next closest is the noise-map variation, P10: 0.65–0.72 dB against 1 dB. Every other requirement has a wide margin.

**Finish when:** at least one design meets the passive targets, or the failing requirements and their causes are identified. **Met.**
