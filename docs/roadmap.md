# Echovision
## Design and Build Roadmap

**Version:** 1.0

**What we are building:** An acoustic vision device with 64 digital PDM microphones arranged in an 8 × 8 grid and an RGB camera. In **passive mode**, it will show the direction and relative received sound level, but not the source distance. In **active mode**, it will transmit a chirp, use its echoes to estimate a reflector's direction and distance, and show the relative echo level. These levels are relative indicators, not calibrated sound-pressure measurements. Both modes will cover the area in front of the array and show results over live camera video.

Sound direction is estimated from the small differences in when sound reaches each microphone. To preserve those differences, all 64 PDM microphone signals must be captured continuously against a shared clock, with known alignment between channels and no lost data. Reading the signals one after another in software, or relying on operating-system scheduling, cannot provide that guarantee. A processor with dedicated capture peripherals could do so only if those peripherals support the full set of microphone streams; we cannot assume that for a conventional microcontroller. The design therefore uses FPGA logic to handle the many PDM inputs concurrently with controlled timing, leaving sound-direction calculations and the camera overlay to software.

**Starting point:** The team already owns a Zybo Z7-20, which combines FPGA logic and an ARM processor on one chip, matching this division of work. Phase 1 will verify that its available pins, logic resources and data-transfer capacity support the chosen microphone wiring and will decide where PDM-to-PCM conversion takes place. We have not yet selected the microphone model, spacing, transmitter, camera or connections.

**Development order:** Design the hardware for both modes from the beginning. Build the shared hardware and establish reliable recordings from all microphones. Complete and test **passive mode, including its camera overlay**, before implementing active mode. Include the transmitter's space and connections in the original hardware design so we do not need to remake the microphone PCB later.

## Phase 1: Set targets and choose the design

**Goal:** Agree on performance targets and select a feasible, affordable design for both modes before making the microphone PCB.

### What we want the device to achieve

| Goal | What we must define |
|---|---|
| Passive test sounds | Which sounds to locate, whether sounds may occur simultaneously, their distances and received levels at the array, and the background noise used for testing. |
| Viewing area | Horizontal and vertical angle limits in front of the array for each mode, and which directions must appear in the camera image. Rearward localization is not required, but rear sounds may create false forward results. |
| Active detection range | Nearest and farthest reflector distances from the array center; test reflector size, material and orientation; required detection success rate and allowed false detections. Define the test surroundings and how results are counted. |
| Accuracy | Maximum passive direction error, active direction error and active distance error at known test positions. Specify the minimum angular separation of two sounds only if simultaneous-source localization is required. |
| Camera overlay | Maximum allowed position error on the camera image at known test locations. For passive mode, state the assumed source distance used to align the overlay. |
| Speed | Minimum result update rate and maximum delay before a result appears on video, specified separately for each mode. |
| Budget | The maximum acceptable total hardware cost, including the PCB, transmitter, camera, connections and power supplies. |

### What we need to choose

| Design decision | What we must determine |
|---|---|
| Microphone array | Microphone model, sound-port orientation and center-to-center spacing. The outermost microphone centers span seven spacings in each direction; determine the PCB size from the complete layout. |
| Sound frequencies | Passive listening band and active chirp frequency range, shape and duration, within the usable ranges of the chosen components. |
| Active transmitter | Transducer, driver, chirp generation, and the power, signal and timing connections needed later. |
| Microphone recording | Shared PDM clock and channel wiring, known timing between channels, FPGA pin assignments, PCM sample rate, and where PDM-to-PCM conversion takes place. |
| Processing | Passive direction-estimation method, planned active echo-detection and location approach, and the Zybo memory and processing requirements. |
| Camera and physical layout | Camera and video-output interfaces, power supplies, connectors, camera calibration method, and camera and transmitter positions relative to the array. Reserve transmitter space and connections in the first build. |
| Parts and cost | Availability and estimated cost of all selected parts, the PCB and assembly. |

### Design method

1. **Set provisional targets.** Define the test sounds, viewing area, reflector, distances, accuracy, detection reliability, camera overlay, speed and budget using the tables above. Revise targets only when design evidence shows a necessary compromise.
2. **Find candidate designs.** Compare obtainable microphones, transmitters and other parts. For each candidate, propose array spacing, sound frequencies, chirp settings, processing methods, connections and mounting positions. Check basic size, interface and cost limits before spending time simulating it.
3. **Simulate passive performance.** Use MATLAB with Phased Array System Toolbox and Signal Processing Toolbox. Simulate the agreed test sounds reaching all 64 microphones at the specified directions, distances and levels, with background and microphone noise. Apply a candidate direction-estimation method; measure direction errors, misleading direction peaks and, if required, the ability to separate simultaneous sounds. Compare microphone spacing and frequency bands. Check how rear sounds could be mistaken for front sounds; simulation cannot remove this ambiguity. Use published microphone specifications where available and state assumptions.
4. **Check active feasibility without a full echo simulation.** Check that the transmitter and microphones support the chirp band. Estimate whether direct transmitter sound or continued vibrations after a chirp could hide nearby echoes, and whether echoes from the agreed distant reflector could be detected above noise. Include background noise and unwanted reflections. State the assumptions. These estimates do not establish detection reliability; measure that in Phase 5. Test uncertain hardware behavior early if it could change the PCB or major components.
5. **Check implementation throughout candidate evaluation.** Check available Zybo FPGA pins, signal voltages, microphone clocking and channel timing. Include the camera, video output and future transmitter connections. Estimate data rates, memory use, processing time and power, and check whether the design can meet the required update rates and video delays. Check PCB layout, mounting, availability and total cost. MATLAB performance does not prove the Zybo can meet the timing goals.
6. **Revise and select.** If a candidate fails a simulation or practical check, change the relevant parts or settings and repeat the affected checks. If the goals cannot be met at acceptable cost, agree on and record any changes to them. Select a design only when its predictions and practical checks support the agreed goals.

**Finished when:** We have agreed measurable targets, selected parts and settings for both modes, and defined the connections, mounting and camera coverage. MATLAB predicts passive performance under the agreed conditions. Active estimates and any necessary early tests support a plausible detection range, without claiming verified detection reliability. The planned design meets the estimated Zybo electrical, memory, processing and timing limits and the agreed budget. All microphone-PCB-critical part dimensions, connections, clocking and mounting provisions are resolved before fabrication.

## Phase 2: Build the shared hardware

Build and connect the 8 × 8 microphone PCB. Connect power and the camera, confirm live video output, and mount the array and camera in their planned positions. Leave the mounting space and electrical connections for the transmitter, but do not install it yet.

**Result:** The shared hardware passes basic electrical checks, displays live camera video and can accept the transmitter later without changing the microphone PCB.

## Phase 3: Record sound from all 64 microphones

Program the Zybo FPGA to capture all microphone channels with known, stable timing. Convert PDM data into PCM samples at the selected rate, using the conversion location chosen in Phase 1, and make the samples available to the ARM processor. Use a known test sound to check that each channel matches the correct microphone position, that the channels have the required timing alignment, and that no samples are missing.

**Result:** Repeatable recordings with correct channel assignments and aligned timing from all 64 microphones.

## Phase 4: Complete passive acoustic vision

Use the microphone recordings to estimate incoming sound directions and make a map of relative received sound level by direction. Calibrate and test the direction estimates at known angles, then calibrate the camera and align the acoustic map with live video. Account for the camera-to-array offset using a stated source-distance assumption. Under the Phase 1 test conditions, measure direction and overlay errors, update rate and display delay. If simultaneous sounds are required, test whether the system separates them.

**Result:** Passive direction mapping and its live camera overlay meet the agreed passive targets, using the stated distance assumption for overlay alignment. Finish this phase before starting active implementation.

## Phase 5: Complete active acoustic vision

Install the transmitter and generate the selected chirp. Check its acoustic output, and measure its position and emission timing relative to the array. Compare recordings with and without the test reflector, including unwanted reflections from the surroundings. Detect echoes and estimate reflector direction and distance using the sound paths from the transmitter to the reflector and then to each microphone. Show reflector positions and relative echo levels over live video. Across the agreed range, test detection success, false detections, direction and distance errors, overlay accuracy, update rate and display delay. Confirm passive mode still works.

**Result:** Active reflector detection and its camera overlay meet the agreed active targets without disrupting passive mode.

## Phase 6: Verify the complete device

Test both modes on the final assembled device under the conditions defined in Phase 1. Check direction and distance accuracy, detection reliability, camera alignment, result rates, display delays, mode switching, sustained operation and safe transmitter output. Record results and actual hardware cost; correct failures and repeat affected tests.

**Result:** The assembled device meets the agreed goals in both modes, supported by recorded measurements.

---

**End of Roadmap**
