# Echovision — Design and build roadmap

**What we are building:** an acoustic camera. 64 digital PDM microphones on one flat board, with a camera looking through a hole at its centre.
- **Passive mode:** a map of relative received sound power over the forward directions.
- **Active mode:** the device sends a chirp, and its echoes give a map of relative echo strength over direction and distance.

Both maps are shown over live video. They are relative beamformer responses, not calibrated sound levels.

**Why an FPGA:** direction comes from the tiny differences in when sound reaches each microphone. All 64 PDM streams must therefore be captured continuously, on one clock, with known alignment and no lost samples. Software reading channels one after another cannot guarantee that. FPGA logic captures every input at once with fixed timing and does the delay-and-sum calculations; the ARM processor forms the maps from them and draws the video overlay.

**Starting point:** the Zybo Z7-20 we own, which has FPGA logic and an ARM processor on one chip.

**Order:** the hardware is designed for both modes from the start, including the transmitter's space and connections, so the microphone board is never remade. Passive mode, with its camera overlay, is finished before active mode is built.

## Phase 1 — Design

**Done.** The parts, the microphone layout and the processing were chosen from datasheets, calculations and MATLAB simulation, following the [Phase 1 plan](phase1/plan.md).

**Result** ([Step 7](phase1/step7-selection.md)): three rings of 9, 22 and 33 IM72D128 microphones; passive mode 2–20 kHz, active mode 14–20 kHz. Every Phase 1 requirement is met in simulation. The microphone numbering, the parts list and the checks for each build phase pass to Phase 2.

## Phase 2 — Hardware

Draw the schematic and lay out the microphone board from the Phase 1 design. Check footprints, connectors, power and clearances, confirm stock, and get a quote before ordering. Build the board, mount it with the camera, and reserve the transmitter's space and connection.

**Result:** the board passes basic electrical checks, the camera shows live video through the lens hole, and the transmitter can be added without changing the board.

## Phase 3 — Recording

Program the FPGA to capture all 64 microphones on the shared clock, check the PDM clock and data timing, convert PDM to PCM at the Phase 1 rate, and pass the samples to the ARM processor. With a known test sound, check that each channel belongs to the right microphone, that the channels are aligned, and that no samples are lost.

**Result:** repeatable, aligned recordings from all 64 microphones.

## Phase 4 — Passive mode

Compute the passive map from the recordings and show it over live video, with the camera calibrated and the camera-to-array offset handled at the stated source distance. Measure width, direction error, unwanted peaks, relative power, two sources, noise only, update rate and display delay against the Phase 1 targets.

**Result:** the passive map and its overlay meet the passive targets.

## Phase 5 — Active mode

Install the transmitter and generate the chirp. Measure its output, timing and position, and the direct sound at the microphones. With known reflectors, compute the angle–distance echo map and show it over video. Measure angle and range resolution, echo levels, unwanted peaks, overlay accuracy, update rate and display delay, and confirm passive mode still works.

**Result:** the active map and its overlay meet the active targets without disturbing passive mode.

## Phase 6 — Verification

Test the assembled device in both modes under the Phase 1 conditions: map quality, accuracy, unwanted responses, camera alignment, update rates, delays, mode switching, long operation and safe transmitter output. Record the results and the actual cost; fix failures and repeat the affected tests.

**Result:** the device meets its targets in both modes, backed by recorded measurements.
