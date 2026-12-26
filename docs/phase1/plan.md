# Phase 1 — Design and simulation plan

**Status:** Done. Steps 1–7 are done; the chosen design, rings_o1 with the 20 kHz option, passes to Phase 2 ([Step 7](step7-selection.md)).

**Purpose:** Choose the parts, the microphone layout and the processing of Echovision from datasheets, calculations and MATLAB simulation. The result is one design, ready for the build phases. Phase 1 needs no hardware, experiments, schematic or PCB layout.

## System

- **Microphones:** 64 digital PDM microphones on one flat board. Their positions are the main design variable and are chosen in this phase.
- **Passive mode:** a map of relative received sound power over the camera view. No distance estimate and no source detection.
- **Active mode:** a chirp is sent, and its echoes give a map of relative echo strength over direction and distance. No reflector identification.
- **Camera:** looks through a hole at the board centre; both maps are shown over live video.
- **Processing:** the team's Zybo Z7-20. The FPGA captures all microphones on one clock. The maps are computed on the ARM processor, or partly in the FPGA if the ARM is too slow; Step 5 decides.

**Simulation assumptions:** the room of Step 1 L3, its temperature and humidity setting the speed of sound and the air absorption; only direct sound from in front of the array. Rear sound is taken as suppressed by passive isolation; room reflections are excluded; the rear absorber is not designed. Noise and component tolerances are included in verification. These assumptions limit what the simulations prove; the limits are recorded and measured on hardware.

## How we work

- **Simplest fundamental method.** Each question is answered by the simplest method that follows from the physics. No mechanism, loop or setting is added without a stated reason.
- **Each thing in one place.** Every quantity is defined once, in one MATLAB function. Every check sits in the first step that has everything it needs, and nowhere else.
- **One source per value.** Requirements live in Step 1, parts and their rules in Step 2, method settings in Step 3, settings of the device's own processing in Steps 5 and 6. `parameters.m` holds every value with its source.
- **Equal treatment.** Every layout family goes through the same functions, rules, score, search and test cases. No family is a reference for the others.
- **Checked once.** Step 3 compares each tool once with an answer known in advance. A check that cannot fail is not a check.
- **Fixed settings.** Each method setting is fixed once by one refinement check: grid steps in Step 3, the search sizes in Step 4. Later steps use them unchanged. The settings of the device's processing (window, map step, aiming distance, chirp taper) are each fixed once in Step 5 or 6, from the Step 1 limits. Step 3 runs in minutes and Step 4 in hours.
- **Everything saved.** Every figure has a table of its values. Every run saves its inputs, settings and results, and reports its run time. The search and every designed case use no random numbers. Noise and part spreads, random by nature, come from one fixed setting of MATLAB's random generator. Every run therefore gives the same result.

## Procedure

Each step answers one question and uses only results of the steps before it, with two stated exceptions: Step 2 uses the Step 3 lens fit, and Step 3 sets the Step 1 pattern limit F5.

| Step | Question |
|---|---|
| 1. Requirements | What must Echovision achieve, within which limits? |
| 2. Components and rules | Which parts are used, do they work together, and what limits do they place on the layout? |
| 3. Models and tests | Does every tool used in Steps 4–6 give the right answer? |
| 4. Array optimisation | Which layout of each family gives the best ideal response within all rules? |
| 5. Passive verification | With which processing do the shortlisted layouts meet the passive requirements, computed in time? |
| 6. Active verification | With which chirp and processing do they meet the active requirements, computed in time? |
| 7. Selection and handoff | Which single design is chosen, and what must the build check? |

Every step document follows the same order: question, inputs, method, results, finish condition.

**Iteration:** if a shortlisted design fails Step 5 or 6, record the cause. If the cause can be written as a layout rule, add it to Step 2 and repeat Step 4 and the steps after it. Otherwise revise the design or agree a requirement change. Test cases are never relaxed to let a design pass, and results of different designs are never combined.

## Results standard

1. **Three kinds of map, each on its own fixed scale, all set in Step 3.**
   - Ideal maps (Steps 3–4): −20 to 0 dB relative to the main peak.
   - Passive verification maps (Step 5): −40 to +5 dB relative to the fixed power reference. The noise-only maps are shown over the P10 band, ±1 dB around their floor.
   - Echo maps (Steps 3 and 6): −40 to 0 dB relative to their main peak.

   Colours and labels are the same for all, and no scale changes from step to step.
2. **Same axes.** Each map covers the whole view of its mode: horizontal angle across, vertical angle up, equal units. True source ×, map peak ○.
3. **Standard frequencies and positions.** Each band: its two edges and frequencies between at equal ratios, neighbours at most √2 apart. Positions: view centre, the four edge midpoints and the four corners. Both are fixed in Step 3.
4. **Comparable figures.** One figure per question; one row per design, the same columns for every design.
5. **Every number in a table.** Each figure is saved with a CSV of its values in `results/stepN/`. Every value quoted in a document is in a table.
6. **Design card.** For every shortlisted design: the board drawing (cells at their rotations, lens hole, keep-outs); the width against frequency (centre source and the widest standard position); the strongest unwanted peak against frequency (centre source and worst source direction); and, for each mode, the ideal maps of the centre source at the standard frequencies.

---

## Step 1 — Requirements

**Question:** What must Echovision achieve, within which limits?

**Inputs:** intended use and the team's practical limits.

**Method:** record every requirement with its value, unit, test condition, acceptance rule and status:
- **Fixed:** a hard limit.
- **Essential:** a target the selected design must meet.
- **Adjustable:** a goal that may be traded, with the reason.
- **Open:** not yet justified, assigned to the step that resolves it; never treated as passed.
- **Option:** values to compare, with the evidence that will decide them. Undecided options run through Steps 4–6 and are decided in Step 7.

Categories: passive sounds, distances and map quality; viewing area; active band, range, reflector and map quality; audibility; camera overlay; update rate and delay; physical limits (microphone count, board size, lens hole, screw holes, visible pattern with its limit); budget, power and environment. Noise is specified at the array. The test conditions are the test cases of Steps 5 and 6.

**Results:** requirements table; options table. No other document holds requirement values.

**Finish when:** every category has values or an open status assigned to a later step.

---

## Step 2 — Components and rules

**Question:** Which parts are used, do they work together, and what limits do they place on the layout?

**Inputs:** Step 1, datasheets, drawings, distributor data.

**Method:** every check that depends only on the parts is done here, once.
- **Components:** for the microphone, transmitter and driver, camera and lens, FPGA board and PCB process, compare plausible candidates and select one. Record each value from a named document with version and page, marked typical or guaranteed; state any assumption with its reason. The tolerances used in Step 5 come from here.
- **Signal chain:** PDM clock against the microphone clock and duty-cycle limits; left/right data timing at that clock; decimation ratio, PCM rate and PDM-to-PCM filters that preserve both bands; PCM throughput 64·f_s·b; FPGA pins and voltages together with the camera interface.
- **Active link budget:** transmitter and microphone response across the chirp band; chirp duration and repetition against the nearest range and the update rate; echo arrival windows over the range; far echo level above noise, with air absorption and reflector tilt; chirp level at listeners against Step 1 and exposure limits; ideal range resolution c/(2B) for chirp bandwidth B.
- **Camera:** lens coverage of each mode's view, distortion, calibration, and overlay parallax at the Step 1 source distance. These use the Step 3 lens fit, the one Step 3 tool used in Step 2: it needs only the Step 2 lens data.
- **Derived rules:** every limit a part places on the layout, as an exact rule with its source: microphone cell (outline, capacitors, margin) about the sound port and its allowed rotations; lens hole and clearance; board edge and screw holes; transmitter area; the longest data line between the two microphones of a pair.
- **Screen:** reject any choice that fails one of these checks, or has unacceptable cost or availability, or leaves no feasible layout.

**Results:** candidate comparison; part data table; response figure; signal-chain table; filter figure; connection table (every data pair, clock, trigger, power rail, voltage, pin and connector); active budget table and timing figure; camera figure and table; rule table; footprint drawing; board drawing; screen table.

**Finish when:** every part is selected or carried as a Step 1 option, every parts check passes, and every rule has a value and a source.

---

## Step 3 — Models and tests

**Question:** Does every tool used in Steps 4–6 give the right answer?

**Inputs:** Steps 1 and 2.

**Method:** every tool is written once and compared once with an answer known in advance. Each method setting is fixed once: the coarsest value whose halving changes its result by less than a stated amount.

### 3A. Coordinates

The array centre is the origin, and the board lies in the Y–Z plane: +X forward, +Y right (seen from behind, as in the camera image), +Z up. The horizontal angle a is positive toward +Y, the vertical angle e toward +Z, and a direction is the unit vector u = (cos e cos a, cos e sin a, sin e). Microphone m has its sound port at r_m = (0, y_m, z_m) and its rotation φ_m about +X, from +Y toward +Z.

### 3B. Layout families

Each family turns a few parameters into 64 positions. Microphones sit on a simple shape and are spaced along it by one law, the same in every family: even, or growing steadily from the inner to the outer end by a factor g. The families are the separable grid, the row-and-column grid, concentric rings, the single-arm spiral, the multi-arm spiral and the sunflower; each has an integer parameter where it applies (columns, rings, arms). The rotation of every microphone is one of the Step 2 options.

The **pattern measure** Q is the share of microphones whose nearest microphone outside their pattern neighbours is farther away than their second-nearest pattern neighbour. It is the same for every family, and its limit is the Step 1 requirement F5.

**Checks:** every parameter set gives 64 distinct positions with the declared symmetry; Q passes clear examples and fails disordered copies of them.

### 3C. Array model

64 ideal microphones that hear every direction equally, all with weight 1, summed and divided by 64. A distant source in direction u gives microphone m the delay τ_m = −r_m·u/c; a near source at point p gives the travel time ‖p − r_m‖/c. Delays are applied as phase shifts at each frequency. Steered to direction v, the ideal power response is

A(v) = |(1/64) Σ_m exp(j2π r_m·k)|²,  k = f(u − v)/c.

It depends on frequency, source and steering direction only through k, so it is written B(k). One map of B over k, computed once per design, gives all of them.

The simulated beamformer delays each microphone signal, sums, and takes the power over a chosen band; it makes the passive maps of Step 5. Two echo tools serve Step 6:
- **Chirp correlation:** each microphone signal multiplied by the sent chirp and summed, at every delay.
- **Angle–distance map:** the correlated signals delayed along the path from the transmitter to each map cell and back to each microphone, and summed.

**Checks:** a pair delay and a near-source delay equal the hand calculation; the simulated beamformer equals A(v), and its band leaves out a tone outside it; B(k) equals A(v); the correlation of a delayed chirp peaks at its delay; the angle–distance map of a point reflector peaks at its direction and distance.

### 3D. Measures

| Measure | Definition |
|---|---|
| Main response | The region around the main peak. Along every ray from the peak it ends at the first minimum after which the response rises again by more than a set share of the peak |
| Width | −3 dB width on the horizontal and on the vertical line through the main peak; *unresolved* if a −3 dB point does not exist |
| Strongest unwanted peak | Highest value in the view outside the main response, in dB relative to the main peak; *none* if the main response has no edge |
| Main peak | The highest point of a map nearest the true direction, refined by a parabola |
| Direction error | Angle between the main peak and the true direction |

**Ideal responses** have their main peak exactly at k = 0, so they need only the first three, all from B(k). The main response and its −3 dB outline are found once around k = 0; the width for any source and frequency is that outline turned into angles; the strongest unwanted peak is the highest value of B outside the main response. **Simulated maps** (Steps 5–6) are computed on the scan grid and use all five.

**Verification measures:** relative-power error, noise floor, map variation, contrast, two-source dip (*not separated* if there is no minimum between the peaks), range width, distance error, echo-pair dip.

**Checks:** a uniform line gives its exact width and unwanted peak; a line spaced over one wavelength gives a repeated peak at 0 dB; a map without a minimum reports none; a map read from the scan grid gives the main peak, width and unwanted peak of its exact response; each verification measure returns the exact value of a profile built for it.

### 3E. Score and rules

**Score:** every frequency of both bands, every source in front (Step 1) and every steering direction in the view together reach one region of k. In the Y–Z coordinates of a direction, it is the view turned through 180° and widened by 1 on every side, scaled by the top frequency over c. The score is the strongest unwanted peak of B in that region minus the Step 1 limit, in dB. A design meets the unwanted-peak requirement when its score is at most 0 dB.

**Rules:** one checker for every Step 1 physical limit and Step 2 rule: cells do not overlap, stay clear of the lens hole, the board edge and the screws, and Q meets F5. Each rule reports how far it is broken, and it passes at 0 or less.

**Limits on every design:** the Step 1 widths at their frequencies, every rule, and a main response that has an edge along every ray.

**Checks:** the score is never exceeded by a sampled condition and is reached by an actual one; hand-made layouts 1 µm clear of and 1 µm over each limit, at each rotation, are accepted and rejected.

### 3F. Search

The search finds the best design of a family. It ranks designs by score; a design that breaks a rule or limit ranks after every design that does not. It uses no random numbers, so the same inputs always give the same result.

1. **Sample:** for each family and integer value, N parameter sets spread evenly over the parameter ranges (the first N points of the Halton sequence, a fixed sequence that fills a range evenly). The response is computed once per set; the rules are checked for every rotation, since the rotation changes only the rules.
2. **Refine:** for each rotation, the best M sets are improved one parameter at a time: a step up or down along each parameter, a move only on a gain above a least amount, and the step halved when nothing gains, down to a smallest step.

**Check:** on the separable grid with only two parameters free, a full scan gives the true best; the search must reach it within 0.2 dB.

### 3G. Code values

Every value in the code is compared with the text of its document.

### 3H. Conventions

Fix the standard frequencies and positions, the scan and display grids, the map scales and the power reference.

**Results:** coordinate figure; family and pattern figures; model figure; echo figure; measure figure; checker figure; search figure; check table (every check with value, limit, pass); settings table (each method setting, its halved value and the change); conventions table.

**Finish when:** every check passes.

---

## Step 4 — Array optimisation

**Question:** Which layout of each family gives the best ideal response within all rules?

**Inputs:** Steps 1–3.

**Kept fixed:** ideal microphones, one distant source, no noise, no reflections.

**Physical basis:** the overall size of the layout sets the width: a larger layout gives a narrower main response. The spacing relative to the wavelength sets the unwanted peaks: wide spacing at high frequency repeats the main peak. 64 microphones cannot improve both at once, and both modes share one array, so the layout balances both bands together. The microphone cells set the smallest spacing.

**Method:** for every family, integer value and Step 1 option, run the Step 3 search for every rotation. N and M are fixed like every other setting: on the family with the most parameters, doubling both changes the best of every rotation by less than 0.2 dB.

**Results:**

| Result | Content |
|---|---|
| Sample table | Every sampled design: parameters, rule results, widths, score |
| Parameter figure | For each family, score and width against each parameter, and the share of designs meeting everything |
| Best-design table | For each family, integer, rotation and option: parameters and all measures in both modes |
| Trade-off figure | Score, widths of both modes and layout size of the best design of every family |
| Design cards | One per shortlisted design |
| Shortlist | The best design of every family for each option, as a complete configuration (both modes share one score, so no design is best for one mode only); every excluded design with its reason |

**Finish when:** every family has a best design and the shortlist is recorded.

---

## Step 5 — Passive verification

**Question:** With which processing do the shortlisted layouts meet the passive requirements, computed in time?

**Inputs:** shortlist, Step 1 passive test conditions, Step 2 microphone response, spreads and 48 kHz sample rate, Step 3 tools.

**Method:** each map is the power over the whole passive band (P1), from the Step 3 simulated beamformer, and is measured on the Step 3 scan grid. The same processing and the same fixed power reference are used for every design and case; a map is never rescaled to its own maximum.
- **Sounds:** designed sets of tones, one at every frequency the window holds exactly, across the band. Their phases do not matter: over a whole window the power of each tone adds on its own. Two spectra: flat, and falling by 3 dB per octave like speech and music. Two independent sources use alternate tones, so they share no frequency.
- **Microphones:** each sound is delayed to every microphone, from a point at 0.5 m or 5 m, weakened as 1/distance (its level is defined at the board centre), and weighted by the microphone's average response. Noise, flat over the band and independent between microphones, is added at each microphone input. The PDM filters are left out: they are the same for every microphone and flat within ±0.1 dB (Step 2).
- **Part spreads:** each microphone gets a gain, phase and position error, spread evenly within the Step 2 limits (the largest gain spread, at 20 kHz, used at every frequency). Microphone m has the same errors in every design; 10 such boards are tested.
- **Speed of sound:** one fixed value in the processing; the true value is the room's slowest and fastest speed of sound (L3), and the direction error this causes is checked against P6.

**Settings fixed here, once each:**
- **Window:** the shortest that meets P10 for every design and each of 10 fixed noise records, so the choice does not rest on one record. S1 counts the delay from the end of the window, so the window does not limit S1.
- **Map step of the device:** a quarter of the narrowest main response, so a peak between grid points loses at most about 0.4 dB. It sets the processing load; the measures use the scan grid.
- **Aiming distance:** passive mode does not know the source distance, so the maps are aimed at one fixed distance. Plane-wave steering (aimed at infinity) is tried first on the 0.5 m pairs. If any fails P7 or P8, the maps are aimed at the distance whose curvature 1/r is the mean of 1/0.5 m and 1/5 m, 0.91 m: the curvature error is then equal at both ends of the range and as small as one distance allows.

**Cases,** each with both spectra and at 0.5 m and 5 m (P3):
- **P5, P6:** one source at each standard position, input SNR 0, 10 and 20 dB; plus the worst source direction of each design card (V2). P5 itself (ideal, every frequency) is met in Step 4; here the unwanted peak is measured on the real full-band map, without noise.
- **P7, P8:** four designed pairs 30° apart (horizontal and vertical at the centre, from an edge midpoint and from a corner toward the centre), equal and 6 dB lower, input SNR 20 dB. P8 reads the known 6 dB difference.
- **P9:** the single sources at 0 dB against the noise-only map. **P10:** noise only.
- **Spreads:** a source at the centre and at a corner and the centre pair at −6 dB, at 5 m, on 10 boards; the spread starts at the Step 2 size and doubles until a Step 1 limit fails (up to 16 times). Calibration is studied only if the Step 2 size fails; Step 5 then states the remaining error the build must reach.

**Processing load:** operations per map of delay-and-sum at the device's map step; the ARM time per map against S1, with the ARM speed from a named document and the share of it real code reaches; if the ARM is too slow, the share done by the FPGA's free multiplier blocks (Step 2); the end-to-end delay.

**Results:** position and two-source maps of each design, noise maps; spread figure; results table (main peak and direction error, widths, unwanted peak, relative-power error, noise floor, variation, contrast, two-source dip, near against far); settings table; spread table with the largest spread that still meets Step 1; load table.

**Finish when:** at least one design meets the passive targets, or the failing requirements and their causes are identified.

---

## Step 6 — Active verification

**Question:** With which chirp and processing do the shortlisted layouts meet the active requirements, computed in time?

**Inputs:** shortlist, Step 1 active test conditions, Step 2 parts and active link budget, Step 3 tools.

**Method:**
- **Chirp:** the Step 2 chirp with cosine edges. The edge share is the least, in steps of 10 % of the chirp, that meets A6, A7 and the A5 goal (−10 dB) for the side peaks in distance, which would show as false reflectors in front of and behind a real one. It is fixed here, once.
- **Reflector:** a facing panel reflects like a mirror. Its echo comes from the mirror image t′ of the transmitter in the panel plane, t_m = ‖t′ − r_m‖/c, with the spectrum of the Step 2 echo at the array centre (transmitter response in its direction, panel, air absorption), frequency by frequency. The true position is the mirror point: where the path from the transmitter to the array centre meets the panel. The tilted panel sends no mirror echo to the array; it is a point at the panel centre with its Step 2 echo, and is reported.
- **Direct sound:** the sound from the transmitter straight to each microphone is simulated too. The processing uses only the samples after it has ended (3.70 ms, Step 2), so it cannot reach the echoes through the correlation.
- **Processing:** each microphone signal is correlated with the sent chirp, and the angle–distance map is formed as the device forms it (below), each cell at its own distance. Spreads and the speed of sound are treated as in Step 5.
- **Noise:** microphone self-noise (Step 2) for A6 and A7; for A8, noise 20 dB below the echo, as power over the 3 ms echo against noise power in the band.
- **Cases:** a facing panel at every standard position at 0.8 and 3 m, and 4 m reported; two facing panels 10 cm apart with equal echoes in every standard direction, at 0.8–0.9 m and 2.9–3.0 m (A7); the tilted panel at the view centre. All 12 designs, since both options are needed to decide O1.
- **Reading the maps:** the distance is the highest point of the range profile along the true direction (for an echo pair, the peak nearest each panel); the direction is the peak of the angle map at that distance; the noise floor is that of the noise-only map at 3 m.

**Processing load:** the exact echo map is too heavy for the device, so the device reads each correlation at the echo times instead. Each microphone's correlation is made by FFT, shifted down to the band centre, sampled at 4 × 48 kHz, read at each cell's echo time by linear interpolation and turned back by the band-centre phase. It is checked against the exact Step 3 echo map: within 0.1 dB of the peak. The grid follows the Step 5 rule: a quarter of the narrowest angle width and of the narrowest range width, over 0.8–4 m. Results: operations per map; the ARM time per map against S2, and the FPGA share if the ARM is too slow (as in Step 5); the delay from the chirp to the display.

**Results:** angle maps; range profiles including the close echo pairs; angle–distance maps; taper table; results table (widths, unwanted peak, side peaks in distance, direction error, range width, distance error, echo-pair dip, echo above the noise floor); load table; unknowns table (ringing, direct leakage, real reflector returns, the fixed delay of the amplifier and filters, the microphone's rise near 19 kHz, the transmitter's mounting position) with the build phase that measures each.

**Finish when:** the simulated chirp supports or rejects each design, and the assumptions for the build are recorded.

---

## Step 7 — Selection and handoff

**Question:** Which single design is chosen, and what must the build check?

**Inputs:** Steps 1–6.

**Method:**
- **Choice:** among the designs that passed Steps 5 and 6, every essential requirement must be met; the margin of each requirement is its distance to the limit as a share of the limit, and the design whose thinnest margin is the largest is chosen, with all evidence of Steps 4–6, not on width or score alone. Every open Step 1 option is decided; every other decision was made in Steps 2–6 and is listed with its step.
- **Microphone numbers:** for the chosen layout, the microphones are numbered as Step 2 hands over: the 32 data-line pairs are the pairing with the shortest total distance, and each of the 8 clock-buffer outputs feeds 4 neighbouring pairs. This is the channel map of the FPGA (Phase 3), not a PCB layout.
- **Cost:** every part Phase 1 selected, with its quantity and price, each with its source and date (L4).
- **Handoff:** connectors, mounts, rear isolation space and trace lengths are PCB layout and go to Phase 2, with every other check left for hardware.
- If no design meets every essential target, revise the design or agree a requirement change and repeat the affected steps.

**Results:** comparison table; requirement trace (each requirement with its result, pass or fail, and its evidence); decision table (value, evidence, assumptions, remaining risk); the Step 4 design card of the chosen design; board drawing (cells, sound holes, lens hole, screw holes, transmitter position, microphone numbers, data lines and clock groups); parts list with quantities and cost; build-check table (every check left for hardware, with its build phase).

**Finish when:** one consistent design is selected, its evidence is documented, and every physical check is assigned to a build phase.

---

## MATLAB organisation

All steps share one set of functions; the layout family is an input, never a separate code path. The functions are grouped by subject in MATLAB packages: folders whose name starts with `+`, which MATLAB requires. Each file holds one function, called by folder and file name: `measures.score` is `+measures/score.m`. A helper used by one function sits at the end of its file; a helper shared inside a folder is in its `private/` subfolder. Each folder lists its functions in `Contents.m` (`help measures`).

```text
simulation/
├── parameters.m        # every requirement, rule and method value, with its source
├── +geom/              # coordinates, directions, camera view (3A, 3H)
├── +layouts/           # layout families: parameters → 64 positions and rotations (3B)
├── +rules/             # cell footprint, keep-outs, pattern measure, rule checker (3B, 3E)
├── +acoustics/         # delays, ideal response B(k), signals, beamformer, chirp correlation, angle–distance map (3C);
│                       # noise, microphone errors, air absorption, panel echo (Steps 2, 5, 6)
├── +measures/          # measures of a map, score, verification measures (3D, 3E)
├── +search/            # scoring a design, and the search (3F)
├── +plots/             # shared drawing: figures, board, cells, maps
├── scripts/            # one script per step: stepN_<name>.m
└── results/stepN/      # figures and tables of step N
```

Each step has one document `docs/phase1/stepN-<name>.md`, one script `scripts/stepN_<name>.m` and one results folder `results/stepN/`:

| Step | Name |
|---|---|
| 1 | `requirements` |
| 2 | `components-and-rules` |
| 3 | `models-and-tests` |
| 4 | `array-optimisation` |
| 5 | `passive-verification` |
| 6 | `active-verification` |
| 7 | `selection` |

Scripts use underscores for hyphens and run from any folder. Setting the environment variable `ECHOVISION_NO_PLOTS=1` skips the figures and keeps the tables. Base MATLAB is used throughout; the Step 2 filter design and the Step 7 data-line pairing use linear programming (`linprog`, `intlinprog`, Optimization Toolbox).

## Excluded

Rear absorber design; rear sound and room reflections; raw PDM bit streams; detailed FPGA logic; a full echo-imaging simulator; advanced beamforming before a problem with delay-and-sum is shown; PCB layout: connectors, mounts, routing (Phase 2). Hardware performance is measured in the build phases.

## Guiding principle

**Requirement → part and rule → checked tool → designed layout → verification → decision**, each by the simplest method that is complete.
