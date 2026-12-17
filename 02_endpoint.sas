/* Day 0 baseline and a day 28 target. Lower symptom scores are favorable. */
data visits;
    length id $3;
    input id $ day score;
    datalines;
A01 0 31
A01 28 23
A02 0 24
A02 27 20
A02 29 18
A03 0 33
A03 28 30
A04 0 23
A04 32 19
A05 0 29
A05 14 32
A06 0 31
A07 0 28
A07 26 21
A08 0 25
A08 28 26
A09 0 32
A09 28 27
A10 0 27
A10 28 21
A11 0 30
A11 28 26
A12 0 26
A12 25 25
C01 0 29
C01 28 27
C02 0 23
C02 28 24
C03 0 34
C03 28 31
C04 0 27
C04 28 27
C05 0 26
C05 31 20
C06 0 32
C07 0 30
C07 28 28
C08 0 24
C08 28 25
C09 0 31
C09 28 27
C10 0 25
C10 28 24
C11 0 28
C11 28 30
C12 0 28
C12 28 27
;
run;

proc sql;
    create table bad_visits as
    select id, day from visits
    where id not in (select id from subjects) or missing(day) or missing(score)
       or score < 0 or score > 50;
    create table duplicate_days as
    select id, day, count(*) as copies from visits
    group by id, day having count(*) > 1;
quit;
%require_empty(bad_visits);
%require_empty(duplicate_days);

data candidates;
    set visits;
    distance=abs(day-28);
    if distance <= 3;
run;
proc sort data=candidates; by id distance day; run;
data selected;
    set candidates;
    by id;
    if first.id;
run;

proc sql;
    create table endpoint as
    select s.id, s.arm, s.status, b.score as baseline, f.day as selected_day,
           f.score as followup, f.score-b.score as change,
           coalesce(f.score-b.score,0) as zero_scenario
    from subjects s left join visits b on s.id=b.id and b.day=0
                    left join selected f on s.id=f.id
    order by s.arm,s.id;
quit;

title 'Table 2. Observed change and zero-change sensitivity scenario';
proc means data=endpoint n nmiss mean std median min max maxdec=3;
    class arm;
    var change zero_scenario;
run;
title 'Exceptions. Participants without a score pair';
proc print data=endpoint noobs;
    where missing(change);
run;
title 'Active minus Control. Read the Satterthwaite row for unequal variances';
proc ttest data=endpoint order=internal;
    class arm;
    var change;
run;
title;
