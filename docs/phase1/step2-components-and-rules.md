# Phase 1, Step 2 — Components and rules

**Procedure:** [Phase 1 plan](plan.md), Step 2 · **Requirements:** [Step 1](step1-requirements.md)

**Question:** Which parts are used, do they work together, and what limits do they place on the layout?

**Inputs:** Step 1 requirements; the documents listed in section 1.

**Method:** Every value is read from a named document with its page. Typical values are marked *typ*; values from production test are marked *guaranteed*. Where a document gives no value, a stated assumption with its reason is used. Values read from graphs carry a reading uncertainty of about ±1 dB.

**Code and results:** [parameters.m](../../simulation/parameters.m) holds every value used in code. [step2_components_and_rules.m](../../simulation/scripts/step2_components_and_rules.m) produces the figures in [results/step2](../../simulation/results/step2/).

## 1. Source documents

| Ref | Document |
|---|---|
| D1 | Infineon, IM72D128V01 datasheet, v1.01, 2022-05-05 |
| D2 | Dayton Audio, ND16FA-6 specification sheet (Parts Express document 275-025) |
| D3 | OmniVision, OV5640 product brief, v1.2, February 2011 |
| D4 | Solidtek, SJ2718-650 (OV5640) lens drawing and specification, v9 |
| D5 | Lens mount drawing KJM12P05-5018A V0 |
| D6 | Digilent, Zybo-Z7-Master.xdc, Rev. B (GitHub digilent-xdc) |
| D7 | Digilent, Zybo Z7 Board Reference Manual, Rev. B, 21 February 2018 |
| D8 | Diodes Inc., PAM8302A datasheet, DS41333 Rev. 6-2, May 2021 |
| D9 | Texas Instruments, CDCLVC11xx clock buffer datasheet, SCAS895B, February 2017 |
| D10 | Digilent, Zybo-Z7-20-pcam-5c demo, `sdk/appsrc/pcam_vdma_hdmi/ov5640/OV5640.h`, table `cfg_720p_60fps_` (GitHub) |
| D11 | INIRC-IRPA (1984), interim guidelines on airborne ultrasound, as tabulated in T. G. Leighton, *Acoustics Today* 16(3), 2020, pp. 17–21 |
| D12 | Health Canada, Safety Code 24, *Guidelines for the safe use of ultrasound, Part II*, 1991, Table 5 |
| D13 | ISO 9613-1:1993, attenuation of sound by the air |
| D14 | AMD/Xilinx DS187 v1.21, Zynq-7000 DC and AC switching characteristics, Table 72 (MMCM, speed grade −1); UG472, 7 Series clocking resources |

## 2A. Components

### Microphone

| Candidate | SNR | AOP (acoustic overload point) | Package | Lifecycle | Result |
|---|---|---|---|---|---|
| **Infineon IM72D128V01** | 72 dB(A) typ | 128 dB SPL typ | 4 × 3 × 1.2 mm, bottom port | Active and preferred | **Selected** |
| Infineon IM69D130 | 69 dB(A) typ | 130 dB SPL | 4 × 3 × 1.2 mm, bottom port | Not for new design | Rejected: lifecycle |
| Knowles SPH0641LU4H-1 | 64.3 dB(A) typ | 120 dB SPL | 3.5 × 2.65 mm | Active | Rejected: 7.7 dB more self-noise, 8 dB lower AOP |

The IM72D128V01 has the lowest self-noise, an overload point well above the direct transmitter sound (section 2D), and the same package as the IM69D130. DigiKey part 448-IM72D128V01XTMA1CT-ND.

| Value | Data | Source |
|---|---|---|
| Sensitivity | −36 dBFS (dB relative to the largest digital value; −37 to −35), 1 kHz, 94 dB SPL, all modes | D1 p6, guaranteed |
| High-frequency response | +3 dB relative to 1 kHz at 19 kHz | D1 p6, typ, lab only |
| Resonance | 37 kHz, about +25 dB | D1 p6 typ; Figure 3 p4 |
| Self-noise | SNR 72 dB(A) at 3.072 MHz; noise floor about −150 dBFS/√Hz above 3 kHz | D1 p6 typ; Figure 9 p5 |
| Maximum level | AOP 128 dB SPL (10% THD, total harmonic distortion); THD 1% at 126 dB SPL | D1 p6 typ |
| Phase and delay | Phase 0.5° at 1 kHz, −2° at 4 kHz; group delay 3.5 µs at 4 kHz | D1 p6 typ |
| Phase matching | **Not specified** | — |
| Supply | 1.62–3.6 V; 1 µF and 100 nF close to VDD | D1 p7, p10 |
| Clock | High-performance mode 2.9–3.3 MHz; duty 48–52 % above 3 MHz; rise and fall ≤ 13 ns | D1 p7 |
| Logic levels | VIL ≤ 0.35·VDD, VIH ≥ 0.65·VDD (input low and high levels); VOH ≥ 0.7·VDD (output high level); load ≤ 200 pF | D1 p7, p8 |
| Data timing | t_DD 40–80 ns, t_HZ 5–30 ns, t_DV ≤ 100 ns | D1 p8, p9 |
| Two per data line | SELECT = GND: driven after the falling edge; SELECT = VDD: after the rising edge | D1 p10 |
| Current | 980 µA typ, 1120 µA max at 3.072 MHz | D1 p8 |
| Start-up | 20 ms (±0.5 dB), 50 ms (±0.2 dB) | D1 p8 |
| Package | 4.0 × 3.0 × 1.2 mm, ±0.1; sound port centred across the width, 1.32 mm from one short edge | D1 p11 |
| Footprint | Four pads 0.75 × 0.45 mm at 1.48 and 2.18 mm from the port, ±0.85 mm across; PCB sound hole Ø0.8 mm | D1 p12 |

**Assumptions for Step 5:**
- Gain spread ±1 dB at 1 kHz, from the guaranteed sensitivity limit. Above 10 kHz the spread is not specified; ±1.5 dB is assumed at 20 kHz, because the response rises by about 3.5 dB there.
- Phase spread ±5° up to 20 kHz. This corresponds to a ±0.7 µs group-delay spread, 20 % of the 3.5 µs typical delay.
- Step 5 reports the largest spread that still meets Step 1, so these values are starting points, not limits.

### Transmitter and driver

| Candidate | Result |
|---|---|
| **Dayton Audio ND16FA-6 dome tweeter** | **Selected:** flat to 20 kHz on axis, wide dispersion, small |
| 40 kHz ultrasonic transducer | Rejected: narrow band outside the microphone's flat range |
| Piezo buzzer | Rejected: narrow, uncontrolled band |

| Value | Data | Source |
|---|---|---|
| Usable range | 3.5–27 kHz | D2 |
| Sensitivity | 88 dB SPL at 2.83 V, 1 m | D2 |
| Impedance | 6 Ω nominal, Re 5.8 Ω; Fs 2125 Hz; 10 W RMS | D2 |
| Size | Flange Ø32.5 mm, body Ø25 mm, depth 14.5 mm; front press-fit, flush mount | D2 |
| On-axis response | About 85–90 dB SPL from 3 to 20 kHz | D2 graph |
| Off-axis at 20 kHz | 15°: −2 dB, 30°: −7 dB, 45°: −14 dB relative to on-axis | D2 graph |

**Driver:** Step 1 A9 limits the chirp to 70 dB SPL at 1 m. In the 14–20 kHz band the transmitter gives at most 86.0 dB SPL at 2.83 V, so 70 dB needs **0.45 V rms**, about 34 mW into 6 Ω (section 2F). Any small audio amplifier is sufficient; the PAM8302A is selected. On the 3.3 V supply its 0.6 W at 3.6 V scales, with the square of the supply and to the 6 Ω transmitter, to about 0.67 W: about 20 times what is needed. The drive circuit is drawn in Phase 2.

| Value | Data | Source |
|---|---|---|
| Type | Class-D mono amplifier, no output filter needed | D8 p1 |
| Supply | 2.0–5.5 V; quiescent current 4 mA typ, 8 mA max; shutdown current 1 µA | D8 p3 |
| Gain | 23.5 dB fixed (150 kΩ / 10 kΩ); input resistance 10 kΩ | D8 p3, p7 |
| Output | Into 8 Ω at 1 % THD: 1.15 W min at 5 V, 0.6 W min at 3.6 V; peak efficiency 85–88 % | D8 p3 |
| Noise | 180 µV rms typ, 300 µV max (20 Hz–20 kHz) | D8 p3 |
| Shutdown pin | On ≥ 1.2 V, off ≤ 0.4 V; switch on 1–100 ms after the supply rises | D8 p3, p8 |

### Camera and lens

| Value | Data | Source |
|---|---|---|
| Sensor | OV5640, 2592 × 1944, 1.4 µm pixels, image area 3.674 × 2.738 mm | D3 p2 |
| 720p mode | 1280 × 720 at up to 60 frames/s, full view with 2 × 2 binning: uses 3.584 × 2.016 mm | D3 p1, p2 |
| Lens | Solidtek SJ2718-650: f = 2.78 mm ± 5 %, F/2.0 | D4 |
| Lens view, full sensor | 102.6° diagonal, 78.4° horizontal, 57.4° vertical; TV distortion < −17 % | D4 |
| Closest focus | 50 cm | D4 |
| Lens size | Barrel Ø14.0 × 12.07 mm, M12 × 0.5 thread; front aperture radius 2.4 mm, 52° half-angle | D4 |
| Lens mount | 18.00 × 13.17 mm body, 9.50 mm high, on the Pcam 5C board | D5 |

**Viewing area for Step 1 V1:**
- The lens maps the angle nearly in proportion to the image radius: about 2.65–2.72 mm per radian, from the horizontal and vertical full-sensor values in D4.
- With this mapping, the 720p area gives about **±39° horizontal and ±21° vertical**. Step 3 computes the exact values from the lens data.
- Digilent's camera driver confirms this mode (D10). Its 720p setting reads the sensor window 0–2619 × 8–1947, halves it in both directions (registers 0x3814 = 0x3815 = 0x31, horizontal binning 0x3821 = 0x01), and outputs the centre 1280 × 720 without scaling. That is 2560 × 1440 sensor pixels = 3.584 × 2.016 mm, the area Step 3 uses.
- The closest focus of 50 cm matches the nearest passive distance (Step 1 P3).

### FPGA board

| Value | Data | Source |
|---|---|---|
| Pmod ports for the logic | JA, JB, JC, JD, JE: 8 signals each, 40 in total, 3.3 V logic levels (LVCMOS33). JF connects only to the processor and is not used | D7 p3, p29–30; D6 |
| JB, JC, JD | High-speed: 0 Ω, routed as 80 Ω differential pairs (pins 1–2, 3–4, 7–8, 9–10). Used single-ended, paired signals may couple | D7 p31 |
| JE | Standard: 200 Ω series resistors, which limit switching speed | D7 p30 |
| JA | Analogue or digital: pairs closely coupled, with a partly loaded anti-alias filter (C101–C104 not fitted) that "might limit the data speeds" | D7 p30 |
| Pmod power | Two 3.3 V and two ground pins per port, up to 1 A, within the 3.3 V rail limit of 1.5 A shared with the FPGA banks | D7 p11, p29 |
| Camera | Pcam port: 15-pin, 1 mm FFC, two-lane MIPI CSI-2, tested to 672 Mb/s per lane; 3.3 V supply | D7 p26–29 |
| Processor | XC7Z020-1CLG400C: two Cortex-A9 cores at 667 MHz | D7 p3, p5 |
| Logic | 53,200 LUTs, 106,400 flip-flops, 630 KB block RAM, 4 clock management tiles; 220 DSP slices | D7 p5; Xilinx DS190 |
| Memory | 1 GiB DDR3L, 32-bit, 1066 MT/s | D7 p3, p14 |
| Clocks | 33.333 MHz to the processor; 125 MHz reference to the logic (pin K17), from the Ethernet PHY | D7 p15–16 |
| Board power | 4.5–5.5 V input, 4 A limit; at least 2.5 A recommended | D7 p10 |

### PCB and assembly

These values are assumptions until Phase 2 selects the manufacturer:
- 4-layer FR-4, 1.6 mm thick.
- Smallest drilled hole 0.3 mm.
- Sound-hole position tolerance ±0.1 mm.
- Part placement tolerance ±0.1 mm.

They are common capabilities of standard PCB manufacturers. The acoustic position of each microphone is its drilled sound hole, so the position error in Step 5 is ±0.1 mm.

## 2B. Signal chain

| Item | Value | Check |
|---|---|---|
| PDM clock | **3.072 MHz** | Inside 2.9–3.3 MHz (D1 p7). All D1 acoustic values are specified at this clock, so every recorded value is valid without assumption. |
| Duty cycle | 48–52 % required | An even clock divider in the FPGA gives 50 %. 48–52 % lets the high and low times differ by up to 13 ns (4 % of the 325.5 ns period); the FPGA pin, the clock buffer and the microphone's switching level together give 8.7 ns at the largest allowed clock trace (section 2H). |
| Supply | **3.3 V** | Microphone VOH ≥ 0.7 × 3.3 = 2.31 V, which meets the FPGA's 3.3 V input level (≥ 2.0 V). At 1.8 V it would not, so 3.3 V avoids level shifters. D1 specifies its acoustic data at 1.8 V; current is nearly flat with supply (Figure 8 p5), and performance at 3.3 V is assumed equal. |
| Decimation and PCM rate | **÷64 → 48 kHz**, 16 bits stored | Nyquist frequency 24 kHz. Content above 28 kHz folds below 20 kHz, so the filter's stop band starts at 28 kHz. The 37 kHz resonance folds to 11 kHz; the filters reject it by 95.6 dB (section 2E). |
| Usable band | 2–20 kHz passive, active band inside it | Covers both O1 options. |
| Data line timing | Shortest half-cycle 156.25 ns (48 % duty) | t_HZ max 30 ns < t_DD min 40 ns: 10 ns without overlap. Data valid from 100 ns after its edge until 5 ns after the next edge: a **61 ns** sampling window at the microphone. After every delay on the way, board traces included, 33.6 ns remain (section 2H). |
| Data lines | 32, two microphones each | D1 p10 |
| FPGA signals | 32 data + 1 clock + 1 pin held low beside the clock + 2 transmitter (signal, enable) = **36 of 40** | D7 p29–30. Section 2H assigns every signal and checks the paired ports, the 200 Ω resistors on JE and the series parts on JA. |
| Data rate | 64 × 48,000 × 2 bytes = **6.144 MB/s** | Under 0.2 % of the memory's 1066 MT/s × 4 bytes = 4.26 GB/s. |
| Microphone current | 64 × 1.12 mA = 71.7 mA max | Well inside the 1 A of one Pmod port's 3.3 V pins; the supply circuit is drawn in Phase 2. |

## 2C. Derived rules

| Source | Rule | Value |
|---|---|---|
| Microphone | Package outline about the sound port, with tolerance | −1.42 to +2.78 mm along, ±1.60 mm across |
| Microphone | Capacitors (1 µF, 100 nF, two 0402) in a strip beyond the VDD end, 0.3 mm gap | Strip 1.0 × 3.0 mm, +3.08 to +4.08 mm along |
| Microphone | Placement margin around the whole cell | 0.25 mm |
| Microphone | **Cell** = package, capacitors and margin; cells must not overlap | −1.67 to +4.33 mm along, ±1.85 mm across (6.00 × 3.70 mm) |
| Microphone | Sound hole drilled through the board, not covered by any part | Ø0.8 mm |
| Rotation | Allowed rotations: all equal; long end pointing away from the board centre; long end along the pattern | The port sits 1.67 mm from one end of the cell and 4.33 mm from the other, so rotation changes which layouts fit |
| Camera | Lens passes through the hole, front glass at or behind the board's front face, so the board never cuts the light cone | Hole Ø15.0 mm = barrel Ø14.0 + 0.5 mm radial clearance |
| Camera | Cells keep clear of the hole edge | 0.5 mm, so no cell within 8.0 mm of the centre |
| Camera | The Pcam 5C board sits behind the lens mount, about 9.5 mm behind our board; the 1.2 mm microphones fit underneath it | No camera keep-out other than the lens hole; camera mounting is outside the layout |
| Board | Usable outline | 200 × 200 mm, 1.0 mm edge margin |
| Board | Edge screw holes: M3 at the four corners | Hole Ø3.2 mm (M3 clearance, ISO 273 fine). Centres 5 mm from both edges; keep-out radius 4 mm |
| Transmitter | Outside the board, on the vertical centre line above the top edge, flange 2 mm from the edge | Centre at Y = 0, Z = 118.25 mm; no microphone area lost |
| Wiring | Data lines: no geometric limit | A data line may carry 200 pF (D1 p8). After the cable (15 pF) and the FPGA pin (10 pF), that leaves 1.3 m of board trace. A 200 mm board needs at most about 0.3 m; its delay is part of the data timing (section 2H). Check: [step2_connections_checks.csv](../../simulation/results/step2/step2_connections_checks.csv) |
| Wiring | Clock trace of one buffer output at most 51 pF, about 395 mm at 130 pF/m | 8 microphone inputs of 10 pF and this trace give a 13 ns edge, the microphone's limit (D1 p7, section 2H) |

**Why the transmitter sits outside the board:** inside the board it would remove a different share of the usable area from each layout family, which would break equal treatment. Above the centre it keeps the active geometry symmetric left to right. It is the same for every design.

**Which side the parts are on:** the microphones, which have bottom ports, and their capacitors are on the rear face, and sound reaches them through the drilled holes. The front face stays flat.

## 2D. Screen

This screen summarises every check of Step 2, including those of 2E–2H.

| Choice | Result | Reason |
|---|---|---|
| Microphone band | Pass | Response within +3.5 dB up to 20 kHz (D1 Figure 3) |
| Transmitter band | Pass | 85–90 dB SPL on axis in both active bands; at 30° about −7 dB at 20 kHz |
| Direct sound at the microphones | Pass | The nearest cell can be 19 mm from the transmitter centre. At the A9 level that gives about 104 dB SPL; at full 2.83 V drive about 122 dB SPL. Both are below the 128 dB SPL AOP, before any off-axis loss. |
| Clock, supply, logic levels, PCM rate | Pass | Section 2B |
| FPGA signals | Pass | 36 of 40 Pmod signals; camera on its own connector. The 200 Ω resistors on JE add 1.4 ns to the data path (section 2H). |
| Processing (rough) | Pass with a fallback | Frequency-domain beamforming on a 1° grid over ±39° × ±21° (about 3,200 directions) with 180 bins per map needs about 1.5 × 10⁹ multiply-adds per second at 10 maps/s. That is near the limit of the two ARM cores; the FPGA's 220 multiplier blocks (DSP slices) give about 21 × 10⁹ (217 free blocks × 98.304 MHz). Steps 5 and 6 compute the actual load. |
| PDM-to-PCM filters | Pass | Within ±0.091 dB over 0–20 kHz; sound that folds into the band is rejected by at least 70.7 dB, and by 88.7 dB above 96 kHz; 3 of 220 multiplier blocks (section 2E) |
| Active link | Pass | 3 ms chirp ends 0.90 ms before the nearest echo; map SNR 65 dB at 3 m and at least 30 dB in every case up to 4 m (A8: 10 dB); exposure limits met (section 2F) |
| Camera overlay | Pass | 0.8 % of the image width after calibration at 2 m (C2: 5 %); without calibration up to 5.3 %, so the calibration is needed (section 2G) |
| Connections | Pass | 33.6 ns timing margin; clock edges within 13 ns up to 51 pF of trace per buffer output; 8.7 ns duty difference (limit 13 ns); terminated clock cable; 36 of 40 pins (section 2H) |
| Cost and availability | Pass | All parts stocked; cost reported in Step 7 |
| Physical size | Pass | 64 cells of 6.0 × 3.7 mm occupy 1,421 mm², 3.6 % of the usable board |

## 2E. PDM-to-PCM filters

Each microphone sends one bit per clock at 3.072 MHz. The FPGA turns this into 16-bit samples at 48 kHz in two stages, the same for all 64 microphones:
1. **Running sums (CIC filter)**, order 5: five running sums of 16 samples, then every 16th value kept (3.072 MHz → 192 kHz). It needs only additions.
2. **Weighted sum (FIR filter)** of the last 73 values (73 taps), then every 4th output kept (192 → 48 kHz). It also lifts the small loss of the first stage near 20 kHz.

**Limits:**
- **Gain within ±0.1 dB from 0 to 20 kHz.** The filter is identical for every microphone, so this error never changes a map. It only has to stay small against the microphone's own ±1 dB sensitivity spread.
- **At least 70 dB rejection of every input frequency that folds into 0–20 kHz at 48 kHz.** Sound above the band would otherwise appear in the map at a wrong frequency. The microphone resonance raises sound near 37 kHz by 25 dB. At 70 dB rejection, an ultrasonic sound as loud as an audible one therefore still appears at least 45 dB below it. Verification maps show 45 dB of range (−40 to +5 dB), so it stays under the lowest level shown even when the audible sound is at the top of the scale.
- **Order 5 for the first stage.** Its bands (above 96 kHz) are where the microphone's own noise is highest, because that noise rises with frequency; D1 does not give it. Order 5 instead of 4 costs only 4 more bits of additions and raises the rejection there from 75 dB to 88.7 dB.

**Design:** the coefficients are found by linear programming. It gives the smallest stop-band gain that keeps both stages together within 90 % of the ripple limit, with the stop band exactly the frequencies that fold into 0–20 kHz. The coefficients are then rounded to 18 bits, the input width of the FPGA's multiplier blocks (DSP slices). The length is the shortest that meets both limits after rounding, checked at every input frequency from 0 to 1.536 MHz in 10 Hz steps.

| Result | Value |
|---|---|
| Gain error, 0–20 kHz | **±0.091 dB** (limit ±0.1 dB) |
| Worst rejection of folding sound | **70.7 dB** (limit 70 dB), set by the second stage near 28 kHz |
| Rejection above 96 kHz | 88.7 dB |
| Rejection at 37 kHz | 95.6 dB |
| Phase | Linear: every frequency is delayed equally, so the chirp and the beamforming are not distorted |
| Delay | 0.200 ms, the same for all microphones |
| Number widths | First stage 22 bits: its gain is 16⁵ = 2²⁰, so a full-scale input needs 21 bits plus the sign. Its sums may overflow and wrap around, and the result is still exact. Coefficients 18 bits; running sum of the second stage 47 bits (the multiplier block holds 48) |
| Integer check | The integer chain differs from exact arithmetic by at most 0.5 output step (rounding only) on 0.1 s of a two-tone test stream. On full-scale input (all +1, then all −1) the first stage is exact, and the output equals the exact result limited to −32768 to +32767: a full-scale step rings 8 % past that range, and the limit keeps it from wrapping |
| FPGA cost | 224 million multiplications per second: **3 of 220 multiplier blocks** at 98.3 MHz; 103 kbit of the 5040 kbit memory |

The two-tone test stream comes from a second-order modulator with tones at 1 kHz and 19 kHz; the full-scale stream is the largest input the first stage can receive. Both check the arithmetic, not the microphone. The microphone's own noise above 20 kHz is not given in D1; the build checks that its noise floor after these filters matches the datasheet SNR.

## 2F. Active link budget

**Chirp:** a 3 ms sweep over the active band, one per map, every 200 ms (Step 1 S2: 5 maps/s). It is a 1-bit signal from the FPGA at 3.072 MHz, smoothed by an RC low-pass, divided down to the amplifier input and amplified by 23.5 dB. Step 6 sets its taper. The echo budget leaves out the microphone's rise of up to 3.5 dB near 19 kHz (section 2A), which only helps.

**Timing** (speed of sound 342.3–347.5 m/s at 18–25 °C and 20–80 % humidity (L3), the slowest or fastest for each limit):

| Event | Time from the chirp start |
|---|---|
| Amplifier on | 100 ms before the chirp until its end. It is off while echoes arrive, so its 180 µV noise never reaches the microphones. D8 gives no wake-up time from shutdown; 100 ms is the longest start-up it allows after power-up, and the build checks it |
| Direct sound at the microphones | 0.06–3.70 ms (19 mm to 240 mm from the transmitter) |
| Echo from 0.8 m | 4.60–7.67 ms: **0.90 ms after the direct sound ends** |
| Echo from 3 m | 17.26–20.53 ms |
| Echo from 4 m | 23.02–26.37 ms; 174 ms remain before the next chirp |

The chirp must end before the nearest echo arrives, because the direct sound reaches 104 dB SPL at the nearest microphone, against at most 67 dB for any echo. A 3 ms chirp is the longest that leaves a clear gap at 0.8 m. The device cuts the direct sound after its filters (2E). With their 0.2 ms delay subtracted, the cut is at 3.9 ms and the 0.8 m echo starts at 4.4 ms, which leaves 0.5 ms for the transmitter to ring out (checked in Phase 5). Switching the amplifier off may give a small click; it lies mainly below the transmitter's 2.1 kHz resonance, far outside the chirp band, and the build checks it.

**Echo level:**
- **Panel:** the echo of the rigid 30 × 30 cm panel is computed by letting every point of the panel re-radiate the sound that reaches it (Kirchhoff approximation), on a 1 mm grid. Check: a 2 m panel at 1 m gives the mirror-image level to within 0.09 dB.
- **Transmitter:** its measured response and off-axis loss (section 2A), set to 70 dB SPL at 1 m on axis at its loudest frequency.
- **Air absorption:** ISO 9613-1, worst case over the room (L3: 18–25 °C, 20–80 % humidity).
- **Noise:** microphone self-noise in the band, −150 dBFS/√Hz with 0 dBFS = 130 dB SPL: **17.8 dB SPL** (6 kHz band), 17.0 dB SPL (5 kHz).
- **Gain from processing:** correlation with the sent chirp (multiplying the received signal by the chirp and summing) gives 10·log₁₀(B·T) (12.6 dB, 11.8 dB) and 64 microphones give 18.1 dB: **30.6 dB** and 29.8 dB.

| Echo at the microphones (dB SPL) | 0.8 m | 3 m | 4 m |
|---|---|---|---|
| Facing, view centre, 20 kHz option | 66.6 | **52.5** | 49.2 |
| Facing, view corner, 20 kHz option | 58.7 | 44.8 | 41.4 |
| Tilted 20°, view centre, 20 kHz option | 47.3 | 21.8 | 17.5 |
| Facing, view centre, 15 kHz option | 64.3 | 53.1 | 49.3 |
| Facing, view corner, 15 kHz option | 59.5 | 48.3 | 44.4 |
| Tilted 20°, view centre, 15 kHz option | 48.1 | 23.6 | 19.1 |

- **A8** (facing, 3 m, ≥ 10 dB above the map noise): map SNR **65.3 dB** on self-noise alone. At the A8 test condition, noise 20 dB below the echo at each microphone, it is 50.6 dB. Both options pass.
- **Worst case** (tilted panel at 4 m): map SNR 30.3 dB.
- The view corner loses up to 8 dB because the transmitter radiates less at 45°. The tilted panel loses up to 32 dB because its mirror direction misses the array; Step 1 A3 asks only for this case to be reported.

**Exposure:**
- **20 kHz option:** 37 % of each chirp falls in the 20 kHz third-octave band (17.8–22.4 kHz). Measured as the ICNIRP limit is defined (D11), with slow time weighting (a sound level meter's 1 s average), the level at 1 m is **47.4 dB SPL** against the 70 dB public limit; it reaches the limit only within 74 mm of the transmitter. Even the peak level at 1 m, 70 dB, meets the limit without any time weighting.
- **15 kHz option:** no sound in the 20 kHz band; 70 dB peak against 75 dB (D12, 16 kHz band).

**Range resolution** c/(2B), at the fastest speed: 2.9 cm (20 kHz option), 3.5 cm (15 kHz option).

## 2G. Camera overlay

The camera looks through the centre hole, so it sees almost the same directions as the array. The overlay error is the distance in the image between where a source appears and where the map puts it, as a share of the image width (Step 1 C2: ≤ 5 %). It is computed for the nine standard positions at 0.5, 2 and 5 m. Calibration at 2 m (C2) removes every error that does not change with distance.

The lens mapping is the Step 3 lens fit (`geom.camera_view`). It is the one Step 3 tool used in Step 2: it uses only the Step 2 lens data, and Step 3 tests it.

| Error source (assumed until the Phase 2 mount drawing) | Uncalibrated, worst | Calibrated at 2 m, worst |
|---|---|---|
| Lens 0.5 mm off the board centre (hole clearance) | 0.08 % | 0.06 % |
| Lens entrance up to 12 mm behind the front face (barrel length) | 1.02 % | 0.76 % |
| Focal length ±5 % (D4) | 2.87 % | 0 |
| Lens axis tilted 1° | 1.32 % | 0 |
| **All together: sum of the worst cases** | **5.29 %** | **0.82 %** |

The sum is an upper bound, whatever the signs of the errors. C2 passes with the calibration it requires (0.82 % against 5 %). Without calibration the bound is 5.3 %, so the calibration at 2 m is needed. The camera figure is the Step 3 view figure ([step3_view.png](../../simulation/results/step3/step3_view.png)): the lens mapping and the view of both modes.

## 2H. Connections

The microphone board connects to the five Pmod ports with 12-pin cables (8 signals, 3.3 V, ground each); the camera uses its own connector. Full list: [step2_connections.csv](../../simulation/results/step2/step2_connections.csv).

| Port (D7 p30–31) | Pins 1–4, 7–10 |
|---|---|
| JA: analogue-capable, pins in coupled pairs with series parts | PDM data 1–8 |
| JB: high-speed, 0 Ω, pairs 1–2, 3–4, 7–8, 9–10 | pin 1 **PDM clock**; pin 2 held low; PDM data 9–14 |
| JC: high-speed, 0 Ω | PDM data 15–22 |
| JD: high-speed, 0 Ω | PDM data 23–30 |
| JE: standard, 200 Ω series | PDM data 31–32; pin 3 transmitter signal; pin 4 amplifier enable; pins 7–10 spare |

Data line *k* carries microphones 2*k*−1 (SELECT low, driven after the falling edge) and 2*k* (SELECT high, after the rising edge). Step 7 assigns these numbers to board positions.

**Clock path:** FPGA pin → cable → CDCLVC1108 1:8 buffer on the microphone board → 8 microphones per output.
- **Clock source:** the FPGA's clock synthesiser (MMCM, mixed-mode clock manager: ×29, ÷5, ÷7.375 from 125 MHz, D14) makes a 98.305 MHz logic clock; ÷32 gives the PDM clock, **3.072034 MHz** (+11 ppm, PCM rate 48.001 kHz). Every result scales with the actual rate.
- **Clock pin:** it sits on a high-speed pin because the buffer needs input edges of at least 1 V/ns (D9 p5), which the 200 Ω standard pins do not give. Its pair partner is held low, as D7 recommends, so clock edges couple into no data line.
- **Clock cable:** with no resistor at the FPGA pin, the edge (about 1.5 ns) is as fast as the cable delay (1.5 ns), so the cable behaves as a transmission line and the edge would reflect and ring at the buffer, which could clock the microphones twice. The cable therefore ends at the buffer input in 100 Ω (the cable impedance) in series with 100 pF. The edge arrives once as a clean step, and the capacitor draws no steady current.
- **Power:** JB's 3.3 V pins feed the microphones and the clock buffer; JE's feed the amplifier, so its switching current stays off the microphone supply. The ground pins of all five ports are connected, as the return path of every signal.

| Check | Result |
|---|---|
| Clock cable | 100 Ω + 100 pF at the buffer. The line feeds them through its own 100 Ω, so τ = (100 + 100) Ω × 100 pF = 20 ns; charged within 5τ = 100 ns, inside the 156 ns half period |
| Clock edge at the buffer | First step 3.3 V × 100 / (100 + 40) = 2.36 V (needs 2.25 V, D9 p5) at 1.3 V/ns (needs 1 V/ns). The 0.11 V margin holds while the FPGA output is at most 47 Ω (40 Ω assumed; checked in Phase 2) |
| Clock edge at the microphones | 2.2 × 45 Ω × (8 × 10 pF + trace) ≤ 13 ns (D1 p7) allows **51 pF** of trace per buffer output, about 395 mm at 130 pF/m (rule, section 2C). The checks below are made at this limit, the worst any board may have |
| Duty cycle | FPGA pin 1 ns, buffer skew 2 × 0.18 ns, and 2 × 3.66 ns because a microphone may switch anywhere between 35 % and 65 % of its supply (D1 p7) on a 13 ns edge: **8.7 ns** high/low difference; 48–52 % allows 13 ns. The skew and the switching level shorten one half period and lengthen the other, so each counts twice |
| Data timing | FPGA out 6 ns + cable 2 × 1.5 ns + buffer 2 ns + board clock trace 2.6 ns + clock edge 4.1 ns + t_DV 100 ns + board data trace 2.0 ns + FPGA in 3 ns = **122.6 ns** in the 156.2 ns half period: **33.6 ns to spare**. JE (200 Ω) adds 1.4 ns; JA is safe for up to 1 kΩ in series (26.7 ns to spare) |
| Data held after sampling | At least 5.8 ns: a microphone holds its bit 5 ns past its own clock edge, which comes after the FPGA samples; cables and pins only add to this |
| Two microphones on one line | Released ≤ 30 ns after an edge, driven ≥ 40 ns after |
| Data line wiring | 200 pF allowed (D1 p8): after the cable (15 pF) and the FPGA pin (10 pF), 1.3 m of board trace; the board needs at most 0.3 m, counted in the data timing |
| Paired data lines | They switch only 40–100 ns after a clock edge and settle 34 ns before sampling, so coupling between them cannot change a sample |
| 3.3 V load | 93 mA on JB (microphones 72 mA, buffer) + 20 mA on JE while the amplifier is on; 1 A per port, and 1.5 A for the whole Zybo 3.3 V rail, which it shares with the FPGA, Ethernet, USB and HDMI (D7 p11). Phase 2 adds the Zybo's own use of the rail |
| Supply range | Zybo states 3.3 V ± 10 % (D7 p11); microphones and buffer accept up to 3.6 V, so the top 0.03 V of that tolerance is outside. Phase 2 confirms the accuracy of the Zybo regulator (ADP5052) from its datasheet and the Zybo schematic |

**Assumed until Phase 2** (D1 and D7 give no value): 10 pF per microphone clock input, 0.3 m cables at 5 ns/m, FPGA pin delays 6 ns out and 3 ns in, 1 ns high/low difference and 1.5 ns edges at the FPGA clock pin, 40 Ω FPGA output resistance, 100 Ω cable impedance, up to 1 kΩ in series on JA, and board data traces of at most 0.3 m at 130 pF/m and 6.5 ns/m (a 50 Ω trace). The FPGA tools check the pin delays exactly from the final constraints.

The clock settings use the MMCM limits of DS187 Table 72 (VCO 600–1200 MHz, phase detector 10–450 MHz) and the counter steps of UG472. Vivado's clock wizard confirms them when the FPGA design is built.

## Required results

| Result | File |
|---|---|
| Candidate comparison | Section 2A |
| Part data table | Section 2A |
| Response figure | [step2_response.png](../../simulation/results/step2/step2_response.png), [mic](../../simulation/results/step2/step2_response_mic.csv), [transmitter](../../simulation/results/step2/step2_response_tx.csv) |
| Signal-chain table | Section 2B |
| Rule table | Section 2C |
| Footprint drawing | [step2_footprint.png](../../simulation/results/step2/step2_footprint.png), [csv](../../simulation/results/step2/step2_footprint.csv) |
| Board drawing | [step2_board.png](../../simulation/results/step2/step2_board.png), [csv](../../simulation/results/step2/step2_board.csv) |
| Screen table | Section 2D |
| Filter figure | [step2_filter.png](../../simulation/results/step2/step2_filter.png), [csv](../../simulation/results/step2/step2_filter.csv), [coefficients](../../simulation/results/step2/step2_filter_coeffs.csv) |
| Active budget table and timing figure | [step2_active.png](../../simulation/results/step2/step2_active.png), [budget](../../simulation/results/step2/step2_active_budget.csv), [echo levels](../../simulation/results/step2/step2_active.csv) |
| Camera figure and table | [step3_view.png](../../simulation/results/step3/step3_view.png), [step2_camera.csv](../../simulation/results/step2/step2_camera.csv) |
| Connection table | [step2_connections.csv](../../simulation/results/step2/step2_connections.csv), [checks](../../simulation/results/step2/step2_connections_checks.csv) |

**Finish when:** every part is selected or carried as a Step 1 option, every parts check passes, and every rule has a value and a source. **Met.** The build confirms the assumed values listed in sections 2E–2H.
