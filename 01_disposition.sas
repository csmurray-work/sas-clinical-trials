/* Run 01, 02 and 03 in order in the same SAS 9.4 session.
   All records are fictional. Allocation and actual exposure are separate. */
data subjects_raw;
    length id $3 arm $7 status $10;
    input id $ arm $ dosed status $;
    datalines;
A01 Active 1 Completed
A02 Active 1 Completed
A03 Active 1 Completed
A04 Active 1 Completed
A05 Active 1 Withdrew
A06 Active 0 Withdrew
A07 Active 1 Completed
A08 Active 1 Completed
A09 Active 1 Completed
A10 Active 1 Completed
A11 Active 1 Completed
A12 Active 1 Withdrew
C01 Control 1 Completed
C02 Control 1 Completed
C03 Control 1 Completed
C04 Control 1 Completed
C05 Control 1 Completed
C06 Control 1 Withdrew
C07 Control 1 Completed
C08 Control 1 Completed
C09 Control 1 Completed
C10 Control 1 Completed
C11 Control 1 Completed
C12 Control 1 Completed
;
run;

proc sort data=subjects_raw out=subjects nodupkey dupout=duplicate_ids;
    by id;
run;

data invalid_subjects;
    set subjects;
    if missing(id) or arm not in ('Active','Control')
        or dosed not in (0,1) or status not in ('Completed','Withdrew');
run;

/* Stop on ambiguous IDs rather than silently keeping the first record. */
%macro require_empty(ds);
    %local nbad;
    proc sql noprint;
        select count(*) into :nbad trimmed from &ds;
    quit;
    %if &nbad ne 0 %then %do;
        %put ERROR: Inspect &ds for &nbad records before proceeding.;
        %abort cancel;
    %end;
%mend;
%require_empty(duplicate_ids);
%require_empty(invalid_subjects);

proc sql;
    create table disposition as
    select arm, count(*) as allocated, sum(dosed) as exposed,
           sum(status='Completed') as completed,
           sum(status='Withdrew') as withdrew,
           mean(status='Completed') as completion_rate format=percent8.1
    from subjects group by arm;
quit;

title 'Table 1. Participant disposition by assigned group';
proc print data=disposition noobs; run;
title;
