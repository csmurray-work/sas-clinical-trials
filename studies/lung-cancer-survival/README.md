# Lung cancer survival · Veterans’ Administration study

I compared [PROC LIFETEST](04_survival.sas) with my [Python analysis](https://github.com/csmurray-work/Projects/tree/main/clinical/survival/) of the [Veterans’ Administration trial](https://stat.ethz.ch/R-manual/R-devel/library/survival/html/veteran.html). I count participants at risk just before each landmark and estimate survival after events on that day.

| Day | Standard at risk | Standard survival | Test at risk | Test survival |
|---:|---:|---:|---:|---:|
| 30 | 50 | 72.41% | 47 | 67.65% |
| 90 | 37 | 54.67% | 25 | 38.02% |
| 180 | 13 | 21.24% | 14 | 23.29% |
| 365 | 4 | 7.08% | 6 | 10.98% |

The SAS OnDemand export matched these Python reference results to the precision shown. Only ten participants remain at risk across both arms at day 365.

## Verify the export

After [running both studies](../../docs/SAS-ENVIRONMENTS.md), check WORK.CHECKS for 137 unique records, 69 and 68 participants by arm and 64 events in each arm. I obtained a log-rank p-value of 0.9277 in SAS OnDemand and 0.927727 in Python.

From the repository root, check the [saved OnDemand export](results/ondemand/landmarks.csv) with Python 3.10+.

```sh
cd studies/lung-cancer-survival
python check_landmarks.py results/ondemand/landmarks.csv
```

For a new run, substitute the downloaded CSV path. The [checker](check_landmarks.py) compares eight distinct arm-day pairs, risk counts and survival estimates. Check the log-rank result separately.
