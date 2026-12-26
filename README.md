# Echovision

Echovision is an acoustic camera: 64 digital microphones on one board, a Zybo Z7-20 (FPGA logic and an ARM processor on one chip) and a Pcam 5C camera looking through a hole in the centre of the board.

It has two modes:

- **Passive mode:** shows the sound power arriving from each direction as a continuous map over the live camera image (2–20 kHz).
- **Active mode:** transmits a chirp and shows the echo strength over direction and distance (14–20 kHz).

![Design card of the chosen layout](simulation/results/step4/step4_card_rings_o1.png)

*The chosen layout (top left), its spot width and strongest unwanted peak at each frequency, and its maps of a source at the centre ([Step 4](docs/phase1/step4-array-optimisation.md)).*

## Phase 1 result

Phase 1, design, is done. The chosen design is rings_o1: three rings of microphones, with the 20 kHz upper frequency.

| Item | Design |
|---|---|
| Microphones | 64 IM72D128 on a 200 × 200 mm board, in three rings of 9, 22 and 33 |
| Passive mode | 2–20 kHz; 10 maps per second, each from 100 ms of sound |
| Active mode | 3 ms chirp, 14–20 kHz, 70 dB SPL at 1 m; reflectors at 0.8–3 m (4 m reported); 5 maps per second |
| Recording | PDM clock 3.072 MHz; 48 kHz, 16 bits |
| Processing | FPGA: capture and delay-and-sum; ARM: maps and video overlay |
| Camera | Pcam 5C, 1280 × 720 at 30 frames/s, through the centre hole |
| Parts to buy | 223 USD, without the board, its assembly and the Phase 2 circuit parts; the Zybo, its power adapter and the HDMI cable are owned |

Every Phase 1 requirement is met in simulation; the closest to its limit is the passive spot width at 5 kHz, 28.2° against 30°. The evidence, the microphone numbering ([board figure](simulation/results/step7/step7_board.png)), the [parts list](simulation/results/step7/step7_parts.csv) and the checks for each build phase are in [Step 7](docs/phase1/step7-selection.md).

## Documents

- [How Echovision works](https://pulkkova.github.io/echovision/): an interactive guide to the physics, signal processing and hardware behind the design.
- [Roadmap](docs/roadmap.md): the six phases, from design to verification.
- [Phase 1 plan](docs/phase1/plan.md): the method of the design phase, in seven steps:
  1. [Requirements](docs/phase1/step1-requirements.md)
  2. [Components and rules](docs/phase1/step2-components-and-rules.md)
  3. [Models and tests](docs/phase1/step3-models-and-tests.md)
  4. [Array optimisation](docs/phase1/step4-array-optimisation.md)
  5. [Passive verification](docs/phase1/step5-passive-verification.md)
  6. [Active verification](docs/phase1/step6-active-verification.md)
  7. [Selection and handoff](docs/phase1/step7-selection.md)

## Code

The simulation is in MATLAB, with the Optimization Toolbox, under [simulation/](simulation/). Every step has one script in `simulation/scripts/` and writes its figures and tables to `simulation/results/stepN/`. The organisation of the code is described in the plan: [MATLAB organisation](docs/phase1/plan.md#matlab-organisation).

## Next

Phase 2: draw the schematic and lay out the microphone board from the Phase 1 design ([roadmap](docs/roadmap.md#phase-2--hardware)).

## License

MIT — see [LICENSE](LICENSE).
