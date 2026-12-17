# Running the clinical analyses in SAS Studio

I have access to **SAS OnDemand for Academics** and **SAS Viya for Academics**. These are two possible environments for running the SAS programs, but access alone does not mean the code has been executed or validated in either one.

## SAS OnDemand for Academics

Upload the repository's SAS files and the two public input CSVs to a folder visible in SAS Studio. Server-side files are not the same as local Windows paths. Open `config.example.sas`, set `project_root` to the folder containing the programs and input CSVs, and set `output_root` to a writable folder.

Run `run_all.sas` from that folder, or submit `01_disposition.sas`, `02_endpoint.sas`, `03_safety.sas`, and `04_survival.sas` in order. Review the SAS log for errors, warnings, record counts, and PROC LIFETEST results.

## SAS Viya for Academics

Use SAS Studio in the Viya environment and upload the same files to accessible server storage. The DATA step, PROC SQL, PROC PRINT, and PROC EXPORT programs are conventional SAS code and should be portable when the necessary products are licensed. `PROC LIFETEST` requires SAS/STAT availability. CAS is **not** required by these programs; running in SAS Studio does not automatically make them CAS-native.

The `config.example.sas` file is a template. Replace its placeholder paths in your own environment. Do not commit login information, tokens, or private home paths.

## Required input files

- `outcomes.csv`: aggregate public study outcomes for NCT03095651, already in this repository.
- `veteran.csv`: public Veterans' Administration lung cancer study CSV from the [Rdatasets mirror](https://raw.githubusercontent.com/vincentarelbundock/Rdatasets/master/csv/survival/veteran.csv). Upload this separately after verifying its provenance and digest against the Python analysis.

The clinical registry [endpoint extraction](../studies/NCT03095651/) is Python-based and does not require SAS.

## What to verify in a native SAS run

The registry programs should reconcile eight groups, 33 safety participants, and 32 Day 12 endpoint participants. The survival exercise should read 137 records, with 69 and 68 participants and 64 events per arm. Review the log-rank result against the [Python reference](https://github.com/csmurray-work/Projects), and compare the exported landmark estimates with `check_landmarks.py`.

## Compatibility status

| Component | OnDemand | Viya SAS Studio |
|---|---|---|
| DATA step / PROC SQL / PROC PRINT | Expected to work; not yet run | Expected to work; not yet run |
| PROC LIFETEST | Requires SAS/STAT; not yet run | Requires SAS/STAT; not yet run |
| Python endpoint extractor | Run separately in Python | Run separately in Python |
| CAS-based execution | Not applicable | Not implemented |

**Important:** The existing programs set `%let folder=.;` internally. Until those assignments are replaced with a configurable project path, `run_all.sas` should be treated as a starter template, not a verified one-click runner. Do not interpret its presence as a completed compatibility test.
