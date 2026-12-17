# SAS 9.4 clinical programming exercises

This repository demonstrates clinical-programming methods on small, embedded fictional test fixtures. They are not a reduced or de-identified clinical trial, certification course data or evidence of a treatment effect. No patient records or clinical results are reported here.

| Program | Programming check |
|---|---|
| [Disposition](01_disposition.sas) | Reconcile allocation, exposure and completion; detect duplicate identifiers. |
| [Endpoint](02_endpoint.sas) | Select an in-window visit with a deterministic tie-break, check unmatched IDs and report missing pairs. |
| [Safety](03_safety.sas) | Distinguish event episodes from unique exposed participants and retain empty categories. |

## Verification status

Run the programs in order in a single SAS 9.4 session with SAS/STAT for the t test. They use the WORK library. Inspect the logs and stop on QC errors. [Fixture checks](METHODS.md) describe the invented records and expected outputs for testing purposes only.

```sh
python verify.py
```

The independent Python arithmetic checks pass with assertions enabled on Python 3.10+. They do not execute SAS. [SAS 9.4 execution and log review](https://github.com/csmurray-work/sas-clinical-trials/issues/2) are pending. No submission-ready outputs are claimed.

## Relevant training

- SAS Certified Associate: Programming Fundamentals Using SAS 9.4
- SAS Certified Specialist: Base Programming Using SAS 9.4

[Credential profile](https://www.credly.com/users/christophermurray)
