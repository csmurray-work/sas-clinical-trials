# Run the public studies in SAS Studio

I ran both studies in SAS OnDemand for Academics with SAS 9.4 M9 on December 17, 2026. Viya for Academics remains untested. The programs use WORK tables and ordinary files.

## Diabetes only

1. Create a project folder on the SAS server. Upload [run_all.sas](../run_all.sas) and preserve the [studies/NCT03095651](../studies/NCT03095651/) path beneath it. SAS needs the three programs and `outcomes.csv` in that folder.
2. In the server copy of the runner, set `project_root` to the absolute project folder path without a trailing slash. Leave `include_survival=0`.
3. Submit the entire runner in a fresh session. Inspect the log and compare the WORK tables with the [diabetes checks](../studies/NCT03095651/#sas-analysis).

## Add the survival study

This step requires SAS/STAT for PROC LIFETEST.

1. Follow the [Python reproduction instructions](https://github.com/csmurray-work/Projects/tree/main/clinical/survival#reproduce-the-analysis) to download and verify `veteran.csv`.
2. Place it beside [04_survival.sas](../studies/lung-cancer-survival/04_survival.sas) in `studies/lung-cancer-survival/` under the project folder.
3. Set `include_survival=1` and create the directory specified by `output_root`. The runner stops if it finds an existing `landmarks.csv` there.
4. Submit the runner again, review the log and [check the survival output](../studies/lung-cancer-survival/#verify-the-export).

Keep server paths and logs private. The root [disposition shortcut](../01_disposition.sas) preserves an existing profile link. The runner calls the study program directly.
