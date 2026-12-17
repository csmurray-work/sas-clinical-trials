# Running the studies in SAS Studio

I start with the diabetes study because the eight published summaries are already in this repository. The survival comparison adds a second dataset and requires PROC LIFETEST.

## Set up each environment

1. In SAS OnDemand for Academics, create a folder under Server Files and Folders. In Viya for Academics, use a folder accessible to the SAS Compute session. I use ordinary files and WORK tables throughout, with no CAS dependency.
2. Upload run_all.sas and config.example.sas to the project root. Preserve the studies subfolders. Put the three diabetes programs and outcomes.csv in `studies/NCT03095651/`. The root 01_disposition.sas is only a compatibility entry. Copy the folder's absolute server path from its properties into `project_root` in [run_all.sas](../run_all.sas). Leave off the trailing slash. Keep personal paths out of Git.
3. Submit the whole runner in a fresh session. With the default settings, check WORK.QC for eight unique arms, 33 exposed participants and 32 endpoint observations. Inspect WORK.ENDPOINT and WORK.SAFETY for the empty arms.

## Add the survival comparison

Follow the [Python instructions](https://github.com/csmurray-work/Projects/tree/main/clinical/survival#reproduce-the-analysis) to check veteran.csv before uploading it beside 04_survival.sas in `studies/lung-cancer-survival/`. Create an empty output folder, set `include_survival=1` in [config.example.sas](../config.example.sas) and point `output_root` to that folder. Submit the runner again. Use a fresh folder for each export to keep previous results intact.

Check WORK.CHECKS for 137 unique records, 69 and 68 participants by arm and 64 events per arm. Review the log for errors and warnings before downloading landmarks.csv. Run `python studies/lung-cancer-survival/check_landmarks.py /path/to/landmarks.csv` locally for each environment. Compare the log-rank p-value separately with 0.9277.

## Verified run

On December 17, 2026, I ran both studies in SAS OnDemand for Academics (SAS 9.4 M9). The registry check returned eight distinct arms, 33 exposed participants and 32 endpoint observations. PROC LIFETEST returned a log-rank p-value of 0.9277, consistent with Python’s 0.927727. All eight rows in the [aggregate export](../studies/lung-cancer-survival/results/ondemand/landmarks.csv) passed the Python checker.

To repeat that comparison from the repository root, run `python studies/lung-cancer-survival/check_landmarks.py studies/lung-cancer-survival/results/ondemand/landmarks.csv`.

Viya for Academics still needs a separate run. I keep logs private because they may contain account details and server paths.
