/* Standalone SAS 9.4 + SAS/STAT exercise. Set folder to an existing
   server directory containing the hash-checked veteran.csv file.
   Use a fresh output directory for each validation run. */
%macro _default_folder;
    %global folder;
    %if %length(%superq(folder))=0 %then %let folder=.;
    %global output_root;
    %if %length(%superq(output_root))=0 %then %let output_root=&folder;
%mend;
%_default_folder;
filename source "&folder/veteran.csv";

data work.followup;
    infile source dsd dlm=',' firstobs=2 truncover;
    length celltype $32;
    input row_id arm celltype :$32. days event karno diagtime age prior;
    if _error_ or missing(row_id) or arm not in (1,2) or days <= 0
        or event not in (0,1) then do;
        put 'ERROR: Unexpected record at input row ' _n_;
        abort cancel;
    end;
    keep row_id arm days event;
run;

proc sql;
    create table work.checks as
    select count(*) as total, count(distinct row_id) as unique_rows,
           sum(arm=1) as standard_n, sum(arm=2) as test_n,
           sum(arm=1 and event=1) as standard_events,
           sum(arm=2 and event=1) as test_events
    from work.followup;
quit;

data _null_;
    set work.checks;
    if total ne 137 or unique_rows ne 137 or standard_n ne 69
       or test_n ne 68 or standard_events ne 64 or test_events ne 64 then do;
        put 'ERROR: Counts differ from the reference export.';
        abort cancel;
    end;
run;

/* Zero denotes censoring. Include both arms over all available follow-up. */
proc lifetest data=work.followup method=km plots=none outsurv=work.km;
    time days*event(0);
    strata arm / test=logrank;
run;

/* A KM curve is nonincreasing. MIN gives the last post-event
   estimate through the landmark, including events on that day. */
data work.landmarks;
    do day=30,90,180,365;
        output;
    end;
run;

proc sql;
    create table work.risk as
    select f.arm, l.day, sum(f.days >= l.day) as at_risk
    from work.followup f cross join work.landmarks l
    group by f.arm, l.day;

    create table work.comparison as
    select r.arm, r.day, r.at_risk, min(k.survival) as estimate format=12.9
    from work.risk r left join work.km k
      on r.arm=k.arm and k.days <= r.day
    group by r.arm, r.day, r.at_risk
    order by r.arm, r.day;
quit;

proc export data=work.comparison outfile="&output_root/landmarks.csv" dbms=csv;
    putnames=yes;
run;
