# Phase 1, Step 3 — Models and tests

**Procedure:** [Phase 1 plan](plan.md), Step 3 · **Requirements:** [Step 1](step1-requirements.md) · **Parts and rules:** [Step 2](step2-components-and-rules.md)

**Question:** Does every tool used in Steps 4–6 give the right answer?

**Inputs:** Step 1 requirements, Step 2 parts and rules.

**Method:** every tool is written once, used for every layout family, and compared once with an answer known in advance. Step 3 sets no requirement or rule value, with one exception: the pattern limit F5, which Step 1 left to this step. It also fixes the method settings (grid steps and similar). Each setting is the coarsest value for which halving it changes the result by less than a stated amount.

**Code and results:** [step3_models_and_tests.m](../../simulation/scripts/step3_models_and_tests.m) runs every check and writes its figures and tables to [results/step3](../../simulation/results/step3/). The shared functions are grouped by subject, one function per file ([plan](plan.md#matlab-organisation)):

| Folder | Contents |
|---|---|
| [+geom](../../simulation/+geom/) | Coordinates, directions, the camera's view (3A, 3H) |
| [+layouts](../../simulation/+layouts/) | The six families: parameters → 64 positions and rotations (3B) |
| [+rules](../../simulation/+rules/) | Microphone cell, keep-out areas, pattern measure, rule checker (3B, 3E) |
| [+acoustics](../../simulation/+acoustics/) | Delays, ideal response, simulated signals, beamformer, echo map, speed of sound (3C) |
| [+measures](../../simulation/+measures/) | Measures of a response or a map, the score, verification measures (3D, 3E) |
| [+search](../../simulation/+search/) | Scoring a design, and the search for the best design (3F) |
| [+plots](../../simulation/+plots/) | Drawing shared by every step |
| [parameters.m](../../simulation/parameters.m) | Every value, with its source; Step 3 adds the method settings and conventions |

## 3A. Coordinates

The origin is the array centre, and the board lies in the Y–Z plane:
- **+X** points forward, **+Y** right (seen from behind the board, as in the camera image), **+Z** up.
- The horizontal angle **a** is positive toward +Y, the vertical angle **e** positive toward +Z.
- A direction is the unit vector **u** = (cos e cos a, cos e sin a, sin e).
- Microphone m has its sound port at **r_m** = (0, y_m, z_m) and its rotation **φ_m** about +X, from +Y toward +Z. The rotation is the direction of the long end of its cell (the end with the capacitors).

The board is flat, so only the Y and Z parts of a direction, (u_y, u_z), affect the array. In these two coordinates a change of source direction only moves the response; its shape stays the same. Every direction in front lies inside the circle u_y² + u_z² ≤ 1. Figure: [step3_coordinates.png](../../simulation/results/step3/step3_coordinates.png).

## 3B. Layout families

Each family places 64 microphones on a simple shape. Along the shape, every family spaces them by the same law:

x(t) = a + (b − a) S(t),  S(t) = (gᵗ − 1)/(g − 1)  (S(t) = t for g = 1),  t from 0 to 1 in equal steps.

**g** is the spacing ratio: the spacing at the outer end is g times the spacing at the inner end. g = 1 is even spacing; g ranges from 1 to 4. So no layout has tight clusters or sudden jumps, and every parameter has a visible meaning.

| Family | Shape | Integer | Ranges |
|---|---|---|---|
| Grid, separable | Straight rows and columns, each axis mirrored about 0. Each half axis runs from x_in to x_out by the spacing law | columns 4, 8, 16 | x_in 10–40 mm, x_out 50–95 mm, g 1–4 |
| Grid, row-and-column | Each row and each column follows the spacing law. From the centre row to the edge row, x_out changes by the factor bow and g changes from g_c to g_e (the same for columns), so rows and columns curve gently | columns 4, 8, 16 | as above; bow 0.8–1.25 |
| Concentric rings | Ring radii run from r_in to r_out by the spacing law. Each ring holds microphones in proportion to its radius divided by its gap to the next ring (at least 3), so the spacing around a ring matches the gap between rings. Ring k is turned by (k − 1)·twist of its own spacing | rings 2–6 | r_in 10–40 mm, r_out 50–95 mm, g 1–4, twist 0–0.5 |
| Single-arm spiral | One arm at angle θ₀ + 2π·turns·w, with w from 0 at the inner end to 1 at the outer end; its radius runs from r_in to r_out by the spacing law, and the microphones sit along the arm by the same law. One g grows both the gap between turns and the step along the arm, so the arm looks alike at every radius | — | turns 1–4; radii, g as above |
| Multi-arm spiral | The same arm, repeated at equal angles | arms 2, 4, 8 | turns 0.25–1.5 per arm |
| Sunflower | Each microphone turned by the golden angle (137.5°) from the last. R² runs from r_in² to r_out² by the spacing law, so g is the area per microphone at the edge over that at the centre (g = 1 is the classic even sunflower) | — | radii, g as above |

Each family has one spacing ratio g (the grids: one for the columns and one for the rows), and it acts on all the family's spacings together. Growing only the step along a spiral arm, while the gap between turns stays even, breaks the arm apart at g = 4. Growing both keeps a clean spiral at every g from 1 to 4.

Left out on purpose:
- **16 arms:** 4 microphones per arm look like spokes, not a spiral.
- **7–8 rings:** the inner rings keep only 3–4 microphones and no longer look like rings.

The microphone rotation is one of the three Step 2 options:
- **equal:** every long end points toward +Z;
- **radial:** the long end points away from the centre;
- **along:** the long end points along the family's shape, toward increasing t: along the rows for grids, around the circle for rings and the sunflower.

**Pattern measure.** Every microphone has pattern neighbours:
- **grids:** its row and column neighbours;
- **rings:** its two neighbours on its ring;
- **spirals:** its neighbours along its arm;
- **sunflower:** up to four microphones on the two spiral rows through it. Their index offsets are two consecutive Fibonacci numbers. Each microphone takes the pair of rows that lies closest around it, so two microphones need not take each other.

For each microphone, q = (distance to the nearest microphone that is not a pattern neighbour) / (distance to its second-nearest pattern neighbour). With q ≥ 1 the eye links the dots along the pattern by distance alone, with no lines drawn. **Q** is the share of microphones with q ≥ 1. It is the same measure for every family.

**F5 limit: Q ≥ 0.75**, set from [step3_pattern.png](../../simulation/results/step3/step3_pattern.png). The figure shows six designed layouts per family on the board, with the lens hole and keep-outs. Each row starts with the family example (g = 2), then shows g = 1 and g = 4, then moves the family's own parameter toward crowding: inner gap, fewer rows, more rings, more turns or more arms. Every layout passes every Step 2 rule. Microphones in orange (q < 1) are not part of a visible pattern.
- **At Q ≥ 0.75 every layout looks like its family.** Examples: grids with four straight rows or columns (0.75, 0.81); 4-turn spirals (0.88, 0.89); 8 short arms (0.88); every sunflower (0.94–1).
- **At Q ≤ 0.62 none does.**
  - 8 arms at 0.375 turns (0.62) and 4 arms at a full turn (0.06) look like spokes.
  - Four rings starting at 25 mm (0.58) and five rings (0.03) look like spokes.
  - A 4-turn spiral with even spacing (0.45): its turns merge.

So the limit lies between the lowest layout that looks right (0.75) and the highest that does not (0.62). 0.75 is the strictest limit that still keeps every layout that looks right. The spacing law keeps every grid and every sunflower at Q ≥ 0.75 over its whole range. Rings and spirals can still crowd, and F5 removes those layouts. The value is recorded in Step 1 F5.

**Examples:** the first layout of each row of the pattern figure, with radial rotation, is the family's example. It is the test layout for the rest of Step 3: [step3_families.png](../../simulation/results/step3/step3_families.png).

**Checks** ([step3_checks.csv](../../simulation/results/step3/step3_checks.csv), part 3B):
- **Distinct positions and symmetry.** 200 parameter sets per integer value (the first 200 Halton points, as in the search), with the three rotations in turn. Every set gives 64 distinct positions with its expected symmetry: grids mirrored left–right and top–bottom; multi-arm spirals unchanged when turned by one arm; every ring evenly spaced. The largest symmetry error is 5 × 10⁻¹⁶ m.
- **Pattern measure.** It passes the example of every family and fails a disordered copy of it, in which every microphone is moved by half the typical spacing, in a direction taken from the Halton sequence. A direction turned by the golden angle from one microphone to the next would not do: it only shifts the sunflower along its own spirals.

## 3C. Array model

The microphones are ideal: they hear every direction equally, all have weight 1, and the sum is divided by 64. A distant source in direction u reaches microphone m with the delay −r_m·u/c. The array is steered to direction v by delaying each signal to match. Its power response is

A(v) = |(1/64) Σ_m exp(j2π r_m · k)|²,  k = f(u − v)/c.

The response depends on frequency, source and steering direction only through k, so it is written **B(k)**. One map of B over k gives the response at every frequency, source and steering direction. Delays are applied as phase shifts at each frequency; this is exact when each tone fits a whole number of cycles in the analysis window.

**Checks,** on the example of every family (part 3C):
- **Pair delay:** equals the hand calculation −(Δy cos e sin a + Δz sin e)/c to within 3 × 10⁻²⁰ s.
- **Near-source delay:** for a source 0.5 m straight ahead, equals the hand calculation (√(0.5² + y² + z²) − 0.5)/c to within 4 × 10⁻¹⁹ s.
- **Simulated beamformer:** a 5 kHz tone, delayed to every microphone and beamformed over the view, equals A(v) to within 2 × 10⁻¹⁵, which is the rounding error of the computer: [step3_model.png](../../simulation/results/step3/step3_model.png). With a 15 kHz tone added, the 2–10 kHz band gives the 5 kHz map alone, to within 8 × 10⁻¹⁵. Several signals beamformed in one call give the same maps as one at a time, to within 1.4 × 10⁻¹⁵.
- **B(k):** equals A(v) on its grid to within 1.4 × 10⁻¹⁵. Its strongest unwanted peak equals the full measure of 3D within 0.0014 dB at 2, 7.46 and 20 kHz, for sources at the centre, at an edge and outside the view.

**Echo tools** (used by Step 6). The device sends a chirp from the transmitter t and records the echoes. The transmitter centre is at t = (0, 0, 118.25 mm): 2 mm above the board's top edge plus half its 32.5 mm flange (Step 2).
- **Echo time:** from the transmitter to a point q and back to microphone m, counted from the chirp start: t_m = (‖q − t‖ + ‖q − r_m‖)/c. A map cell is a point q = r·u; its distance r is measured from the array centre.
- **Echo map:** each microphone signal is correlated with the sent chirp (multiplied by it and summed, at every delay) over the active band and read at that microphone's echo time for the cell. The 64 results are averaged, and the map value is their power.
  - A passive map adds power frequency by frequency, because the sound is unknown. The chirp is known, so here all frequencies are added with their phases first. That turns each echo into a short pulse at its travel time, and the time gives the distance.
  - Only the positive frequencies are used, so the power is the smooth outline of the pulse, without the 14–20 kHz ripple inside it.
  - As in the beamformer, the delays are phase shifts, so the result is exact.
  - An echo of level 1 at every microphone gives exactly 1 (0 dB) at its cell.
  - With one microphone the map is the correlation itself, so one function gives both tools.

**Checks** (part 3C) use a flat 3 ms chirp over 14–20 kHz, ideal microphones, equal echo levels and a 30 ms record. The record is longer than the latest echo of A2, which ends at 26.4 ms for 4 m (Step 2).
- **Echo time:** for a reflector 1.5 m straight ahead, equals the hand calculation (√(1.5² + t_z²) + √(1.5² + y² + z²))/c to within 2 × 10⁻¹⁸ s.
- **Correlation:** a chirp delayed by 10.0123 ms, between samples, gives exactly 1 at that delay (to within 3 × 10⁻¹⁵), and the highest value on a 0.1 µs grid is at it. An 8 kHz tone outside the band changes nothing (6 × 10⁻¹⁵).
- **Echo map,** point reflector at (12.3°, −7.2°) and 1.7342 m, for every family:
  - the map is 1 at its cell, to within 2 × 10⁻¹⁵;
  - the angle map at its distance, read by the measures of 3D, peaks within 0.017° of its direction;
  - the distance profile along its direction peaks 0.2 mm from its distance, the nearest point of the 1 mm profile;
  - several signals in one call give the same maps as one at a time, to within 1.4 × 10⁻¹⁵.

Figure: [step3_echo.png](../../simulation/results/step3/step3_echo.png), for the rings example.

**Range width of this chirp: 2.77 cm.** A perfectly flat band of B = 6 kHz would give 0.886·c/(2B) = 2.53 cm. The chirp's power falls to a quarter at the band edges, and that widens the pulse. Its first side peaks in distance are at −12.6 dB. Both depend on the chirp's taper, which Step 6 sets.

**Speed of sound** (used by Steps 2, 5 and 6): computed from the temperature and humidity, with air as an ideal mixture of dry air and water vapour. **Check** (part 3C): at the room's two corners of Step 1 L3 it gives 342.28 m/s (18 °C, 20 %) and 347.54 m/s (25 °C, 80 %), against 342.41 and 347.64 m/s from Cramer (1993) (J. Acoust. Soc. Am. 93(5), 2510–2516; 101.325 kPa, 400 ppm CO₂). Both are within 0.2 m/s; they read about 0.13 m/s low because the mixture leaves out the argon in air.

## 3D. Measures

Each measure is written once and works on any response. An ideal response is computed exactly at any direction; a simulated map is known on the scan grid and read between its points by smooth (cubic spline) interpolation in a and e.

| Measure | Definition |
|---|---|
| Main peak | The highest point of the map nearest the true direction, refined by a parabola through its neighbours in a and in e |
| Main response | The region around the main peak. Along each of 360 rays from the peak it ends at the first minimum after which the response rises again by more than 0.001 of the peak (−30 dB). Smaller ripples do not end it, so its edge does not depend on the grid step |
| Width | Distance between the first −3 dB points on each side of the peak, on the horizontal and on the vertical line through it. Each point is found by stepping 0.5° along the line, then halving the step down to 0.005°. *Unresolved* if the response rises again or the line ends before −3 dB |
| Strongest unwanted peak | The highest value in the view outside the main response, in dB relative to the main peak; *none* if the main response has no edge. The view is sampled by the scan-grid points inside it and by points along its outline at the same step, so a peak on the view edge is found like one inside |
| Direction error | Angle between the main peak and the true direction |

An ideal response always has its main peak exactly at the true direction. Step 4 uses the width and the score (3E) of ideal responses; Steps 5 and 6 use all five measures on simulated maps.

**Verification measures** for Steps 5 and 6:
- **relative-power error:** map level difference of two sources minus their true level difference;
- **noise floor:** mean power of the noise-only map over the view;
- **variation:** largest minus smallest dB value of a map over the view;
- **contrast:** main peak above the noise floor;
- **two-source dip and echo-pair dip:** weaker peak minus the lowest value between the two peaks, or *not separated* if there is no minimum between them;
- **range width:** −3 dB width of a distance profile;
- **distance error:** distance of the profile peak nearest the true value, minus the true value;
- **side peak in distance:** the highest value of a distance profile outside its main response, in dB relative to the main peak, or *none*. The main response ends as on a map: at the first minimum after which the profile rises again by more than 0.001 of the peak.

**Checks** (part 3D, [step3_line.png](../../simulation/results/step3/step3_line.png), [step3_line.csv](../../simulation/results/step3/step3_line.csv), [step3_grid.csv](../../simulation/results/step3/step3_grid.csv)):
- **Even line, 8 microphones 0.44λ apart, 10 kHz, source at 10°:** the width is 14.7869° against an exact 14.7869°. The strongest unwanted peak is −12.7973 dB against an exact −12.7973 dB.
- **The same line at 1.5λ spacing:** a repeated main peak is reported at 0.000 dB, on its exact line u_y = sin a₀ − λ/d. A line array's response depends only on u_y, so its repeated peak is a ridge on the map, not a point.
- **A map with no minimum:** no unwanted peak is reported.
- **A map read from the scan grid,** for the example of every family at 5 and 20 kHz, with the source between grid points at (12.3°, −7.2°): the main peak lies within 0.017° of the true direction. The widths and the strongest unwanted peak equal those of the exact response within 0.0002° and 0.0002 dB.
- **Verification measures:** each equals the exact value of a profile built for it, including *not separated*. The side peak of a sinc² profile is −13.26 dB, its exact value, and a profile without a minimum reports none.

## 3E. Score and rule checker

**Score.** Step 1 asks for every frequency of each band, every source in front (V2) and every steering direction in the view. Together these conditions reach the values

k = f(u − v)/c,  u any direction in front, v in the view, f up to the top frequency f_top.

In (u_y, u_z), the differences u − v form the view turned through 180° and widened by 1 on every side. Scaled by f/c, this region grows with f, and the main response in k is the same for every condition. So the worst unwanted peak over all conditions is the highest value of B outside the main response, in this one region at f_top. The score is computed exactly that way: one grid of k, plus points along the region's outline at the same step. It needs no frequency step and no grid of sources.

**The score is that peak minus the Step 1 limit**, in dB. A design meets the unwanted-peak requirement when its score is at most 0 dB. The active band ends at the same frequency as the passive band in both options, and both modes have the same −6 dB limit, so both modes have the same score.

**Checks,** on the example of every family (part 3E):
- **Upper bound:** no condition, over the 8 standard frequencies and 357 source directions out to 90°, exceeds the score by more than 0.002 dB.
- **Reached:** the condition built from the score's own k reaches it in the full measure within 0.02 dB.

**Limits on every design:** the widths of Step 1 at their frequencies (P4: ≤ 30° at 5 kHz; A4: ≤ 15° at the lower active edge) for every standard position, and every rule. A design whose main response has no edge along some ray cannot be measured, so it fails. Otherwise that whole ray would count as main response, and a peak on it would be missed.

**Rule checker.** One function checks every rule and reports how far each is broken; a rule passes at 0 or less:
- cells do not overlap;
- no cell lies within 8.0 mm of the centre (lens hole and clearance);
- every cell lies within ±99 mm (board edge margin);
- no cell lies within the 4 mm keep-out of a corner screw;
- pattern Q ≥ 0.75.

The cell is −1.67 to +4.33 mm along and ±1.85 mm across, measured from the sound port (Step 2). It is defined once, and Step 2 draws it from the same function. 42 hand-made layouts test every rule at rotations 0°, 45°, 90°, 180° and 270°, and a mixed 0°/90° pair. Each layout sits 1 µm clear of or 1 µm over its limit, by hand geometry. Every one gives the expected result: [step3_checker.png](../../simulation/results/step3/step3_checker.png).

## 3F. Search

**Why a search.** The model gives the score of any one design exactly. No formula gives the design with the lowest score: the score is the highest of many unwanted peaks, and every parameter moves all of them at once. So designs are tried and compared. Step 4 uses this search on every family; Step 3 checks it on a case whose best design is known.

**Ranking.** Designs are ranked by score. A design that breaks a rule or a limit ranks after every design that does not: it is given 100 dB plus how far it breaks them.

**Method,** the same for every family and integer value. It uses no random numbers, so the same inputs always give the same result.
1. **Sample:** N parameter sets spread evenly over the parameter ranges (the first N points of the Halton sequence, a fixed sequence that fills a range more evenly than random points). The response of each set is computed once; the rules are checked for every rotation, since the rotation changes only the rules.
2. **Refine:** for each rotation, the best M sets are improved one parameter at a time. Each step tries ±0.125 of the parameter's range, one parameter after another, and moves on the first gain of more than 0.001 dB. When no step gains, the step is halved, down to 1/512. Because each move must gain at least 0.001 dB, every refinement ends.

The best refined design of each rotation is the result. Every sampled set and every refinement end is saved.

**Check** (part 3F, [step3_search.png](../../simulation/results/step3/step3_search.png), [step3_search.csv](../../simulation/results/step3/step3_search.csv), all records in [step3_search.mat](../../simulation/results/step3/step3_search.mat)):

The case is the separable-grid example (8 × 8, inner 12 mm, outer 85 mm, radial rotation) with only the column and row spacing ratios (g_y, g_z) free, searched with the Step 4 sizes N = 4000 and M = 20. A 41 × 41 scan of these two values, then a 41 × 41 scan of the cell around its best, gives the true best.

| Check | Value | Limit |
|---|---|---|
| The scan's best meets every rule and limit | rank 2.54 dB | < 100 dB |
| The search reaches the scan's best | 2.49 dB, 0.05 dB below it | at most 0.2 dB above it |

The search used 6007 evaluations, against 3362 for the two scans; it costs more here because it does not know that only two values are free. The score contours are rectangles because the grid is separable: the unwanted peaks along Y depend only on g_y, those along Z only on g_z, and the score is the higher of the two. Near the best the score hardly changes with g_z, because there the Y peak sets it. So the search and the scan end at different g_z with almost the same score. Both are 2.5 dB above the −6 dB limit: no design in this two-value plane meets the unwanted-peak requirement. That does not affect a check of the search.

## 3G. Code values

Each value used in the code is printed and found in the text of its document: 29 values, every one a match ([step3_values.csv](../../simulation/results/step3/step3_values.csv)). Each field of parameters.m names its Step 1 ID or Step 2 section.

## 3H. Conventions

**Viewing area.** The lens maps image radius ρ to angle θ. An odd polynomial θ = k₁ρ + k₃ρ³ + k₅ρ⁵ passes exactly through the three full-sensor half-angles of the lens data:

| Coefficient | Value |
|---|---|
| k₁ | 367.92 rad/m |
| k₃ | −4.103 × 10⁶ rad/m³ |
| k₅ | 1.613 × 10¹² rad/m⁵ |

Its slope at the centre gives a focal length of 2.718 mm, inside the lens's 2.78 mm ± 5 %, which cross-checks the fit. The 720p image area (3.584 × 2.016 mm) then covers:

| Part of the image | Direction |
|---|---|
| Edge midpoints | ±38.13° horizontal, ±21.10° vertical |
| Corners | (±40.77°, ±20.17°) |
| Map axes (smallest rectangle holding the image) | ±40.77° × ±21.10° |

The view used by the measures is the image outline itself: [step3_view.png](../../simulation/results/step3/step3_view.png).

| Convention | Value |
|---|---|
| Standard positions | Image centre, 4 edge midpoints, 4 corners ([step3_positions.csv](../../simulation/results/step3/step3_positions.csv)) |
| Standard frequencies, 20 kHz option | Passive 2.00, 2.78, 3.86, 5.37, 7.46, 10.36, 14.39, 20.00 kHz; active 14.00, 16.73, 20.00 kHz |
| Standard frequencies, 15 kHz option | Passive 2.00, 2.80, 3.91, 5.48, 7.66, 10.72, 15.00 kHz; active 10.00, 12.25, 15.00 kHz |
| Scan grid | a and e from −90° to 90°, step 0.5° |
| Display grid | 0.25°, through 0°, over the map axes |
| Ideal map scale | 0 to −20 dB relative to the main peak: the −6 dB limit sits in the upper third, the −10 dB goal at the middle, and 1 % power at the bottom |
| Verification map scale | −40 to +5 dB relative to P_ref |
| Echo map scale | −40 to 0 dB relative to the main peak: echo levels span about 50 dB over distance and tilt, so each echo map shows its own echo and what lies near it |
| Power reference P_ref | The power one microphone receives from a source of unit level: such a source shows 0 dB |

## Method settings

Each setting is halved (or the count doubled) on the example of every family, and the change compared with its tolerance ([step3_convergence.csv](../../simulation/results/step3/step3_convergence.csv)):

| Setting | Value | Refined | Measure | Change | Tolerance |
|---|---|---|---|---|---|
| Scan step | 0.5° | 0.25° | main peak position | 0.021° | 0.05° |
| | | | width | 0.0008° | 0.05° |
| | | | strongest unwanted peak | 0.019 dB | 0.05 dB |
| k step | 0.25 /m | 0.125 /m | score | 0.006 dB | 0.05 dB |
| Rays | 360 | 720 | score | 0 dB | 0.05 dB |
| View outline points | 51 per edge | 204 | score | 0.00003 dB | 0.05 dB |
| Ray step | 0.002 | 0.001 | strongest unwanted peak | 0 dB | 0.05 dB |
| Width step, tolerance | 0.5°, 0.005° | 0.25°, 0.0025° | width | 10⁻⁷° | 0.005° |
| Width sources | 9 standard positions | 548 over the view | worst width | 0° | 0.1° |
| Frequency step of curves | 1/24 octave | 1/48 | worst centre unwanted peak | 0.019 dB | 0.05 dB |
| Rise that ends the main response | 0.001 | 0.0001 | score | 0 dB | 0.05 dB |
| Distance step of a range profile | 1 mm | 0.5 mm | range width | 0.001 mm | 0.5 mm (1 % of the 5 cm of A6) |

A peak read on a range profile lies within half a step of the true distance, 0.5 mm at the 1 mm step.

The search sizes N and M are fixed in Step 4, on real cases (N = 4000, M = 20).

## Required results

| Result | File |
|---|---|
| Coordinate figure | [step3_coordinates.png](../../simulation/results/step3/step3_coordinates.png), [csv](../../simulation/results/step3/step3_coordinates.csv) |
| Family and pattern figures | [step3_families.png](../../simulation/results/step3/step3_families.png), [csv](../../simulation/results/step3/step3_families.csv); [step3_pattern.png](../../simulation/results/step3/step3_pattern.png), [csv](../../simulation/results/step3/step3_pattern.csv) |
| Model figure | [step3_model.png](../../simulation/results/step3/step3_model.png), [csv](../../simulation/results/step3/step3_model.csv) |
| Echo figure | [step3_echo.png](../../simulation/results/step3/step3_echo.png), [csv](../../simulation/results/step3/step3_echo.csv) |
| Measure figure and grid table | [step3_line.png](../../simulation/results/step3/step3_line.png), [csv](../../simulation/results/step3/step3_line.csv); [step3_grid.csv](../../simulation/results/step3/step3_grid.csv) |
| Checker figure | [step3_checker.png](../../simulation/results/step3/step3_checker.png), [csv](../../simulation/results/step3/step3_checker.csv) |
| Search figure | [step3_search.png](../../simulation/results/step3/step3_search.png), [csv](../../simulation/results/step3/step3_search.csv), [mat](../../simulation/results/step3/step3_search.mat) |
| Check table | [step3_checks.csv](../../simulation/results/step3/step3_checks.csv) |
| Settings table | [step3_convergence.csv](../../simulation/results/step3/step3_convergence.csv) |
| Conventions table | [step3_conventions.csv](../../simulation/results/step3/step3_conventions.csv), [step3_positions.csv](../../simulation/results/step3/step3_positions.csv), [step3_view.png](../../simulation/results/step3/step3_view.png), [csv](../../simulation/results/step3/step3_view.csv) |

**Finish when:** every check passes. **Met:** all 249 checks pass ([step3_checks.csv](../../simulation/results/step3/step3_checks.csv)); the full run takes about 13 min, most of it the search check.
