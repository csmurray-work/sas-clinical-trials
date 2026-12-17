/* Adapted from SYN-MOTOR-001 for noncommercial educational use.
   Set this to the directory containing the three synthetic CSVs. */
%let inputs=/replace/with/data/adam;
%macro load_motor(name);
    proc import datafile="&inputs/&name..csv" dbms=csv
        out=work.motor_&name replace;
        guessingrows=max;
    run;
    %if &syserr > 4 %then %abort cancel;
%mend;
%load_motor(adsl)
%load_motor(adeff)
%load_motor(adae)

/* Keep the two populations separate. One person may report several events. */
proc sql;
    create table work.motor_week12 as
    select s.usubjid, s.trt01p as arm, v.chg
    from work.motor_adsl s inner join work.motor_adeff v
        on s.usubjid=v.usubjid
    where s.ittfl='Y' and s.fasfl='Y' and v.paramcd='MOTSCORE'
        and v.avisitn=12 and not missing(v.aval);

    create table work.motor_eff as
    select s.trt01p as arm, count(*) as randomized,
        count(distinct s.usubjid) as unique_n,
        count(w.chg) as observed, mean(w.chg) as mean_change format=10.6
    from work.motor_adsl s left join work.motor_week12 w
        on s.usubjid=w.usubjid
    where s.ittfl='Y'
    group by s.trt01p;

    create table work.motor_safety as
    select s.trt01a as arm, count(distinct s.usubjid) as treated,
        count(distinct a.usubjid) as affected,
        calculated affected / calculated treated as incidence format=percent8.1
    from work.motor_adsl s left join work.motor_adae a
        on s.usubjid=a.usubjid and a.trtemfl='Y'
    where s.saffl='Y'
    group by s.trt01a;

    create table work.motor_review as
    select e.*, s.treated, s.affected, s.incidence
    from work.motor_eff e inner join work.motor_safety s on e.arm=s.arm
    order by e.arm;
quit;

/* Regression checks specific to this fixed educational dataset. */
data _null_;
    if n ne 2 then do; put "ERROR: Expected two arms"; abort cancel; end;
    set work.motor_review nobs=n;
    if randomized ne 60 or unique_n ne 60 or treated ne 60
       or missing(mean_change) or arm not in ('Active','Placebo')
       or (arm='Active' and (observed ne 49 or affected ne 37 or abs(mean_change+3.291837)>1e-6))
       or (arm='Placebo' and (observed ne 44 or affected ne 21 or abs(mean_change+1.436364)>1e-6))
    then do;
        put 'ERROR: Unexpected SYN-MOTOR-001 result ' arm=;
        abort cancel;
    end;
run;
title 'SYN-MOTOR-001 | Synthetic Week 12 and safety review';
proc print data=work.motor_review noobs label;
    var arm randomized observed mean_change treated affected incidence;
    label observed='Week 12 N' mean_change='Mean change'
          affected='Any emergent event' incidence='Percent treated';
run;
title;
