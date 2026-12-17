# Who contributed a Week 12 score?

I started with a synthetic motor-function study of 120 people. Both arms had 60 randomized participants, but only 93 people contributed a Week 12 score. I wanted to see exactly where the other 27 dropped out of the calculation.

| Arm | Randomized | Week 12 observed | No Week 12 score | Mean change | Any treatment-emergent event |
| --- | ---: | ---: | ---: | ---: | ---: |
| Active | 60 | 49 | 11 | −3.292 | 37/60 (61.7%) |
| Placebo | 60 | 44 | 16 | −1.436 | 21/60 (35.0%) |

I used planned treatment for the motor score and actual treatment for safety. The mean includes only people with an observed Week 12 score in the full analysis set. Missing scores could affect the comparison. I kept all treated participants in the safety denominator, even people with no event record. Counting distinct IDs prevents a second event from counting the same person twice.

## Reproduce the table

1. Upload the three CSVs and [SAS program](03_population_review.sas) to a folder in SAS Studio. Set `inputs` to its absolute server path and run the program. Check WORK.MOTOR_REVIEW. The program stops on a mismatch with the fixed study totals.
2. Run `python check.py` from this directory. The [Python check](check.py) recalculates change from the observed score and baseline. It prints arm, randomized count, observed count, mean change, treated count and affected count.

I ran SAS OnDemand on the original synthetic tables and verified the same results with Python on both the originals and the reduced files here. Viya remains untested.

## Source and scope

I adapted the **SYN-MOTOR-001 Synthetic Clinical Trial Statistical Programming Portfolio** and its version 1.0 statistical analysis plan for this noncommercial learning exercise. The source permits educational portfolio reuse with attribution. I retained only the fields used here from the subject, efficacy and event tables. All records are simulated. The example follows ADaM naming conventions and makes no claim of regulatory conformance or treatment benefit.
