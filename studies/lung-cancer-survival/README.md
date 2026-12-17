# Lung Cancer Survival Analysis in SAS

I use [04_survival.sas](04_survival.sas) to set up a separate comparison with my [Lung Cancer Survival Analysis — Kaplan–Meier Curves and Log-Rank Testing in Python and SAS](https://github.com/csmurray-work/Projects/tree/main/clinical/survival/) of the [Veterans’ Administration lung cancer study](https://stat.ethz.ch/R-manual/R-devel/library/survival/html/veteran.html). I count people at risk immediately before each landmark and estimate survival through the events on that day.

| Day | Standard at risk | Standard survival | Test at risk | Test survival |
|---:|---:|---:|---:|---:|
| 30 | 50 | 72.41% | 47 | 67.65% |
| 90 | 37 | 54.67% | 25 | 38.02% |
| 180 | 13 | 21.24% | 14 | 23.29% |
| 365 | 4 | 7.08% | 6 | 10.98% |

The SAS OnDemand export matched these Python reference results to the precision shown. Only ten participants remain at risk across both arms at day 365.

### Compare the two implementations

1. [Download the public CSV and run the Python analysis](https://github.com/csmurray-work/Projects/tree/main/clinical/survival#reproduce-the-analysis) to check the file digest.
2. Follow the [setup guide](../../docs/SAS-ENVIRONMENTS.md), run the SAS Studio entry point and review the log. Check for 137 unique rows, arm sizes of 69 and 68, and 64 events in each arm. Compare the full log-rank result with the Python reference of p = 0.9277.
3. From this folder, run `python check_landmarks.py /path/to/landmarks.csv`. The [checker](check_landmarks.py) requires eight distinct arm-day pairs, exact risk counts and agreement to the precision of the reference estimates.

[Verified OnDemand output](results/ondemand/landmarks.csv)
