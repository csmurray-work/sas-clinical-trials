# SAS 9.4 | Clinical trial programming

I use this repository to practice turning study records into tables that another analyst can check. I start with the analysis population, define which observations qualify and reconcile the reported counts against the source records.

## Participant disposition, change from baseline and safety

I created a fictional study with 24 participants. Nine people in the active arm completed follow-up and nine had an eligible score. Checking the IDs showed why matching totals alone can be misleading. One completer returned outside the visit window. Another participant withdrew after providing an eligible measurement.

| Program | Question I check |
|---|---|
| [01 · Disposition](01_disposition.sas) | Can I account for every assigned participant, including those who received no dose? |
| [02 · Endpoint](02_endpoint.sas) | Which observation counts when two assessments are equally close to day 28? |
| [03 · Safety](03_safety.sas) | How do I count one person with several events while retaining zero-event categories? |

Run 01 through 03 in order in the same SAS 9.4 session. The programs use WORK and share a quality-control macro. The t test requires SAS/STAT. [Methods and expected tables](METHODS.md) explain the visit window, missing data assumptions and reporting denominators.

Run `python verify.py` using Python 3.10+ with assertions enabled to recompute the expected summaries from the embedded records.

## Survival analysis with public follow-up data

I use [04_survival.sas](04_survival.sas) to set up a separate comparison with my [Python analysis](https://github.com/csmurray-work/Projects) of the [Veterans’ Administration lung cancer study](https://stat.ethz.ch/R-manual/R-devel/library/survival/html/veteran.html). I count people at risk immediately before each landmark and estimate survival through the events on that day.

| Day | Standard at risk | Standard survival | Test at risk | Test survival |
|---:|---:|---:|---:|---:|
| 30 | 50 | 72.41% | 47 | 67.65% |
| 90 | 37 | 54.67% | 25 | 38.02% |
| 180 | 13 | 21.24% | 14 | 23.29% |
| 365 | 4 | 7.08% | 6 | 10.98% |

These are Python reference results. Only ten participants remain at risk across both arms at day 365.

### Compare the two implementations

1. [Download the public CSV and run the Python analysis](https://github.com/csmurray-work/Projects#reproduce-the-analysis) to check the file digest.
2. Set `folder` in program 04 to a fresh working directory containing `veteran.csv`. Run it in SAS 9.4 with SAS/STAT and review the log. Check for 137 unique rows, arm sizes of 69 and 68, and 64 events in each arm. Compare the full log-rank result with the Python reference of p = 0.9277.
3. Run `python check_landmarks.py /path/to/landmarks.csv`. The [checker](check_landmarks.py) requires eight distinct arm-day pairs, exact risk counts and agreement to the precision of the reference estimates.

## Verification and training

Python reference checks passed on the fictional study and independently calculated landmark rows. [Native SAS execution and log review](https://github.com/csmurray-work/sas-clinical-trials/issues/2) are pending. These are AI-assisted programming exercises.

- SAS Certified Associate: Programming Fundamentals Using SAS 9.4
- SAS Certified Specialist: Base Programming Using SAS 9.4

[Credential profile](https://www.credly.com/users/christophermurray)
