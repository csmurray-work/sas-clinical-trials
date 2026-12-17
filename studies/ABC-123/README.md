# Why 56 randomized participants became 55 in the safety analysis

I followed one simulated participant through the study records. The disposition data showed randomization, but the exposure data showed no dose. Keeping that participant in the randomized population and out of the safety population gave me a way to test both definitions.

## Run the study

Open [05_population_qc.sas](05_population_qc.sas) in a fresh SAS Studio session and submit the whole file. It generates the synthetic records with a fixed seed. No downloads or path changes are needed once the program is open. It creates temporary tables in WORK using the ABC_ prefix and clears the ABCTMP library assignment at the end.

## What I checked

| Stage | Result from SAS OnDemand | How I checked it |
| --- | ---: | --- |
| Screened | 60 | One subject record per ID |
| Randomized | 56 | Randomization milestone in the disposition records |
| Treated | 55 | Qualifying exposure, including placebo |
| Laboratory records | 1,044 | Unique subject, test and visit combinations |
| Lab subjects outside the safety population | 0 | Joined laboratory records back to subject flags |
| Inconsistent nonmissing changes | 0 | Compared each reported change with the result minus baseline |

I used the last available nonmissing result on or before first dose as baseline. That assumes same-day baseline samples were taken before dosing. The arithmetic check can catch inconsistent changes. It cannot establish whether a missing change should have been reported.

The final **WORK.ABC_CHECK** table summarizes these checks. I also inspect the log for duplicate keys and review the baseline counts by laboratory test. The SAS OnDemand run finished without errors or warnings. I haven't tested this program in Viya.

## Background

I adapted the setup, mock data, subject and laboratory programs from my SAS Studio **CDISC_Project** exercise. I moved the working tables into temporary storage and added a final reconciliation across populations. The exercise uses SDTM and ADaM conventions for teaching. It contains no patient records and has not undergone formal CDISC conformance testing.
