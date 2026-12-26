# Phase 1, Step 4 — Array optimisation

**Procedure:** [Phase 1 plan](plan.md), Step 4 · **Requirements:** [Step 1](step1-requirements.md) · **Parts and rules:** [Step 2](step2-components-and-rules.md) · **Tools:** [Step 3](step3-models-and-tests.md)

**Question:** Which layout of each family gives the best ideal response within all rules?

**Inputs:** Step 1 requirements, Step 2 rules, the Step 3 tools and settings.

**Kept fixed:** ideal microphones, one distant source, no noise, no reflections.

**Physical basis:** the overall size of the layout sets the width: a larger layout gives a narrower main response. The spacing relative to the wavelength sets the unwanted peaks: wide spacing at high frequency repeats the main peak. 64 microphones cannot improve both at once, and both modes share one array, so the layout must balance both bands together. The microphone cells set the smallest spacing.

**Code and results:** [step4_array_optimisation.m](../../simulation/scripts/step4_array_optimisation.m) runs every case and writes its figures and tables to [results/step4](../../simulation/results/step4/).

## 4A. Cases

A case is one upper-frequency option, one family and one integer value. The search of a case gives the best design of each of the three rotations.

| Family | Integer values | Free parameters |
|---|---|---|
| Grid, separable | columns 4, 8, 16 | 6: inner and outer position and spacing ratio, along Y and along Z |
| Grid, row-and-column | columns 4, 8, 16 | 10: as above, plus bow and the spacing ratio at the edge row, along Y and along Z |
| Concentric rings | rings 2–6 | 5: inner and outer radius, spacing ratio, twist, start angle |
| Single-arm spiral | — | 5: inner and outer radius, spacing ratio, turns, start angle |
| Multi-arm spiral | arms 2, 4, 8 | 5: as the single arm, with turns per arm |
| Sunflower | — | 4: inner and outer radius, spacing ratio, start angle |

The ranges are those of Step 3 (3B). That gives 16 cases per option. With both options of Step 1 O1 (20 kHz and 15 kHz), there are 32 cases and 96 best designs.

## 4B. What a design must meet

Every design is checked against all of these, by the Step 3 tools:
- every Step 2 rule and the pattern limit F5 (Q ≥ 0.75), at its rotation;
- the widths: P4 (≤ 30° at 5 kHz) and A4 (≤ 15° at the lower edge of the active band), at every standard position;
- a main response with an edge along every ray, so that it can be measured.

A design that meets all of them is ranked by its score: the strongest unwanted peak over every condition of Step 1, minus the −6 dB limit. A design that breaks any of them ranks after every design that meets them.

## 4C. Method

**Search.** Every case is searched with the Step 3 search (3F): N = 4000 parameter sets spread evenly over the ranges, then the best M = 20 of each rotation improved one parameter at a time. The response of a parameter set is computed once and shared by the three rotations, since the rotation changes only the rules.

**N and M.** They are fixed like every other setting, before the other cases run. The family with the most parameters (row-and-column grid, 10 parameters) at its middle integer value (8 columns), 20 kHz option, is searched with N and M and again with both doubled. The best of every rotation must change by less than 0.2 dB. If it changes by more, the run stops, and N and M are doubled.

N = 2000, M = 10 failed: the equal and radial rotations did not change (−3.92 dB), but the along rotation improved from −3.27 to −3.82 dB, by 0.55 dB. Its better design started from sample 3836, which the 2000-set sample does not contain. The refinements of the 10 starts ended between −3.9 and −1.4 dB, so this case has many separate valleys, and 2000 sets do not cover 10 parameters densely enough. So N = 4000, M = 20, checked against 8000 and 40. The search with N and M is also that case's result, so no search is repeated.

**Saving.** Each case is saved to its own file when it ends, and one row is added to the progress table: its best per rotation, number of evaluations and minutes. A case already saved with the same parameters and settings is loaded instead of searched again. A stopped run therefore continues with the next unfinished case and loses at most the case that was running. The tables and figures are built from the saved cases at the end.

**Shortlist.** For each family and option, the shortlisted design is the best one over all its integer values and rotations, if it meets everything in 4B. Every other design is listed with its reason: it breaks a rule, it breaks a width limit, or how many dB it is behind the best of its family. Both modes share one array and one score (Step 3, 3E), so the design best for one mode is the design best overall. A shortlisted design whose score is above 0 dB does not meet the unwanted-peak requirement; it is still kept, marked as such, so that Step 5 can see the best each family can do.

## Required results

| Result | Content | File |
|---|---|---|
| Progress table | One row per case as it ends | `step4_progress.csv` |
| Effort table | Best of every rotation at N, M and at 2N, 2M, and the change | `step4_effort.csv` |
| Sample tables | Every sampled design of each family: parameters, widths, unwanted peaks, rank at each rotation | `step4_samples_<family>.csv` |
| Parameter figures | For each family, against each parameter: the score of every sample that meets everything in 4B, for each option, with the share of all samples that meets it; and the passive width at 5 kHz of every sample that meets the rules | `step4_parameters_<family>.png` |
| Best-design table | For every option, family, integer and rotation: rank, what it meets, score, widths and unwanted peaks of both modes, Q and layout radius | `step4_best.csv` |
| Shortlist | The shortlisted design of every family and option, every other design with its reason, and the parameters of each | `step4_shortlist.csv` |
| Trade-off figure | For every shortlisted design, by family with both options side by side: score, width at 5 kHz, width at the start of the active band, layout radius | `step4_tradeoff.png` |
| Design cards | One per shortlisted design. Top: the board with its cells; the spot width against frequency for the centre source and the widest of the 9 test positions (the larger of the two cuts); the strongest unwanted peak in the view against frequency for the centre source and the worst source direction. Below: ideal maps of the centre source at the standard frequencies of both modes. The worst source direction is found over every direction in front, 2.5° apart, and saved in the `_sources.csv` | `step4_card_<family>_o<option>.png`, with its .csv and `_sources.csv` |

## Results

The run took 93 min: 32 cases and the doubled effort case ([step4_progress.csv](../../simulation/results/step4/step4_progress.csv)).

**N and M** ([step4_effort.csv](../../simulation/results/step4/step4_effort.csv)): doubling 4000 and 20 to 8000 and 40 changes the best by 0.05 dB (equal, radial) and 0.15 dB (along), within 0.2 dB.

**Shortlist** ([step4_shortlist.csv](../../simulation/results/step4/step4_shortlist.csv), [step4_tradeoff.png](../../simulation/results/step4/step4_tradeoff.png)). Score: strongest unwanted peak minus the −6 dB limit; at most 0 dB meets the requirement.

| Family | 20 kHz option | Score | 15 kHz option | Score |
|---|---|---|---|---|
| Concentric rings | 3 rings, along | −6.35 dB | 3 rings, along | −7.04 dB |
| Single-arm spiral | equal | −5.08 dB | equal | −6.24 dB |
| Multi-arm spiral | 2 arms, equal | −3.93 dB | 2 arms, equal | −5.84 dB |
| Grid, row-and-column | 8 columns, equal | −3.92 dB | 8 columns, equal | −4.77 dB |
| Sunflower | radial | −3.60 dB | radial | −3.60 dB |
| Grid, separable | 8 columns, equal | **+1.38 dB** | 8 columns, equal | −0.65 dB |

On each card, the unwanted peak of the worst source direction equals the design's score to within 0.009 dB, the accuracy of the k grid (Step 3: halving its step changes the score by 0.006 dB). The worst source direction often lies outside the view: a sound beside the camera can still put an unwanted peak into the image.

Every family except the separable grid at 20 kHz meets the unwanted-peak requirement. The best, 3 concentric rings, keeps every unwanted peak at least 12.35 dB below the main peak at 20 kHz, and 13.04 dB at 15 kHz: beyond the −10 dB goal of P5 and A5. Its design card: [step4_card_rings_o1.png](../../simulation/results/step4/step4_card_rings_o1.png).

**What the results show** ([step4_best.csv](../../simulation/results/step4/step4_best.csv)):
- **The width limit P4 is reached.** Every feasible best design has a passive width at 5 kHz between 26.0° and 30.0°, at its worst standard position; the 12 shortlisted, 28.0°–30.0°. Step 1 set P4 at what the board can just give, so the layouts use nearly the whole board: most outer radii are at or close to the 95 mm end of their range. The 95 mm end is the same outer range for every round family; with cells along a ring about 97 mm would fit, which would widen the ring designs' P4 margin, but one range for all families keeps the comparison equal.
- **Rotation hardly matters.** The best scores of the three rotations of a case differ by at most 0.10 dB. The cells are rarely what limits a design; spacing and size are.
- **Rings: 3 is best.** 2 and 4 rings are 0.5–1.0 dB behind; 5 and 6 rings never meet the pattern limit F5.
- **Grids: 8 columns is best.** 4 and 16 columns are 3.8–7.4 dB worse: with fewer or more columns, the rows and columns repeat the main peak more strongly.
- **Multi-arm spiral: fewer arms are better** (2, 4, 8 arms: −3.93, −3.29, −2.77 dB at 20 kHz).
- **The 15 kHz option is 0.7–2.0 dB better for every family but the sunflower:** a lower top frequency reaches a smaller region of k.
- **Three parameters of the 20 kHz row-and-column grid sit at the end of their range:** the row bow y_bow = 1.25, the column bow z_bow = 0.8 and the column spacing ratio of the centre row y_g_c = 4. The family might do better beyond these ranges; they were set so that every layout stays a visible pattern (Step 3, 3B).

**Finish when:** every family has a best design and the shortlist is recorded. **Met.**
