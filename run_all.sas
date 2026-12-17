/* Portable SAS Studio entry point.
   1. Upload the project files and the two public CSVs to SAS server storage.
   2. Update project_root and output_root for the active environment.
   3. Submit this program in SAS Studio. Inspect the log.
   Uses Base SAS for registry summaries; PROC LIFETEST needs SAS/STAT. */
%include "config.example.sas";
%let folder=&project_root;

%put NOTE: SAS version: &sysvlong;
%put NOTE: Project root: &project_root;
%put NOTE: Output root: &output_root;

%macro require_file(path);
  %if not %sysfunc(fileexist(&path)) %then %do;
    %put ERROR: Required server-side file missing: &path;
    %abort cancel;
  %end;
%mend;

%require_file(&project_root/outcomes.csv);
%require_file(&project_root/veteran.csv);

%include "&project_root/01_disposition.sas";
%include "&project_root/02_endpoint.sas";
%include "&project_root/03_safety.sas";
%include "&project_root/04_survival.sas";
