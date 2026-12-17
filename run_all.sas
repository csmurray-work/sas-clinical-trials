/* Edit these settings in SAS Studio. Use absolute server paths without a trailing slash. */
%let project_root=/replace/with/server/path;
%let include_survival=0; /* 0 = diabetes only, 1 = both public studies */
%let output_root=&project_root/output; /* Existing directory for the optional survival export */

%macro require_file(path);
  %if not %sysfunc(fileexist(%superq(path))) %then %do;
    %put ERROR: Missing file &path;
    %abort cancel;
  %end;
%mend;
%let folder=&project_root/studies/NCT03095651;
%let survival_dir=&project_root/studies/lung-cancer-survival;
%put NOTE: Running clinical studies with &sysvlong;

%macro run_studies;
  %if &include_survival ne 0 and &include_survival ne 1 %then %do;
    %put ERROR: Set include_survival to 0 or 1.;
    %abort cancel;
  %end;
  %require_file(&folder/outcomes.csv);
  %require_file(&folder/01_disposition.sas);
  %require_file(&folder/02_endpoint.sas);
  %require_file(&folder/03_safety.sas);
  %if &include_survival %then %do;
    %require_file(&survival_dir/04_survival.sas);
    %require_file(&survival_dir/veteran.csv);
    %require_file(&output_root);
    %if %sysfunc(fileexist(&output_root/landmarks.csv)) %then %do;
      %put ERROR: Choose a fresh output folder to preserve the previous landmarks.csv.;
      %abort cancel;
    %end;
  %end;
  %include "&folder/01_disposition.sas";
  %include "&folder/02_endpoint.sas";
  %include "&folder/03_safety.sas";
  %if &include_survival %then %do;
    %let folder=&survival_dir;
    %include "&folder/04_survival.sas";
  %end;
%mend;
%run_studies;
