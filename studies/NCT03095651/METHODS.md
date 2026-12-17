# NCT03095651 data dictionary

[Outcomes by treatment arm](outcomes.csv) · [Registry results](https://clinicaltrials.gov/study/NCT03095651?tab=results)

| CSV field | Source definition |
|---|---|
| arm | Group title in the posted outcomes |
| exposed | Participants who received at least one dose, from the safety denominators |
| any_ae | Participants experiencing an adverse event, up to 33 days |
| ae_stop | Participants discontinuing study drug due to an adverse event, up to 12 days |
| gir_n | Day 12 maximal glucose infusion rate analysis population |
| gir_mean | Reported mean maximal glucose infusion rate in mg/kg/min, up to 24 hours after dosing on Day 12 |

I match group IDs within each outcome and treatment labels across outcomes. I preserve zero participant counts and leave unreported measurements blank. The safety outcomes cover different follow-up periods.

In [gir.csv](gir.csv), `id` and `group` identify the registry arm. `participants` and `mean` correspond to `gir_n` and `gir_mean`. The registry allows lower confidence limits truncated at zero. None of the six reported lower limits is zero.
