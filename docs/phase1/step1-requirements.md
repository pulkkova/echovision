# Phase 1, Step 1 — Requirements

**Procedure:** [Phase 1 plan](plan.md), Step 1

**Question:** What must Echovision achieve, and within which limits?

**Inputs:** Intended use and the team's practical limits.

**Method:** Each value is a limit set by the team, not a property of a part. Part data and the rules they cause belong to Step 2; method settings such as scan grids and analysis windows belong to Steps 3–6. Where a value is chosen from physics, the reason is given below the tables.

Requirement values are recorded here and nowhere else.

## 1. System

- **Passive mode:** show a map of relative received sound power across the view, over live camera video. Simultaneous sounds are shown as they appear; no source counting, detection or distance estimate.
- **Active mode:** transmit a known chirp and show a map of echo strength across the view and distance, over live camera video. No reflector identification.
- **Build order:** design the shared hardware for both modes; complete passive mode with its camera overlay before active mode.

## 2. Requirements

Status: **Fixed** hard limit · **Essential** must be met by the selected design · **Adjustable** goal that may be traded, with the reason · **Open** not yet set, with the step that sets it · **Option** values compared until evidence decides (section 3).

"Ideal" means the Step 3 array model with ideal microphones and one distant source. "Every source in front" means every direction in front of the board, up to 90° off-axis.

### Passive sounds and distances

| ID | Requirement | Value | Test condition | Acceptance | Status |
|---|---|---|---|---|---|
| P1 | Passive band | 2 kHz to the upper frequency of option O1 | — | Map formed from this band | Option |
| P2 | Sounds | Speech, music, machinery; single and simultaneous | Received level stated in each test | — | Essential |
| P3 | Source distance | 0.5–5 m | — | P5–P10 met at 0.5 m and 5 m | Essential |

### Viewing area

| ID | Requirement | Value | Test condition | Acceptance | Status |
|---|---|---|---|---|---|
| V1 | Map area, both modes | The whole delivered camera image | 1280 × 720 image of the Pcam 5C with its original lens | Map covers every image point; angles derived from the lens data in Step 3 | Essential |
| V2 | Sounds outside the view | Considered, at the same level as sounds in the view | Every source in front | Their unwanted peaks inside the view meet P5 and A5 | Essential |

### Passive map quality

| ID | Requirement | Value | Test condition | Acceptance | Status |
|---|---|---|---|---|---|
| P4 | Main-response width | ≤ 30° | Ideal, 5 kHz, horizontal and vertical cut, every source in the view | Measured width ≤ value; widths below 5 kHz reported | Essential |
| P5 | Strongest unwanted peak | ≤ −6 dB; goal ≤ −10 dB | Ideal, every analysis frequency of the band, every source in front, peaks counted inside the view | Worst value ≤ limit | Essential; goal Adjustable |
| P6 | Direction error | ≤ 5° | Broadband source anywhere in the view, input SNR ≥ 0 dB, at 0.5 m and 5 m | Every case ≤ value | Essential |
| P7 | Two sources | Sources 30° apart, equal levels and one 6 dB lower | Independent broadband sources with content above 5 kHz, input SNR 20 dB | Two peaks, each within 10° of its source; minimum between them ≥ 0.5 dB below the lower peak | Essential |
| P8 | Relative power | ±1 dB | Two sources with the same spectrum, as P7: 30° apart, equal and one 6 dB lower | Map level difference within ±1 dB of the true difference | Essential |
| P9 | Contrast | ≥ 10 dB | Broadband source, input SNR 0 dB | Main peak ≥ value above the noise floor | Essential |
| P10 | Noise-only map | Variation ≤ 1 dB | Noise only, fixed power reference | Spread over the view ≤ value; no frame normalised to its own maximum | Essential |
| P11 | Noise conditions | Input SNR 0, 10, 20 dB and noise only | Noise at each microphone input, independent between microphones | All of P6–P10 tested at these conditions | Essential |

### Active mode

| ID | Requirement | Value | Test condition | Acceptance | Status |
|---|---|---|---|---|---|
| A1 | Active band | Band of option O1 | — | Chirp within this band | Option |
| A2 | Reflector distance | 0.8–3 m; 4 m extended | Reference reflector A3 | A4–A8 met over 0.8–3 m; 4 m reported | Essential; 4 m Adjustable |
| A3 | Reference reflector | 30 × 30 cm rigid flat panel | Facing the device; also tilted 20°, reported | — | Essential |
| A4 | Main-response width | ≤ 15° | Ideal, lower edge of the active band, horizontal and vertical cut, every source in the view | Measured width ≤ value | Essential |
| A5 | Strongest unwanted peak | ≤ −6 dB; goal ≤ −10 dB | As P5, over the active band | Worst value ≤ limit | Essential; goal Adjustable |
| A6 | Direction and distance error | ≤ 5° and ≤ 5 cm | Reference reflector anywhere in the view, 0.8–3 m | Every case ≤ value | Essential |
| A7 | Two echoes in distance | Equal echoes 10 cm apart | Two reflectors at the same direction | Two peaks, each within 5 cm of its distance; minimum between them ≥ 0.5 dB below the lower peak | Essential |
| A8 | Echo sensitivity | ≥ 10 dB | Reference reflector facing, at 3 m, noise of P11 at 20 dB SNR | Echo peak ≥ value above the map noise floor | Essential |
| A9 | Audibility | Audible allowed; ≤ 70 dB SPL | Chirp level 1 m in front of the device | Level ≤ value; compliance with public exposure limits checked in Step 2 (active link budget) | Essential |

### Camera, speed and physical limits

| ID | Requirement | Value | Test condition | Acceptance | Status |
|---|---|---|---|---|---|
| C1 | Video | 1280 × 720, 30 frames/s | Live output through the Zybo video path | — | Essential |
| C2 | Overlay error | ≤ 5% of image width | Calibrated at 2 m; reference points at 0.5–5 m | Every point ≤ value | Essential |
| S1 | Passive speed | ≥ 10 maps/s; delay ≤ 300 ms | Delay from the end of the sound window to display | — | Essential |
| S2 | Active speed | ≥ 5 maps/s; delay ≤ 600 ms | Delay from chirp emission to display | — | Essential |
| F1 | Microphones | 64 on one flat board | — | — | Fixed |
| F2 | Board size | ≤ 200 × 200 mm | — | — | Fixed |
| F3 | Camera | Pcam 5C with its original lens, looking through a hole at the board centre | — | No microphone outline covers the hole clearance (Step 2) | Fixed |
| F4 | Screw holes | At the board edge; the camera is mounted outside the microphone layout (Step 2) | — | — | Fixed |
| F5 | Pattern | Each layout visibly follows its pattern | Pattern measure Q (Step 3): share of microphones whose nearest microphones lie along their pattern | Q ≥ 0.75 | Essential; limit set in Step 3 from passing and failing examples |
| L1 | Platform | Zybo Z7-20 | — | — | Fixed |
| L2 | Power | External supply, no battery | — | — | Fixed |
| L3 | Environment | Indoors, 18–25 °C, 20–80 % relative humidity | Speed of sound from the actual temperature and humidity | Results hold over the range | Essential |
| L4 | Cost | No target | Reported in Step 7 | Judged in Step 7 | Adjustable |

## 3. Options

| ID | Option | Values | Evidence that decides | Decided |
|---|---|---|---|---|
| O1 | Upper frequency | **20 kHz:** passive 2–20 kHz, active 14–20 kHz · **15 kHz:** passive 2–15 kHz, active 10–15 kHz | Step 2 microphone and transmitter response; Step 4 worst margin and widths; Step 6 echo results and audibility | **20 kHz** (Step 7) |

## 4. Reasons for the chosen values

The values below follow from the physics of a 64-microphone array on a 200 mm board. They were checked on an even-density 64-microphone layout, 180 mm across with a 15 mm centre hole; this checks the requirement values only and is not a design result.

| Frequency | Ideal width, centre source | Ideal width, source 30° off-axis |
|---|---|---|
| 4 kHz | 28° | 33° |
| 5 kHz | 22° | 26° |
| 10 kHz | 11° | 13° |
| 14 kHz | 7.9° | 9.1° |

- **P4:** Width depends on board size and frequency, roughly \(\lambda/D\). 5 kHz is the lowest frequency at which the board keeps the width below 30° across the view; at 4 kHz the view edge exceeds it. The value uses the board fully without asking for more than it can give, and makes P7 meaningful from 5 kHz up. Below 5 kHz the response is broad by physics (about 57° at 2 kHz) and is reported, not required.
- **A4:** The same board gives about 15° at 10 kHz, the lower active edge of the 15 kHz option, and about 10° at 14 kHz. One value of 15° at the lower band edge holds for both options and matches P4.
- **P5, A5:** −6 dB is a quarter of the true power, clearly weaker than a real source. An unoptimised layout already reaches −8.7 dB at 20 kHz, so −6 dB is safe and −10 dB is a real goal for the search. The search minimises the worst unwanted peak, so this limit decides pass or fail but does not restrict the design.
- **V2:** Loud sounds outside the camera image are common. Every direction in front, up to 90°, is the natural boundary. Rear sound is excluded by the simulation assumptions of the plan.
- **P3:** At 20 kHz the 180 mm array behaves as distant only beyond \(2D^2/\lambda\approx 3.8\) m, so nearer sources need steering focused at their distance (checked in Step 5).
- **P8–P10:** 64 microphones give \(10\log_{10}64\approx 18\) dB array gain against independent noise, so a 10 dB contrast at 0 dB input SNR leaves margin. With a long enough window the noise-only map varies by much less than 1 dB. A typical sensitivity spread of about 1 dB per microphone averages down over 64 microphones, so ±1 dB relative power is reachable.
- **A7:** The ideal range resolution is \(c/2B\): 2.9 cm with 6 kHz bandwidth, 3.4 cm with 5 kHz. Two echoes 10 cm apart are therefore clearly separable in both options.
- **A8, A9:** With 70 dB SPL at 1 m, the echo of the facing reference reflector at 3 m arrives at about 50–54 dB SPL (a 6 m mirror path, less for a panel of this size), far above the self-noise of digital MEMS microphones (typically 20–30 dB(A)) and the noise of P11. 70 dB SPL is a moderate, conservative level; Step 2 checks it against public exposure limits for this band.
- **F5:** In the Step 3 pictures of designed, buildable layouts, every layout at Q ≥ 0.75 reads as its family. This includes grids of four straight rows at exactly 0.75. No layout at Q ≤ 0.62 does: multi-arm spirals and wide rings that read as spokes, and a spiral whose turns merge. 0.75 is the strictest limit that keeps every layout that reads. Q = 1 would reject grids with few rows that are plainly patterned.
- **C2:** The camera looks along the array axis through the centre hole, so the overlay hardly depends on source distance.

**Required results:** the requirements table (section 2) and the options table (section 3).

**Finish when:** every category of the plan has recorded values or an explicit open status assigned to a later step. **Met:** all values set (F5 set in Step 3); O1 is compared in Steps 4–6 and decided in Step 7.
