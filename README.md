# Clinical trial programming in SAS 9.4

I’m working toward a role in biostatistics and clinical trial programming. The first question I ask when I see a study table is who got counted. I use public follow-up data to check survival estimates and a separate set of fictional records to practice disposition, visit selection and safety reporting.

## Historical trial · Survival and censoring

[04_survival.sas](04_survival.sas) is a standalone SAS/STAT companion to my [Python analysis of the Veterans’ Administration lung cancer study](https://github.com/csmurray-work/Projects). It uses the public [survival package dataset](https://stat.ethz.ch/R-manual/R-devel/library/survival/html/veteran.html). No individual records are included here.

I use this example to check one detail: on a day with both events and censoring, who belongs in the denominator? The risk set counts everyone still under observation immediately before that day’s events. The estimate includes that day’s events.

| Day | Standard at risk | Standard survival | Test at risk | Test survival |
|---:|---:|---:|---:|---:|
| 30 | 50 | 72.41% | 47 | 67.65% |
| 90 | 37 | 54.67% | 25 | 38.02% |
| 180 | 13 | 21.24% | 14 | 23.29% |
| 365 | 4 | 7.08% | 6 | 10.98% |

These are **Python reference values**. At one year only ten people remain at risk across both arms. I would read those late estimates alongside the risk counts.

### Reproduce and compare

1. Follow the [source download and Python instructions](https://github.com/csmurray-work/Projects#reproduce-the-analysis). Run the Python analysis first to verify the CSV digest. Keep the downloaded file outside version control.
2. Set `folder` in the SAS program to a fresh working directory with `veteran.csv`. Run in SAS 9.4 with SAS/STAT. Check the log, 137 unique rows, arm sizes of 69 and 68, and 64 events per arm. Review the full follow-up log-rank result against the Python reference of p = 0.9277.
3. Run `python check_landmarks.py /path/to/landmarks.csv`. The [checker](check_landmarks.py) requires eight distinct arm-day pairs, exact risk counts and survival within half the last reported decimal place. It rejects missing or duplicated pairs.

The checker passed with independently calculated test rows. Execution of PROC LIFETEST, SAS log review and reconciliation of a real SAS export remain pending.

## Fictional study · Disposition, change and safety

The first three programs use invented data for 24 people. In the active arm, nine completed the study and nine had a usable endpoint. Comparing IDs reveals that one completer missed the visit window and one participant who withdrew still had a qualifying assessment.

| Program | Programming check |
|---|---|
| [Disposition](01_disposition.sas) | Reconcile allocation, exposure and completion; detect duplicate identifiers. |
| [Endpoint](02_endpoint.sas) | Select an in-window visit with a deterministic tie-break, check unmatched IDs and report missing pairs. |
| [Safety](03_safety.sas) | Distinguish event episodes from unique exposed participants and retain empty categories. |

## Verification status

Run programs 01 through 03 in order in a single SAS 9.4 session with SAS/STAT for the t test. They use the WORK library. Inspect the logs and stop on QC errors. [Fixture checks](METHODS.md) describe the invented records and expected outputs for testing purposes only.

```sh
python verify.py
```

The independent Python arithmetic checks pass with assertions enabled on Python 3.10+. They do not execute SAS. [SAS 9.4 execution and log review](https://github.com/csmurray-work/sas-clinical-trials/issues/2) are pending. No submission-ready outputs are claimed.

## Relevant training

- SAS Certified Associate: Programming Fundamentals Using SAS 9.4
- SAS Certified Specialist: Base Programming Using SAS 9.4

[Credential profile](https://www.credly.com/users/christophermurray)
