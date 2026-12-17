/* SAS 9.4. Set folder to the directory containing outcomes.csv.
   These are posted aggregate counts, one row per study arm. */
%macro _default_folder;
    %global folder;
    %if %length(%superq(folder))=0 %then %let folder=.;
%mend;
%_default_folder;
data work.arms;
    length arm $80;
    infile "&folder/outcomes.csv" dsd dlm=',' firstobs=2 truncover;
    input arm :$80. exposed any_ae ae_stop gir_n gir_mean;
    if _error_ or missing(arm) or nmiss(exposed,any_ae,ae_stop,gir_n)>0
       or min(exposed,any_ae,ae_stop,gir_n)<0 or gir_n>exposed
       or any_ae>exposed or ae_stop>any_ae
       or (gir_n=0 and not missing(gir_mean))
       or (gir_n>0 and missing(gir_mean)) then do;
        put 'ERROR: Invalid aggregate record ' arm=;
        abort cancel;
    end;
run;
proc sql;
    create table work.qc as
    select count(*) as nrows, count(distinct arm) as unique_arms,
           sum(exposed) as safety_n, sum(gir_n) as endpoint_n
    from work.arms;
quit;
data _null_;
    set work.qc;
    if nrows ne 8 or unique_arms ne 8 or safety_n ne 33 or endpoint_n ne 32 then do;
        put 'ERROR: Reconcile arm totals with NCT03095651';
        abort cancel;
    end;
run;
proc print data=work.qc noobs; run;
