/* Use 0 for diabetes only or 1 to add the SAS/STAT survival analysis. */
%let include_survival=0;
/* Create this directory before running survival. */
%let output_root=&project_root/output;
