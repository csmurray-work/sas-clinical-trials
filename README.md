# Clinical Trial Programming in SAS and Python — Endpoints, Safety and Survival

[Study programs](run_all.sas) · [SAS Studio setup](docs/SAS-ENVIRONMENTS.md) · [Project index](https://github.com/csmurray-work/Projects)

I use SAS to answer a question that comes up in every study I work through. Who is actually counted in each result?

| Study | Question | Tools |
| --- | --- | --- |
| [ABC-123 · Synthetic laboratory study](studies/ABC-123/) | Why did 56 people enter randomization but only 55 contribute to the safety analysis? | SAS DATA step, PROC SQL and PROC FREQ |
| [SYN-MOTOR-001 · Synthetic motor scores](studies/SYN-MOTOR-001/) | How do missing visits and repeated events change the counts? | SAS and Python |
| [Diabetes · Published trial summaries](#diabetes-study--nct03095651) | Why did the safety and endpoint populations differ by one person? | SAS and Python |
| [Lung cancer · Public follow-up records](#survival-analysis-with-public-follow-up-data) | How do the treatment groups compare across the full follow-up period? | SAS LIFETEST and Python |

## SAS certifications

| Credential | Where I use it |
| --- | --- |
| **SAS Certified Specialist: Base Programming Using SAS 9.4** | [Joining trial records and checking analysis populations](https://github.com/csmurray-work/sas-clinical-trials/tree/main/studies/SYN-MOTOR-001/) |
| **SAS Certified Associate: Programming Fundamentals Using SAS 9.4** | [Checking study arms and participant counts](https://github.com/csmurray-work/sas-clinical-trials/blob/main/01_disposition.sas) |

[View my credentials on Credly](https://www.credly.com/users/christophermurray)

## Run the two public studies in SAS Studio

Start with [the OnDemand and Viya setup guide](docs/SAS-ENVIRONMENTS.md). The [configuration template](config.example.sas) and [run script](run_all.sas) provide a consistent starting point for server-side file paths. The survival program requires SAS/STAT.

## Diabetes study · NCT03095651

The trial reported safety outcomes for 33 participants and a Day 12 maximal glucose infusion rate for 32. I traced the difference to one group with seven exposed participants and six included in the endpoint. Two groups had no randomized participants, so I leave their means blank.

[Eight original arm summaries](outcomes.csv) · [Definitions and source checks](METHODS.md) · [Published results](https://clinicaltrials.gov/study/NCT03095651?tab=results)

| Run order | Purpose |
|---|---|
| [01 · Populations](01_disposition.sas) | Read the aggregate CSV and reconcile unique arms and denominators. |
| [02 · Endpoint](02_endpoint.sas) | Display the Day 12 means and compare eligible and exposed counts. |
| [03 · Safety](03_safety.sas) | Calculate participant percentages while preserving empty arms. |

Run `run_all.sas` with the default diabetes-only configuration. To verify the CSV from the repository root, use Python 3.10+ and curl.

```sh
curl -fL https://clinicaltrials.gov/api/v2/studies/NCT03095651 -o study.json
python verify.py study.json
```

## Survival analysis with public follow-up data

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
2. Enable survival in the [setup guide](docs/SAS-ENVIRONMENTS.md), run the SAS Studio entry point and review the log. Check for 137 unique rows, arm sizes of 69 and 68, and 64 events in each arm. Compare the full log-rank result with the Python reference of p = 0.9277.
3. Run `python check_landmarks.py /path/to/landmarks.csv`. The [checker](check_landmarks.py) requires eight distinct arm-day pairs, exact risk counts and agreement to the precision of the reference estimates.

## Related Python endpoint extraction

I also brought the Day 12 glucose infusion endpoint extraction from my earlier diabetes registry analysis into [`studies/NCT03095651/`](studies/NCT03095651/). The source [extractor](studies/NCT03095651/extract.py) and [group-level results](studies/NCT03095651/gir.csv) remain distinct from the SAS safety and disposition analysis above. They describe the same public study, so keeping them together makes it easier to compare methods without treating them as unrelated projects.
