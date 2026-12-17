# NCT03095651 | Denominator reconciliation

I checked the first three posted outcomes against the [study results](https://clinicaltrials.gov/study/NCT03095651?tab=results) and the JSON saved in my diabetes project. All three outcome objects matched. The public source is the study sponsor’s aggregate report on ClinicalTrials.gov, last updated April 1, 2019.

| CSV field | Source definition |
|---|---|
| arm | Group title in the posted outcomes |
| exposed | Participants who received at least one dose, from the safety denominators |
| any_ae | Participants experiencing an adverse event, up to 33 days |
| ae_stop | Participants discontinuing study drug due to an adverse event, up to 12 days |
| gir_n | Day 12 maximal glucose infusion rate analysis population |
| gir_mean | Reported mean maximal glucose infusion rate in mg/kg/min, up to 24 hours after dosing on Day 12 |

Within each outcome I match group IDs, then compare group titles across outcomes. I preserve the registry’s zero counts and blank means. I never expand the aggregate rows into fictional participants.

The safety outcomes each use 33 participants across the groups. The infusion endpoint uses 32. In the type 2 diabetes MK-5160 32 nmol/kg group the corresponding denominators are seven and six. The registry describes endpoint eligibility requirements. The totals alone cannot establish why a particular person was excluded.

The SAS programs calculate denominator differences and percentages from the posted counts. A zero denominator leaves the percentage missing. The two safety outcomes have different follow-up windows. Neither provides individual event histories.
