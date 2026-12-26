# Phase 1, Step 6 — Active verification

**Procedure:** [Phase 1 plan](plan.md), Step 6 · **Requirements:** [Step 1](step1-requirements.md) · **Parts and rules:** [Step 2](step2-components-and-rules.md) · **Tools:** [Step 3](step3-models-and-tests.md) · **Designs:** [Step 4](step4-array-optimisation.md) · **Passive results:** [Step 5](step5-passive-verification.md)

**Question:** With which chirp and processing do the shortlisted layouts meet the active requirements, computed in time?

**Inputs:** the Step 4 shortlist (12 designs: 6 families, 2 upper-frequency options), the Step 1 active test conditions, the Step 2 transmitter, link budget, microphone noise and spreads, the Step 3 echo tools.

**Kept fixed:** echoes of the reference panels only; no room reflections or rear sound (plan, simulation assumptions).

**Physical basis:**
- The device sends a 3 ms chirp from the transmitter above the board and records the echoes. Correlating each microphone signal with the sent chirp turns each echo into a short pulse at its travel time; the travel time gives the distance, and the small differences between microphones give the direction.
- A flat panel facing the device reflects like a mirror: its echo seems to come from the transmitter's mirror image behind the panel. The point the map should show is the mirror point, where the path from the transmitter to the array centre meets the panel. The transmitter is 118 mm above the array centre, so this point lies about 59 mm above the panel centre, 4.0° higher at 0.8 m.
- The range width is set by the chirp's bandwidth B: about c/2B, 2.9 cm for 6 kHz and 3.4 cm for 5 kHz at 343 m/s (Step 2). A sweep with sharp ends gives side peaks in distance about 12 dB below the main one; cosine edges lower them but widen the pulse.

**Code and results:** [step6_active_verification.m](../../simulation/scripts/step6_active_verification.m) runs every design and writes its figures and tables to [results/step6](../../simulation/results/step6/).

## 6A. Signals

**Chirp.** A linear sweep over the active band (A1: 14–20 kHz, or 10–15 kHz for the 15 kHz option), 3 ms long (Step 2), with cosine edges over a share of its length fixed in 6B.

**Echoes.** For each panel, every microphone receives the chirp:
- delayed by the path from the transmitter's mirror image to that microphone, as a phase shift at each frequency;
- weakened as 1/distance, relative to the array centre;
- at the Step 2 echo level at each frequency: the transmitter response in the panel's direction, set to 70 dB SPL at 1 m at the band's strongest frequency (A9), the Kirchhoff echo of the 30 × 30 cm panel, and the worst air absorption (Step 2, 2F). The level follows the sweep, so a corner echo is weaker at the top of the band, as it really is ([step6_chirp.png](../../simulation/results/step6/step6_chirp.png), left). Each option is set at its own strongest frequency, so at 14–15 kHz the two options' levels differ.

The tilted panel (A3) sends no mirror echo to the array. It is a point at its centre with its Step 2 echo, and is reported only.

**Direct sound.** The chirp also travels straight from the transmitter to every microphone, at its on-axis level and 1/distance, as in Step 2 (104 dB SPL at the nearest microphone). It has ended by 3.70 ms at the farthest microphone (Step 2), so the samples before 3.70 ms are not used. The nearest echo, from 0.8 m, starts at 4.60 ms. These are the times of sound in the air; the device's own cut, after its filters, is set in Step 2 (2F).

**Noise.** Microphone self-noise in the band (Step 2: 17.8 dB SPL in 6 kHz, 17.0 dB SPL in 5 kHz), flat, independent between microphones; one fixed record per design (random generator setting 2). For A8 the same record is scaled so that the echo at 3 m has 20 dB more power over its 3 ms than the noise in the band.

**Record.** 30 ms from the chirp start at 48 kHz, longer than the latest echo of A2 (26.4 ms at 4 m).

## 6B. Processing and settings

**The device's method.** The exact echo map of Step 3 adds every frequency at every map cell: on the device grid (below) about 2.4 × 10¹¹ multiply-adds per second, 11 times the FPGA. The device instead:
1. correlates each microphone signal with the sent chirp by FFT, over the active band;
2. shifts the result down by the band centre and samples it at 4 × 48 kHz;
3. reads it at each cell's echo time by linear interpolation, and turns it back by the band-centre phase;
4. averages the 64 values and takes the power.

Every map of this step is made this way. Against the exact Step 3 echo map, on every single-panel profile and one angle map of every design, the largest difference is **0.00055 of the peak** (limit 0.023, which is 0.1 dB).

| Setting | Value | Rule |
|---|---|---|
| Chirp edges | **none** (0 %) | The least cosine-edge share, in steps of 10 %, that meets A6 (distance), A7 and −10 dB for the side peaks in distance (the A5 goal), with self-noise, for every design at 0.8 and 3 m ([step6_taper.csv](../../simulation/results/step6/step6_taper.csv)). The flat sweep already meets them. |
| Direct-sound cut | samples before 3.70 ms unused | The direct sound has ended at the farthest microphone at the slowest speed of sound (Step 2); the filters here are ideal |
| Device grid | 1.30° × 0.69 cm over 0.8–4 m | A quarter of the narrowest angle width and of the narrowest range width of any map, as in Step 5 |
| Speed of sound | 343 m/s in the processing | Fixed; the true speed follows the room (6C) |

## 6C. Cases

| Requirement | Case |
|---|---|
| A6, widths, unwanted peak, side peak | One facing panel at each of the 9 standard positions, at 0.8 and 3 m, and 4 m reported (A2); self-noise |
| A7 | Two facing panels 10 cm apart with equal echoes, in each standard direction, at 0.8–0.9 m and 2.9–3.0 m; self-noise |
| A8 | One facing panel at 3 m in the view centre; noise 20 dB below the echo |
| A3 tilted (reported) | The panel turned 20°, at the view centre, at 0.8, 3 and 4 m |
| Part spreads | The 10 boards of Step 5 (gain ±1.5 dB, phase ±5°, sound-hole position ±0.1 mm), panels at the view centre and the top-right corner at 3 m, no noise; the spread doubles from the Step 2 size until a limit fails (up to 16 times) |
| Speed of sound | The slowest and fastest speed in the room (L3: 18–25 °C, 20–80 % humidity), 342.3 and 347.5 m/s (Step 2); panels at the centre and the top-right corner at 0.8 and 3 m |

A4 and A5 at every frequency of the band are properties of the ideal response; Step 4 has met them for every design.

## 6D. Measures

On each case:
- **Distance and distance error:** the highest point of the range profile (1 mm step, 0.7–4.2 m) along the direction of the mirror point, minus the mirror point's distance. For an echo pair, the peak nearest each panel.
- **Range width and side peak in distance:** the −3 dB width of that profile, and its highest point outside the main response (Step 3, 3D), in dB below the main peak.
- **Direction error, widths, unwanted peak:** the Step 3 measures on the angle map at the distance found.
- **Echo-pair dip:** the weaker peak minus the lowest point of the profile between the two peaks ("not separated" if they are one peak).
- **Noise floor:** the mean of the noise-only angle map at 3 m over the view, in dB SPL. **Echo above the floor:** the main peak minus the floor.

## 6E. Processing load (S2)

multiply-adds per second = 5 × 64 × (FFTs + 8 × directions × distances),

8 multiply-adds per cell and microphone for the interpolation and the phase; the FFTs are one forward and one 4 times longer inverse per microphone. The processor speeds are those of Step 5 (5E). The delay is the last echo of 4 m (26.4 ms) plus the time per map plus one camera frame, against S2 (≤ 600 ms).

## Assumptions

- Echoes of facing panels as mirrors, at the Step 2 level; no room reflections (plan).
- Omnidirectional microphones; the PDM filters are ideal. The microphone's rise of up to 3.5 dB near 19 kHz is left out, as in Step 2.
- The direct sound at its on-axis level, before any off-axis loss: the safe side.
- The transmitter at its drawn centre; no fixed delay in the amplifier or filters.
- Processing speed: the ARM figures of Step 5 (not confirmed).

## Required results

| Result | Content | File |
|---|---|---|
| Taper table | Each edge share tried: worst distance error, range width, side peak, pair error and dip, meets | `step6_taper.csv` |
| Settings table | Chirp edges, direct-sound cut, device grid, device method check, speed of sound | `step6_settings.csv` |
| Single-panel table | Every design, panel and position: direction and distance error, widths, range width, unwanted peak, side peak, echo above the floor | `step6_single.csv` |
| Echo-pair table | Every design and direction: distance errors and dip | `step6_pairs.csv` |
| Noise table | Self-noise floor of the map at 3 m (dB SPL) and the A8 value of each design | `step6_noise.csv` |
| Spread table | Every design, spread size and board: direction and distance error, unwanted peak, side peak | `step6_spreads.csv` |
| Speed-of-sound table | Direction and distance error at each true speed | `step6_sound_speed.csv` |
| Load table | Grid, cells, load, processor speeds, verdict, time per map, delay, meets S2 | `step6_load.csv` |
| Summary | Every requirement of every design: worst value, pass | `step6_summary.csv` |
| Unknowns table | What the simulation cannot know, and the build phase that measures it | `step6_unknowns.csv` |
| Chirp figure | Echo level against frequency; the range profile at the view centre at 3 m | `step6_chirp.png` |
| Angle maps | Each design: one panel at each standard position, rows 0.8, 3 and 4 m | `step6_maps_<design>.png` |
| Range profiles | Each design: every single panel and echo pair | `step6_profiles_<design>.png` |
| Angle–distance figure | Every design: two panels 10 cm apart at the view centre | `step6_angle_distance.png` |
| Spread figure | Worst direction error, distance error, unwanted peak and side peak against spread size | `step6_spreads.png` |

## Results

Full run: 12 designs, 17 min.

**Chirp: no cosine edges.** The flat sweep meets every condition of the rule: distance error at most 0.12 cm, side peaks in distance at most −11.3 dB, echo pairs at most 0.26 cm off with dips of at least 13.1 dB. Edges would only widen the pulse.

**Requirements per design.** Each value is the worst over every case of that requirement. Every design meets every active requirement.

| Design | Direction error (°) | Distance error (cm) | Direction error, true speed of sound (°) | Distance error, true speed of sound (cm) | Pair distance error (cm) | Pair dip (dB) | Echo above the floor, A8 (dB) | Unwanted peak (dB) | Side peak in distance (dB) | Largest spread meeting every limit |
|---|---|---|---|---|---|---|---|---|---|---|
| *Requirement* | *A6: ≤ 5* | *A6: ≤ 5* | *A6: ≤ 5* | *A6: ≤ 5* | *A7: ≤ 5* | *A7: ≥ 0.5* | *A8: ≥ 10* | *A5: ≤ −6* | *A5: ≤ −6* | *at least 1×* |
| grid_sep_o1 | 0.22 | 0.12 | 0.73 | 3.96 | 0.19 | 13.2 | 50.1 | −8.7 | −11.9 | 8× |
| grid_rc_o1 | 0.22 | 0.12 | 0.72 | 3.96 | 0.26 | 13.1 | 50.4 | −10.9 | −12.0 | 8× |
| rings_o1 | 0.25 | 0.12 | 0.73 | 3.96 | 0.26 | 13.1 | 50.5 | −15.8 | −12.0 | 8× |
| spiral1_o1 | 0.42 | 0.12 | 0.78 | 3.96 | 0.19 | 13.2 | 49.9 | −11.8 | −12.0 | 8× |
| spiralN_o1 | 0.22 | 0.12 | 0.73 | 3.96 | 0.19 | 13.2 | 49.3 | −10.4 | −11.9 | 8× |
| sunflower_o1 | 0.20 | 0.12 | 0.73 | 3.96 | 0.19 | 13.2 | 49.9 | −13.2 | −11.9 | 8× |
| grid_sep_o2 | 0.21 | 0.10 | 0.73 | 3.96 | 0.12 | 13.2 | 49.4 | −7.1 | −11.3 | 4× |
| grid_rc_o2 | 0.22 | 0.10 | 0.72 | 3.96 | 0.12 | 13.2 | 49.2 | −11.8 | −11.3 | 8× |
| rings_o2 | 0.23 | 0.10 | 0.71 | 3.96 | 0.18 | 13.2 | 49.3 | −16.6 | −11.3 | 8× |
| spiral1_o2 | 0.44 | 0.10 | 0.84 | 3.96 | 0.18 | 13.1 | 49.7 | −15.5 | −11.3 | 8× |
| spiralN_o2 | 0.22 | 0.10 | 0.72 | 3.96 | 0.12 | 13.2 | 49.2 | −14.5 | −11.3 | 8× |
| sunflower_o2 | 0.21 | 0.10 | 0.73 | 3.96 | 0.18 | 13.2 | 50.7 | −14.5 | −11.3 | 8× |

**Spot and pulse size.** The angle width of a panel's spot, horizontal × vertical at the view centre at 3 m, and the range width over all positions:

| Option | Spot at the centre (°) | Spot, over all positions (°) | Range width (cm) |
|---|---|---|---|
| 20 kHz | 5.4–6.0 × 5.2–7.5 | up to 9.0 × 8.4 | 2.77–3.01 |
| 15 kHz | 7.7–8.3 × 8.1–10.0 | up to 12.0 × 10.9 | 3.31–3.42 |

At the view centre at 3 m the range width is 2.77 cm (20 kHz option) and 3.42 cm (15 kHz option), close to c/2B (2.9 and 3.4 cm at 343 m/s). In the 20 kHz option it grows to 3.01 cm at the corners of the view, where the transmitter is weaker at the top of the band; in the 15 kHz option it stays within 3.31–3.42 cm.

**What the values show.**
- **Distance.** A facing panel acts as a mirror. Its echo arrives with a flatter wavefront than the point the map is steered to, which pulls the peak 0.2–0.8 mm short; the 1 mm profile then rounds it, to at most 1.2 mm short. A tilted panel, which reflects like a point, reads no shortfall. Both are far below A6.
- **Speed of sound.** The distance scales with the true speed against the 343 m/s of the processing: at 25 °C and 80 % humidity a panel at 3 m reads 3.96 cm short. This is the largest distance error of the step, within the 5 cm of A6. Measuring the temperature and humidity (L3) would remove it. The wrong speed also moves the direction slightly: at most 0.84°, at the top-right corner.
- **Echo pairs.** Two panels 10 cm apart are three range widths apart, so they never merge: the dip is at least 13.1 dB in every design and direction ([step6_angle_distance.png](../../simulation/results/step6/step6_angle_distance.png)).
- **Side peaks in distance** are −11.3 to −12.0 dB, about 4.5 cm in front of and behind each panel. On the tilted panel at 4 m, whose echo is 25–30 dB weaker, noise lifts them to −9.5 dB; this case is reported only.
- **Unwanted peaks in angle.** grid_sep has the highest, −8.7 dB and −7.1 dB: the repeated peaks of its regular columns, beside every spot ([step6_maps_grid_sep_o2.png](../../simulation/results/step6/step6_maps_grid_sep_o2.png)). They meet the −6 dB limit but not the −10 dB goal. rings has the lowest, −15.8 and −16.6 dB.
- **Top of the view.** The top-row panels sit on the top edge of the camera image (21.1°); their mirror points are 4° higher, up to 25.2° at 0.8 m, above the image. The device shows these echoes cut at the image edge; the values here are read on the full map.
- **Direction.** spiral1 has the largest direction error, 0.42–0.44°, from its asymmetric layout, as in Step 5.
- **Noise.** A8 gives 49.2–50.7 dB above the floor, as Step 2 predicted (50.6 dB). With self-noise alone, every facing panel up to 3 m is at least 55.8 dB above the floor, and the tilted panel at 4 m at least 27.2 dB.
- **Part spreads.** At the Step 2 size the direction error is at most 0.21° and the distance error 0.06 cm. Every design meets every limit at 8 times that size except grid_sep_o2: at 8 times, its unwanted peak reaches −5.4 to −5.9 dB on 5 of the 10 boards. The spreads hardly move the distance, because the travel time is common to all microphones.

**Processing load (S2).**
- The device grid has 2275 directions × 463 distances = 1.05 million cells.
- That needs 2.77 × 10⁹ multiply-adds per second, 3.1 times the usable ARM speed, so **the FPGA must help**. It needs 13 % of the FPGA's speed.
- With all free multiplier blocks, a map takes 26 ms and the delay from the chirp to the display is 86 ms (S2: one map per 200 ms, delay ≤ 600 ms). With exactly the 13 % share, a map would take the full 200 ms, so active mode should use more of the blocks; the device runs one mode at a time (Step 1: two separate modes).
- The echo times need 64 + 1 square roots per cell (one per microphone, one shared from the transmitter); they are stored in tables or computed in the FPGA, decided in the build.

**Unknowns for the build** ([step6_unknowns.csv](../../simulation/results/step6/step6_unknowns.csv)):

| Unknown | Measured in |
|---|---|
| Ringing of the transmitter after the chirp, within the 0.5 ms between the device's cut and the nearest echo (Step 2, 2F) | Phase 5: direct sound recorded with the transmitter mounted |
| Direct sound after the device's cut, including the PDM filters (0.2 ms delay, 0.4 ms long) | Phase 5: direct sound recorded |
| Echoes of real reflectors: shape, edges, surface | Phase 5: known reflectors |
| Fixed delay of the amplifier and the PDM filters | Phase 3 (filters) and Phase 5 (amplifier): measured once and subtracted |
| Microphone rise of up to 3.5 dB near 19 kHz (left out, as in Step 2) | Phase 5: range width and side peaks measured |
| Transmitter mounting position (simulated at its drawn centre) | Phase 5: position measured |

**Conclusion.**
- The flat 3 ms chirp, without cosine edges, supports every design: all 12 meet every active requirement with wide margins.
- The active mode therefore removes no design. The passive results (Step 5) decide: rings_o1, sunflower_o1 and grid_rc_o1 meet both modes.
- The 20 kHz option gives the narrower spots (5–9° against 8–12°) and the narrower pulse (2.77 cm against 3.42 cm). With the passive result, both modes favour it; O1 is decided in Step 7.
- The thinnest active margins are grid_sep's unwanted peaks in angle (−7.1 and −8.7 dB against −6 dB) and the speed of sound at 3 m (3.96 cm against 5 cm).
- The FPGA must help with the sums: 13 % of its speed, 26 ms per map with all free blocks.

**Finish when:** the simulated chirp supports or rejects each design, and the assumptions for the build are recorded. **Met.**
