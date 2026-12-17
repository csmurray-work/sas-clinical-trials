/* First dose on day 1 for exposed participants. Use a fixed 35-day window.
   The terms below are fictional examples, without standardized coding. */
data events;
    length id $3 term $12;
    input id $ onset term $;
    datalines;
A01 2 Headache
A01 5 Headache
A01 7 Nausea
A02 0 Nausea
A03 35 Headache
A04 36 Nausea
A05 9 Nausea
A06 3 Headache
A07 1 Dizziness
A08 2 Nausea
C01 10 Headache
C01 13 Headache
C02 19 Nausea
C04 8 Headache
C07 -1 Dizziness
C10 35 Headache
;
run;

proc sql;
    create table bad_events as
    select * from events where id not in (select id from subjects)
        or missing(term) or missing(onset);
quit;
%require_empty(bad_events);

proc sql;
    create table screened as
    select e.*, s.arm,
        case when s.dosed=0 then 'Unexposed'
             when e.onset < 1 then 'Before dose'
             when e.onset > 35 then 'After window'
             else 'Included' end as reason length=14
    from events e inner join subjects s on e.id=s.id;

    /* One additional row per included event for the overall category.
       Distinct IDs prevent repeat episodes from inflating incidence. */
    create table eligible as
    select arm,id,term from screened where reason='Included'
    union all
    select arm,id,'Any event' as term from screened where reason='Included';

    create table categories as
    select term from events
    union select 'Any event' as term from events;
    create table shell as
    select d.arm, d.exposed, c.term from disposition d cross join categories c;

    create table safety as
    select a.arm, a.term, a.exposed, count(b.id) as episodes,
           count(distinct b.id) as participants,
           case when a.exposed>0 then count(distinct b.id)/a.exposed
                else . end as incidence format=percent8.1
    from shell a left join eligible b on a.arm=b.arm and a.term=b.term
    group by a.arm,a.term,a.exposed order by a.arm,a.term;
quit;
title 'Table 3. Participants with reported events among exposed participants';
proc print data=safety noobs; run;
title 'Excluded source records';
proc print data=screened noobs; where reason ne 'Included'; run;
title;
