# Which participants belong in each analysis?

I used a fictional two-arm study to explore how an analysis changes when allocation, exposure and follow-up disagree. The 24 participant records are deliberately small enough to audit by hand. All scores, groups and events are invented for practice.

Run [01_disposition.sas](01_disposition.sas), [02_endpoint.sas](02_endpoint.sas) and [03_safety.sas](03_safety.sas) in order in one SAS 9.4 session. The first program defines the shared QC macro. Stop if it flags records and inspect the named WORK table. Inputs are embedded in each program. No external files or permanent libraries are required.

## 1. Reconcile the populations

| Population | Active | Control |
|---|---:|---:|
| Allocated | 12 | 12 |
| Received a dose | 11 | 12 |
| Completed | 9 | 11 |
| Baseline and in-window score | 9 | 11 |

The last two rows happen to match. Their members differ. A04 completed but had a day 32 score outside the window. A12 withdrew after contributing a day 25 score. A06 was assigned but never dosed.

The disposition program checks duplicate identifiers, assignment, exposure and status. The next two programs check unmatched IDs and missing source fields. Duplicate participant-day visits stop processing.

## 2. Estimate change and challenge the missing-data assumption

The invented symptom scale runs from 0 to 50. Negative change indicates a lower score. Subtract day 0 from the nearest assessment to day 28 within days 25–31, choosing the earlier date for a tie. A02 has visits on days 27 and 29, so the selected change is −4.

| Summary | Active | Control | Active minus Control |
|---|---:|---:|---:|
| Observed mean change | −4.111 | −1.364 | −2.747 |
| Observed sample SD | 2.848 | 2.378 | — |
| Mean if every missing change is zero | −3.083 | −1.250 | −1.833 |

The observed comparison pairs scores within each participant, then compares changes between independent arms. The SAS program requests a two-sample t test. For an unequal-variance interval, inspect the Satterthwaite row. The test and interval still need verification in SAS.

Three active participants and one control lack a usable pair. Giving all four zero change reduces the magnitude of the contrast by about 0.91 points. This scenario illustrates sensitivity to missing follow-up. It cannot establish the missing outcomes or correct selection bias.

## 3. Count people and episodes separately

Use exposed participants as denominators. Count recorded onsets from day 1 through day 35 inclusive. Assume exposure begins on day 1 with no crossover. Four rows fall outside the rule, including one unexposed participant. The window is fixed because end-of-treatment dates are absent.

| Event | Active episodes | Active people / 11 | Control episodes | Control people / 12 |
|---|---:|---:|---:|---:|
| Any | 7 | 5 (45.5%) | 5 | 4 (33.3%) |
| Dizziness | 1 | 1 (9.1%) | 0 | 0 (0.0%) |
| Headache | 3 | 2 (18.2%) | 4 | 3 (25.0%) |
| Nausea | 3 | 3 (27.3%) | 1 | 1 (8.3%) |

A01 has two headache episodes and one nausea episode but counts once overall. The category grid preserves the zero for control dizziness. These descriptive counts do not account for varying observation time or imply causality.

## Independent check

Run `python verify.py` with Python 3.10+ and assertions enabled. The script reads the three input blocks directly, recalculates summaries and checks expected counts and sums. The tables above are Python reference values. SAS execution, log review and comparison of the actual SAS output remain pending.

For a negative test on a local copy, duplicate A01 in the first input. The disposition program should stop at `duplicate_ids`. Restore that input and repeat a participant-day pair in the second input to exercise `duplicate_days`.
