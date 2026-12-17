# Diabetes Trial Reporting · NCT03095651

[SAS analysis](#sas-analysis) · [Python extraction](extract.py) · [Methods](METHODS.md)

## Day 12 glucose infusion rate

I ran [extract.py](extract.py) against the NCT03095651.json snapshot from my original project. The output matched [gir.csv](gir.csv) byte for byte across all eight groups, including the two with no participants. The CSV is an endpoint extract from the full record.

I returned to the registry record in my type 2 diabetes project to check the Day 12 glucose infusion endpoint. [NCT03095651](https://clinicaltrials.gov/study/NCT03095651?tab=results) studied MK-5160 and insulin glargine in participants with type 1 or type 2 diabetes. It does not validate a metformin model.

## What the study reports

[All eight groups](gir.csv) are retained in registry order. The endpoint is the mean maximal glucose infusion rate in mg/kg/min during the 24 hours after dosing on Day 12. I kept the published precision, group labels and confidence limits. The registry describes 95% intervals with a qualification for lower limits truncated at zero. None of the six reported lower bounds is zero.

Two groups had no randomized participants. Their denominator is 0 and their results are blank. A missing result cannot be treated as a measured rate of zero. These summaries do not contain individual glucose or insulin trajectories.

## Check against the registry

I compared the outcome record in my project JSON with the public results posted April 1, 2019. The outcome fields matched. To repeat the extraction with Python 3.10+ on macOS or Linux, run

```sh
cd studies/NCT03095651
curl -fL https://clinicaltrials.gov/api/v2/studies/NCT03095651 -o study.json
python verify.py study.json
python extract.py study.json > current.csv
diff -u gir.csv current.csv
```

The [extractor](extract.py) joins counts and measurements by group ID. It stops if the study, endpoint definition or group alignment changes. Differences should be reviewed against the registry before updating the CSV.

Source credit goes to the study investigators and sponsor listed in the [ClinicalTrials.gov record](https://clinicaltrials.gov/study/NCT03095651). I used the public aggregate results only.

## SAS analysis

The trial reported safety outcomes for 33 participants and a Day 12 maximal glucose infusion rate for 32. I traced the difference to one group with seven exposed participants and six included in the endpoint. Two groups had no randomized participants, so I leave their means blank.

[Eight original arm summaries](outcomes.csv) · [Definitions and source checks](METHODS.md) · [Published results](https://clinicaltrials.gov/study/NCT03095651?tab=results)

| Run order | Purpose |
|---|---|
| [01 · Populations](01_disposition.sas) | Read the aggregate CSV and reconcile unique arms and denominators. |
| [02 · Endpoint](02_endpoint.sas) | Display the Day 12 means and compare eligible and exposed counts. |
| [03 · Safety](03_safety.sas) | Calculate participant percentages while preserving empty arms. |

Use the [SAS Studio setup](../../docs/SAS-ENVIRONMENTS.md) and run [run_all.sas](../../run_all.sas) with the default settings.
