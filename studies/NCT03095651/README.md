# Diabetes trial reporting · NCT03095651

I compared the safety and Day 12 analysis populations in the [MK-5160 and insulin glargine trial](https://clinicaltrials.gov/study/NCT03095651?tab=results). **33 participants received treatment and 32 contributed to the glucose infusion endpoint.** The difference came from the type 2 diabetes MK-5160 32 nmol/kg group, with seven exposed and six evaluated. The aggregate results do not explain the individual exclusion.

## SAS analysis

The [SAS Studio runner](../../docs/SAS-ENVIRONMENTS.md) runs these programs in order using [outcomes.csv](outcomes.csv).

| Program | What I check |
| --- | --- |
| [01 · Disposition](01_disposition.sas) | WORK.QC reconciles eight distinct arms and both population totals. |
| [02 · Endpoint](02_endpoint.sas) | WORK.ENDPOINT shows the mean maximal glucose infusion rate and denominator differences. |
| [03 · Safety](03_safety.sas) | WORK.SAFETY leaves percentages missing for the two empty arms. |

[Field definitions and follow-up windows](METHODS.md)

## Verify the registry data

[The endpoint extract](gir.csv) retains the registry IDs, group labels, denominators, means and 95% confidence limits in source order. I use [extract.py](extract.py) for the endpoint and [verify.py](verify.py) to compare both CSVs with the sponsor’s aggregate results. No participant records are reconstructed.

From the repository root, run these commands with Python 3.10+ and curl.

```sh
cd studies/NCT03095651
curl -fL https://clinicaltrials.gov/api/v2/studies/NCT03095651 -o study.json
python verify.py study.json
```

I checked the archived project snapshot against the results posted April 1, 2019. If a later record differs, review the source before replacing either file.
