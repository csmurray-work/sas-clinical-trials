# Clinical trial programming in SAS 9.4

I’m moving from computational biology toward biostatistics and clinical trial programming. I built this practice study around a question that came up when I compared the tables. If nine people finished the study and nine have an endpoint, are they the same nine?

**In the active group, they aren’t.** One participant completed the study outside the visit window. Another withdrew after providing an eligible measurement. Checking totals alone would miss the difference.

[Read the methods, tables and exceptions](METHODS.md) · [Check the inputs independently](verify.py)

## Three connected projects

| Program | Decision to audit | SAS techniques |
|---|---|---|
| [01 · Disposition](01_disposition.sas) | Who was allocated, dosed and followed through completion? | DATA step, lengths, duplicate checks, PROC SORT, SQL summaries |
| [02 · Day 28 change](02_endpoint.sas) | Which visit qualifies when two dates are equally close? | BY groups, FIRST.id, left joins, PROC MEANS, PROC TTEST |
| [03 · Safety](03_safety.sas) | How many exposed people had an event, including repeat episodes? | CASE expressions, distinct counts, reporting grids, percentage formats |

### What changed the estimate?

The observed active-minus-control difference in mean change was **−2.75 points**. Assigning zero change to all four missing pairs moved it to **−1.83**. This deliberately simple assumption shows why I would ask about the reasons for missing assessments before interpreting a group difference.

## Reproduce the checks

Run the numbered programs in order in one SAS 9.4 session with SAS/STAT for the t test. The programs use WORK and embedded fictional records. Stop on any QC error. Inspect the log for unexpected missing values, conversions or truncation and reconcile each table with [METHODS.md](METHODS.md).

Run `python verify.py` with Python 3.10+ and assertions enabled for the independent arithmetic check. Python reference checks passed. SAS execution and log review are pending. No results here are clinical evidence or validated submission outputs.

## Training behind the work

- **SAS Certified Associate: Programming Fundamentals Using SAS 9.4** — reading records, checking variable attributes, applying conditions and summarizing data.
- **SAS Certified Specialist: Base Programming Using SAS 9.4** — combining tables, resolving duplicate keys, transforming records and checking output.

[Credential profile](https://www.credly.com/users/christophermurray)

This is an AI-assisted practice project. All 24 records are fictional. No certification questions, course datasets or patient data are included.
