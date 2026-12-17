/* ABC-123 educational review. Adapted from CDISC_Project programs 00-03.
   Use temporary libraries so permanent study tables remain untouched. */
%let reviewpath=%sysfunc(pathname(work));
libname abctmp "&reviewpath";
%macro chk_unique(ds=, key=);
  %local dsid nrec nkey rc;

  proc sort data=&ds out=abctmp.abc__chk_unique nodupkey;
    by &key;
  run;

  %let dsid = %sysfunc(open(&ds));
  %let nrec = %sysfunc(attrn(&dsid, nlobs));
  %let rc   = %sysfunc(close(&dsid));

  %let dsid = %sysfunc(open(abctmp.abc__chk_unique));
  %let nkey = %sysfunc(attrn(&dsid, nlobs));
  %let rc   = %sysfunc(close(&dsid));

  %if &nrec = &nkey %then
    %put NOTE: [chk_unique] &ds is unique by &key (&nrec records).;
  %else
    %put ERROR: [chk_unique] &ds has &nrec records but only &nkey distinct (&key) combinations.;
%mend chk_unique;

/*==========================================================================
  01_mock_sdtm.sas
  Purpose : Generate reproducible MOCK SDTM domains: DM, EX, DS, LB.
  Output  : abctmp.abc_dm  abctmp.abc_ex  abctmp.abc_ds  abctmp.abc_lb
  Study   : ABC-123 (fictional), 60 screened subjects,
            Drug X 10 mg vs Placebo, 12-week treatment.

  Built-in "messiness" so the ADaM programs have real work to do:
    - 4 screen failures (ARMCD='SCRNFAIL', no reference dates)
    - 1 subject randomised but never dosed (ACTARMCD='NOTTRT')
    - ~15% early discontinuers (fewer post-baseline visits)
    - a few dose reductions (2 EX records for one subject)
    - ~4% of lab results "NOT DONE" (missing values)
    - creatinine collected in mg/dL, standardised to umol/L
    - DS contains a milestone record AND a disposition record

  Synthetic data only. Seeds are fixed, so results are reproducible.
==========================================================================*/

/*--------------------------------------------------------------------------
  1. Subject master (drives every domain)
--------------------------------------------------------------------------*/
data abctmp.abc_master;
  length studyid $12 usubjid $20 subjid $8 siteid $4 sex $1
         race $40 ethnic $40 armcd actarmcd $8 arm actarm $20
         rfstdtc rfendtc rfxstdtc rfxendtc $10 dispdecod $40;

  call streaminit(20260921);
  studyid = 'ABC-123';

  do i = 1 to 60;
    subjid  = put(1000 + i, 4.);
    siteid  = put(101 + mod(i, 3), 3.);
    usubjid = catx('-', studyid, siteid, subjid);

    /* demographics */
    age = min(max(round(rand('normal', 62, 9)), 40), 85);
    sex = ifc(rand('uniform') < 0.45, 'M', 'F');

    u = rand('uniform');
    if      u < 0.70 then race = 'WHITE';
    else if u < 0.88 then race = 'BLACK OR AFRICAN AMERICAN';
    else if u < 0.96 then race = 'ASIAN';
    else                  race = 'OTHER';

    ethnic = ifc(rand('uniform') < 0.15, 'HISPANIC OR LATINO',
                                         'NOT HISPANIC OR LATINO');

    /* reference (randomisation / first dose) date */
    refdt = '01JAN2024'd + floor(rand('uniform') * 180);

    /* special subjects */
    scrnfail = (i in (7, 23, 41, 58));
    nottrt   = (i = 15);

    if scrnfail then do;
      armcd     = 'SCRNFAIL';  arm     = 'Screen Failure';
      actarmcd  = 'SCRNFAIL';  actarm  = 'Screen Failure';
      dispdecod = 'SCREEN FAILURE';
      lastdose  = .;
      maxvis    = 1;                       /* screening visit only */
      rfstdtc = ' '; rfxstdtc = ' '; rfxendtc = ' '; rfendtc = ' ';
    end;
    else do;
      if rand('uniform') < 0.5 then do; armcd = 'A'; arm = 'Drug 10 mg'; end;
      else                          do; armcd = 'B'; arm = 'Placebo';    end;
      rfstdtc = put(refdt, yymmdd10.);

      if nottrt then do;
        actarmcd  = 'NOTTRT';  actarm = 'Not Treated';
        dispdecod = 'WITHDRAWAL BY SUBJECT';
        lastdose  = .;
        maxvis    = 2;                     /* screening + baseline only */
        rfxstdtc = ' '; rfxendtc = ' ';
        rfendtc  = rfstdtc;
      end;
      else do;
        actarmcd = armcd;  actarm = arm;
        maxvis   = 5;
        if rand('uniform') < 0.15 then do;           /* early discontinuer */
          r = rand('uniform');
          if      r < 0.4 then dispdecod = 'ADVERSE EVENT';
          else if r < 0.8 then dispdecod = 'WITHDRAWAL BY SUBJECT';
          else                 dispdecod = 'LOST TO FOLLOW-UP';
          lastdose = 14 + floor(rand('uniform') * 70);   /* study day 14-83 */
        end;
        else do;
          dispdecod = 'COMPLETED';
          lastdose  = 84;                                /* 12 weeks */
        end;
        rfxstdtc = rfstdtc;
        rfxendtc = put(refdt + lastdose - 1, yymmdd10.);
        rfendtc  = put(refdt + lastdose,     yymmdd10.);
      end;
    end;

    endday = lastdose + 1;     /* last study day with a scheduled visit */
    output;
  end;
run;

/*--------------------------------------------------------------------------
  2. DM - Demographics
--------------------------------------------------------------------------*/
data abctmp.abc_dm;
  set abctmp.abc_master;
  length domain $2 ageu $6 country $3;
  domain  = 'DM';
  ageu    = 'YEARS';
  country = 'USA';
  keep studyid domain usubjid subjid siteid age ageu sex race ethnic
       armcd arm actarmcd actarm country
       rfstdtc rfxstdtc rfxendtc rfendtc;
run;

/*--------------------------------------------------------------------------
  3. EX - Exposure (dose reduction to 5 mg on day 29 for some drug subjects)
--------------------------------------------------------------------------*/
data abctmp.abc_ex;
  set abctmp.abc_master;
  where armcd ne 'SCRNFAIL' and actarmcd ne 'NOTTRT';

  length domain $2 extrt $20 exdosu $4 exstdtc exendtc $10;
  domain  = 'EX';
  exdosu  = 'mg';
  extrt   = ifc(armcd = 'A', 'DRUG X', 'PLACEBO');
  basedose = ifn(armcd = 'A', 10, 0);
  dosered  = (armcd = 'A' and lastdose >= 45 and mod(i, 7) = 0);

  if dosered then do;
    exseq = 1; exdose = basedose;
    exstdtc = put(refdt, yymmdd10.);
    exendtc = put(refdt + 27, yymmdd10.);
    output;

    exseq = 2; exdose = 5;
    exstdtc = put(refdt + 28, yymmdd10.);
    exendtc = put(refdt + lastdose - 1, yymmdd10.);
    output;
  end;
  else do;
    exseq = 1; exdose = basedose;
    exstdtc = put(refdt, yymmdd10.);
    exendtc = put(refdt + lastdose - 1, yymmdd10.);
    output;
  end;

  keep studyid domain usubjid exseq extrt exdose exdosu exstdtc exendtc;
run;

/*--------------------------------------------------------------------------
  4. DS - Disposition (milestone + disposition event records)
--------------------------------------------------------------------------*/
data abctmp.abc_ds;
  set abctmp.abc_master;
  length domain $2 dscat $30 dsterm dsdecod $40 dsstdtc $10;
  domain = 'DS';
  n = 0;

  if armcd ne 'SCRNFAIL' then do;              /* randomisation milestone */
    n = n + 1;  dsseq = n;
    dscat   = 'PROTOCOL MILESTONE';
    dsterm  = 'RANDOMIZED';
    dsdecod = 'RANDOMIZED';
    dsstdtc = rfstdtc;
    output;
  end;

  n = n + 1;  dsseq = n;                       /* end-of-study disposition */
  dscat   = 'DISPOSITION EVENT';
  dsterm  = dispdecod;
  dsdecod = dispdecod;
  dsstdtc = ifc(armcd = 'SCRNFAIL', put(refdt - 14, yymmdd10.), rfendtc);
  output;

  keep studyid domain usubjid dsseq dscat dsterm dsdecod dsstdtc;
run;

/*--------------------------------------------------------------------------
  5. LB - Laboratory (ALT, AST, creatinine, haemoglobin)
     Visits: SCREENING (day -14), BASELINE (day 1), WEEK 4/8/12 (day 29/57/85)
--------------------------------------------------------------------------*/
data abctmp.abc_lb_all;
  set abctmp.abc_master;

  length domain $2 lbcat $12 lbtestcd $8 lbtest $40 lborres $20 lborresu $10
         lbstresc $20 lbstresu $10 lbstat $10 lbnrind $8 visit $12 lbdtc $10;

  array vday{5}  _temporary_ (-14 1 29 57 85);
  array vname{5} $12 _temporary_ ('SCREENING' 'BASELINE' 'WEEK 4'
                                  'WEEK 8' 'WEEK 12');

  if _n_ = 1 then call streaminit(20260922);
  domain = 'LB';

  /* subject-specific baseline values */
  alt0   = max(round(rand('normal', 35, 10), 0.1), 8);
  ast0   = max(round(rand('normal', 28,  8), 0.1), 8);
  creat0 = max(round(rand('normal', 0.95, 0.18), 0.01), 0.4);   /* mg/dL */
  hgb0   = max(round(rand('normal', 13.5, 1.2), 0.1), 8);
  drugeff = (armcd = 'A');

  do v = 1 to maxvis;
    if v >= 3 and vday{v} > endday then leave;    /* no visits after exit */

    visitnum = v;
    visit    = vname{v};
    lbdt     = refdt + vday{v} - (vday{v} > 0);   /* study day -> calendar date */
    lbdtc    = put(lbdt, yymmdd10.);
    if not missing(rfstdtc) then lbdy = lbdt - refdt + (lbdt >= refdt);
    else lbdy = .;
    frac = max(vday{v} - 1, 0) / 84;              /* 0 at baseline, 1 at wk 12 */

    do t = 1 to 4;
      select (t);
        when (1) do;
          lbtestcd = 'ALT'; lbtest = 'Alanine Aminotransferase'; lbcat = 'CHEMISTRY';
          lborresu = 'U/L'; lbstresu = 'U/L';
          lbstnrlo = 7;  lbstnrhi = 56;  conv = 1;  rnd = 0.1;
          val = alt0 * (1 + 0.20 * drugeff * frac) + rand('normal', 0, 3);
        end;
        when (2) do;
          lbtestcd = 'AST'; lbtest = 'Aspartate Aminotransferase'; lbcat = 'CHEMISTRY';
          lborresu = 'U/L'; lbstresu = 'U/L';
          lbstnrlo = 10; lbstnrhi = 40;  conv = 1;  rnd = 0.1;
          val = ast0 * (1 + 0.10 * drugeff * frac) + rand('normal', 0, 3);
        end;
        when (3) do;
          lbtestcd = 'CREAT'; lbtest = 'Creatinine'; lbcat = 'CHEMISTRY';
          lborresu = 'mg/dL'; lbstresu = 'umol/L';    /* conventional -> SI */
          lbstnrlo = 53; lbstnrhi = 106; conv = 88.4; rnd = 0.01;
          val = creat0 * (1 + 0.05 * drugeff * frac) + rand('normal', 0, 0.04);
        end;
        when (4) do;
          lbtestcd = 'HGB'; lbtest = 'Hemoglobin'; lbcat = 'HEMATOLOGY';
          lborresu = 'g/dL'; lbstresu = 'g/dL';
          lbstnrlo = 12; lbstnrhi = 17.5; conv = 1; rnd = 0.1;
          val = hgb0 - 0.3 * drugeff * frac + rand('normal', 0, 0.3);
        end;
        otherwise;
      end;

      val = max(val, 0.1);

      if rand('uniform') < 0.04 then do;          /* ~4% not done */
        lbstat   = 'NOT DONE';
        lborres  = ' ';
        lbstresc = ' ';
        lbstresn = .;
        lbnrind  = ' ';
      end;
      else do;
        lbstat   = ' ';
        lborresn = round(val, rnd);
        lbstresn = round(lborresn * conv, 0.1);
        lborres  = strip(put(lborresn, best8.));
        lbstresc = strip(put(lbstresn, best8.));
        if      lbstresn < lbstnrlo then lbnrind = 'LOW';
        else if lbstresn > lbstnrhi then lbnrind = 'HIGH';
        else                             lbnrind = 'NORMAL';
      end;

      output;
    end;   /* tests  */
  end;     /* visits */
run;

proc sort data=abctmp.abc_lb_all;
  by usubjid visitnum lbtestcd;
run;

data abctmp.abc_lb;
  set abctmp.abc_lb_all;
  by usubjid;
  if first.usubjid then lbseq = 0;
  lbseq + 1;
  keep studyid domain usubjid lbseq lbtestcd lbtest lbcat
       lborres lborresu lbstresc lbstresn lbstresu lbstat
       lbstnrlo lbstnrhi lbnrind visitnum visit lbdtc lbdy;
run;

/* Sort every domain by its key */
proc sort data=abctmp.abc_dm; by usubjid;        run;
proc sort data=abctmp.abc_ex; by usubjid exseq;  run;
proc sort data=abctmp.abc_ds; by usubjid dsseq;  run;

/*--------------------------------------------------------------------------
  6. Quick sanity checks on the generated data
--------------------------------------------------------------------------*/
title 'SDTM DM: planned vs actual arm';
proc freq data=abctmp.abc_dm;
  tables armcd*actarmcd / list missing nocum;
run;

title 'SDTM DS: category by decode';
proc freq data=abctmp.abc_ds;
  tables dscat*dsdecod / list nocum;
run;

title 'SDTM LB: records and missing results by test';
proc means data=abctmp.abc_lb n nmiss min mean max maxdec=1;
  class lbtestcd;
  var lbstresn;
run;
title;

/*==========================================================================
  02_adsl.sas
  Purpose : Build ADSL (Subject-Level Analysis Dataset), one record per
            subject, following CDISC ADaM conventions.
  Input   : abctmp.abc_dm  abctmp.abc_ex  abctmp.abc_ds
  Output  : abctmp.abc_adsl

  Key rules (mirror the spec):
    TRT01P/N   planned treatment   <- DM.ARMCD
    TRT01A/N   actual treatment    <- DM.ACTARMCD
    TRTSDT/EDT first / last dose   <- min(EX.EXSTDTC) / max(EX.EXENDTC),
                                      records with a real dose or placebo only
    RANDDT     randomisation date  <- DS milestone 'RANDOMIZED'
    ITTFL      randomised                        (RANDDT not missing)
    SAFFL      randomised AND received >=1 dose  (ITTFL='Y' and TRTSDT present)
    EOSSTT     COMPLETED / DISCONTINUED          <- DS disposition event
==========================================================================*/

/*--------------------------------------------------------------------------
  1. Exposure: first and last dose date per subject
--------------------------------------------------------------------------*/
data abctmp.abc_ex_num;
  set abctmp.abc_ex;
  where exdose > 0 or upcase(extrt) = 'PLACEBO';   /* a real administration */
  exstdt = input(exstdtc, ?? yymmdd10.);
  exendt = input(exendtc, ?? yymmdd10.);
  format exstdt exendt date9.;
run;

proc sql;
  create table abctmp.abc_ex_sum as
  select usubjid,
         min(exstdt)                    as trtsdt format=date9.,
         max(coalesce(exendt, exstdt))  as trtedt format=date9.
  from abctmp.abc_ex_num
  where not missing(exstdt)
  group by usubjid;
quit;

/*--------------------------------------------------------------------------
  2. Disposition: randomisation date and end-of-study status
--------------------------------------------------------------------------*/
data abctmp.abc_ds_rand;
  set abctmp.abc_ds;
  where dscat = 'PROTOCOL MILESTONE' and dsdecod = 'RANDOMIZED';
  randdt = input(dsstdtc, ?? yymmdd10.);
  format randdt date9.;
  keep usubjid randdt;
run;

data abctmp.abc_ds_disp;
  set abctmp.abc_ds;
  where dscat = 'DISPOSITION EVENT';
  length eosstt $12 dcsreas $40;
  eosdt = input(dsstdtc, ?? yymmdd10.);
  format eosdt date9.;
  if dsdecod = 'COMPLETED' then do;
    eosstt = 'COMPLETED';
    dcsreas = ' ';
  end;
  else do;
    eosstt  = 'DISCONTINUED';
    dcsreas = dsdecod;
  end;
  keep usubjid eosdt eosstt dcsreas;
run;

/* Each source must be unique per subject or the merge below will misbehave */
%chk_unique(ds=abctmp.abc_ex_sum,  key=usubjid);
%chk_unique(ds=abctmp.abc_ds_rand, key=usubjid);
%chk_unique(ds=abctmp.abc_ds_disp, key=usubjid);
%chk_unique(ds=abctmp.abc_dm,      key=usubjid);

/*--------------------------------------------------------------------------
  3. Merge DM + EX + DS
--------------------------------------------------------------------------*/
proc sort data=abctmp.abc_dm     out=abctmp.abc_dm;  by usubjid; run;
proc sort data=abctmp.abc_ex_sum;              by usubjid; run;
proc sort data=abctmp.abc_ds_rand;             by usubjid; run;
proc sort data=abctmp.abc_ds_disp;             by usubjid; run;

data abctmp.abc_adsl_pre;
  merge abctmp.abc_dm(in=indm) abctmp.abc_ex_sum abctmp.abc_ds_rand abctmp.abc_ds_disp;
  by usubjid;
  if indm;                                   /* DM defines the subject list */
run;

/*--------------------------------------------------------------------------
  4. Derivations
--------------------------------------------------------------------------*/
data abctmp.abc_adsl_der;
  set abctmp.abc_adsl_pre;

  length trt01p trt01a $20 agegr1 $4 ittfl saffl complfl $1;

  /* Planned treatment (from ARMCD) */
  select (armcd);
    when ('A')  do; trt01p = 'Drug 10 mg';    trt01pn = 1;  end;
    when ('B')  do; trt01p = 'Placebo';       trt01pn = 2;  end;
    otherwise   do; trt01p = 'Screen Failure'; trt01pn = .; end;
  end;

  /* Actual treatment (from ACTARMCD); blank if never treated */
  select (actarmcd);
    when ('A')  do; trt01a = 'Drug 10 mg';    trt01an = 1;  end;
    when ('B')  do; trt01a = 'Placebo';       trt01an = 2;  end;
    otherwise   do; trt01a = ' ';             trt01an = .;  end;
  end;

  /* Age group */
  if not missing(age) then do;
    if age < 65 then do; agegr1 = '<65';  agegr1n = 1; end;
    else             do; agegr1 = '>=65'; agegr1n = 2; end;
  end;

  /* Numeric race code (controls display order in tables) */
  select (race);
    when ('WHITE')                      racen = 1;
    when ('BLACK OR AFRICAN AMERICAN')  racen = 2;
    when ('ASIAN')                      racen = 3;
    when ('OTHER')                      racen = 4;
    otherwise                           racen = .;
  end;

  /* Population flags */
  ittfl = ifc(not missing(randdt), 'Y', 'N');
  saffl = ifc(ittfl = 'Y' and not missing(trtsdt), 'Y', 'N');

  /* Treatment duration (days, inclusive) */
  if not missing(trtsdt) and not missing(trtedt) then
    trtdurd = trtedt - trtsdt + 1;

  /* Study completion flag, defined for randomised subjects only */
  if ittfl = 'Y' then complfl = ifc(eosstt = 'COMPLETED', 'Y', 'N');
run;

/*--------------------------------------------------------------------------
  5. Final ADSL: fixed variable order, labels
--------------------------------------------------------------------------*/
proc sql;
  create table abctmp.abc_adsl as
  select studyid, usubjid, subjid, siteid,
         age, ageu, agegr1, agegr1n, sex, race, racen, ethnic,
         arm, armcd, actarm, actarmcd,
         trt01p, trt01pn, trt01a, trt01an,
         randdt, trtsdt, trtedt, trtdurd,
         ittfl, saffl, complfl, eosstt, eosdt, dcsreas
  from abctmp.abc_adsl_der
  order by usubjid;
quit;

proc datasets lib=abctmp nolist;
  modify abc_adsl (label='Subject-Level Analysis Dataset');
  label studyid = 'Study Identifier'
        usubjid = 'Unique Subject Identifier'
        subjid  = 'Subject Identifier for the Study'
        siteid  = 'Study Site Identifier'
        age     = 'Age'
        ageu    = 'Age Units'
        agegr1  = 'Pooled Age Group 1'
        agegr1n = 'Pooled Age Group 1 (N)'
        sex     = 'Sex'
        race    = 'Race'
        racen   = 'Race (N)'
        ethnic  = 'Ethnicity'
        arm     = 'Description of Planned Arm'
        armcd   = 'Planned Arm Code'
        actarm  = 'Description of Actual Arm'
        actarmcd= 'Actual Arm Code'
        trt01p  = 'Planned Treatment for Period 01'
        trt01pn = 'Planned Treatment for Period 01 (N)'
        trt01a  = 'Actual Treatment for Period 01'
        trt01an = 'Actual Treatment for Period 01 (N)'
        randdt  = 'Date of Randomization'
        trtsdt  = 'Date of First Exposure to Treatment'
        trtedt  = 'Date of Last Exposure to Treatment'
        trtdurd = 'Total Treatment Duration (Days)'
        ittfl   = 'Intent-To-Treat Population Flag'
        saffl   = 'Safety Population Flag'
        complfl = 'Completers of Study Flag'
        eosstt  = 'End of Study Status'
        eosdt   = 'End of Study Date'
        dcsreas = 'Reason for Discontinuation from Study';
  format randdt trtsdt trtedt eosdt date9.;
quit;

/*--------------------------------------------------------------------------
  6. QC
--------------------------------------------------------------------------*/
%chk_unique(ds=abctmp.abc_adsl, key=usubjid);

proc sql noprint;
  select count(*) into :n_dm   trimmed from abctmp.abc_dm;
  select count(*) into :n_adsl trimmed from abctmp.abc_adsl;
quit;
%put NOTE: [QC] DM subjects = &n_dm, ADSL subjects = &n_adsl.;
%if &n_dm ne &n_adsl %then %do; %put ERROR: [QC] ADSL and DM subject counts differ.; %end;

title 'ADSL QC: population flags';
proc freq data=abctmp.abc_adsl;
  tables ittfl*saffl / list missing nocum;
run;

title 'ADSL QC: planned vs actual treatment (mismatches = protocol deviations)';
proc freq data=abctmp.abc_adsl;
  tables trt01p*trt01a / list missing nocum;
run;

title 'ADSL QC: treatment duration by actual treatment (safety population)';
proc means data=abctmp.abc_adsl(where=(saffl = 'Y')) n nmiss min mean max maxdec=1;
  class trt01a;
  var trtdurd age;
run;

title 'ADSL QC: subjects with dates out of order (expect 0 rows)';
proc print data=abctmp.abc_adsl noobs;
  where (not missing(trtsdt) and not missing(randdt) and trtsdt < randdt)
     or (not missing(trtedt) and trtedt < trtsdt);
  var usubjid randdt trtsdt trtedt;
run;
title;

/*==========================================================================
  03_adlb.sas
  Purpose : Build ADLB (Laboratory Analysis Dataset), a BDS structure:
            one record per subject x parameter x visit.
  Input   : abctmp.abc_lb  abctmp.abc_adsl
  Output  : abctmp.abc_adlb

  Key rules (mirror the spec):
    Population   Safety population only (ADSL.SAFFL = 'Y').
    AVAL         Standardised numeric result (LB.LBSTRESN); missing if NOT DONE.
    ADT / ADY    Analysis date; study day relative to ADSL.TRTSDT
                 (day 1 = first dose, no day 0).
    ABLFL        Baseline = LAST non-missing AVAL on or before TRTSDT
                 (assumes baseline sample is taken pre-dose on day 1).
    BASE/BNRIND  AVAL / ANRIND from the baseline record, per subject x parameter.
    CHG / PCHG   Post-baseline only:  AVAL - BASE ;  100 * CHG / BASE.
    ANRIND       LOW / NORMAL / HIGH vs. the standard-unit reference range.
    SHIFT1       Baseline reference-range category to post-baseline category.
    ANL01FL      'Y' = baseline record or post-baseline record with a result.

  Where a real study would window visits (e.g. "Day 26-32 -> Week 4"), the
  AVISIT derivation below is where that logic would go.
==========================================================================*/

/*--------------------------------------------------------------------------
  1. Bring in ADSL variables; keep safety-population subjects only
--------------------------------------------------------------------------*/
proc sql;
  create table abctmp.abc_lb_adsl as
  select a.*,
         b.saffl, b.trt01p, b.trt01pn, b.trt01a, b.trt01an,
         b.trtsdt, b.trtedt
  from abctmp.abc_lb as a
       inner join abctmp.abc_adsl as b
       on a.usubjid = b.usubjid
  where b.saffl = 'Y';
quit;

/*--------------------------------------------------------------------------
  2. Parameter, timing, analysis value, reference-range indicator
--------------------------------------------------------------------------*/
data abctmp.abc_adlb_1;
  set abctmp.abc_lb_adsl;

  length paramcd $8 param $60 parcat1 $12 avisit $12 anrind $8;

  /* Parameter */
  paramcd = lbtestcd;
  select (paramcd);
    when ('ALT')   paramn = 1;
    when ('AST')   paramn = 2;
    when ('CREAT') paramn = 3;
    when ('HGB')   paramn = 4;
    otherwise      paramn = .;
  end;
  param   = catx(' ', lbtest, cats('(', lbstresu, ')'));
  parcat1 = lbcat;

  /* Analysis date and study day (no day 0) */
  adt = input(lbdtc, ?? yymmdd10.);
  format adt date9.;
  if not missing(adt) and not missing(trtsdt) then
    ady = adt - trtsdt + (adt >= trtsdt);

  /* Analysis visit (straight mapping from SDTM VISIT) */
  select (visit);
    when ('SCREENING') do; avisit = 'Screening'; avisitn = -1; end;
    when ('BASELINE')  do; avisit = 'Baseline';  avisitn =  0; end;
    when ('WEEK 4')    do; avisit = 'Week 4';    avisitn =  4; end;
    when ('WEEK 8')    do; avisit = 'Week 8';    avisitn =  8; end;
    when ('WEEK 12')   do; avisit = 'Week 12';   avisitn = 12; end;
    otherwise          do; avisit = ' ';         avisitn =  .; end;
  end;

  /* Analysis value: missing when the test was NOT DONE */
  aval  = lbstresn;
  anrlo = lbstnrlo;
  anrhi = lbstnrhi;

  if not missing(aval) then do;
    if      aval < anrlo then anrind = 'LOW';
    else if aval > anrhi then anrind = 'HIGH';
    else                      anrind = 'NORMAL';
  end;
run;

/*--------------------------------------------------------------------------
  3. Baseline flag: last non-missing value on or before first dose
--------------------------------------------------------------------------*/
data abctmp.abc_bl_cand;
  set abctmp.abc_adlb_1;
  where not missing(aval) and not missing(adt) and adt <= trtsdt;
run;

proc sort data=abctmp.abc_bl_cand;
  by usubjid paramcd adt visitnum lbseq;
run;

data abctmp.abc_bl_flag;
  set abctmp.abc_bl_cand;
  by usubjid paramcd;
  if last.paramcd;
  ablfl = 'Y';
  keep usubjid lbseq ablfl;
run;

proc sort data=abctmp.abc_adlb_1; by usubjid lbseq; run;
proc sort data=abctmp.abc_bl_flag; by usubjid lbseq; run;

data abctmp.abc_adlb_2;
  merge abctmp.abc_adlb_1 abctmp.abc_bl_flag;
  by usubjid lbseq;
run;

/*--------------------------------------------------------------------------
  4. Carry baseline value / category to every record of that subject x param
--------------------------------------------------------------------------*/
data abctmp.abc_base_val;
  set abctmp.abc_adlb_2;
  where ablfl = 'Y';
  base   = aval;
  bnrind = anrind;
  keep usubjid paramcd base bnrind;
run;

proc sort data=abctmp.abc_adlb_2;   by usubjid paramcd visitnum lbseq; run;
proc sort data=abctmp.abc_base_val; by usubjid paramcd;                run;

data abctmp.abc_adlb_3;
  merge abctmp.abc_adlb_2 abctmp.abc_base_val;
  by usubjid paramcd;

  length shift1 $30 anl01fl $1;

  /* Change from baseline: post-baseline records with a result and a baseline */
  if ablfl ne 'Y'
     and not missing(adt) and not missing(trtsdt) and adt > trtsdt
     and not missing(aval) and not missing(base) then do;
    chg = aval - base;
    if base ne 0 then pchg = 100 * chg / base;
    if not missing(anrind) and not missing(bnrind) then
      shift1 = catx(' to ', bnrind, anrind);
  end;

  /* Analysis flag: baseline record, or post-baseline record with a result */
  if not missing(aval)
     and (ablfl = 'Y' or (not missing(adt) and adt > trtsdt)) then anl01fl = 'Y';
run;

/*--------------------------------------------------------------------------
  5. Final ADLB: fixed variable order, sort, labels
--------------------------------------------------------------------------*/
proc sql;
  create table abctmp.abc_adlb as
  select studyid, usubjid, saffl,
         trt01p, trt01pn, trt01a, trt01an,
         trtsdt, trtedt,
         paramn, paramcd, param, parcat1,
         avisitn, avisit, visitnum, visit,
         adt, ady,
         aval, anrlo, anrhi, anrind,
         base, bnrind, chg, pchg, shift1,
         ablfl, anl01fl,
         lbseq
  from abctmp.abc_adlb_3
  order by usubjid, paramn, avisitn, adt, lbseq;
quit;

proc datasets lib=abctmp nolist;
  modify abc_adlb (label='Laboratory Analysis Dataset');
  label studyid = 'Study Identifier'
        usubjid = 'Unique Subject Identifier'
        saffl   = 'Safety Population Flag'
        trt01p  = 'Planned Treatment for Period 01'
        trt01pn = 'Planned Treatment for Period 01 (N)'
        trt01a  = 'Actual Treatment for Period 01'
        trt01an = 'Actual Treatment for Period 01 (N)'
        trtsdt  = 'Date of First Exposure to Treatment'
        trtedt  = 'Date of Last Exposure to Treatment'
        paramn  = 'Parameter (N)'
        paramcd = 'Parameter Code'
        param   = 'Parameter'
        parcat1 = 'Parameter Category 1'
        avisitn = 'Analysis Visit (N)'
        avisit  = 'Analysis Visit'
        visitnum= 'Visit Number'
        visit   = 'Visit Name'
        adt     = 'Analysis Date'
        ady     = 'Analysis Relative Day'
        aval    = 'Analysis Value'
        anrlo   = 'Analysis Normal Range Lower Limit'
        anrhi   = 'Analysis Normal Range Upper Limit'
        anrind  = 'Analysis Reference Range Indicator'
        base    = 'Baseline Value'
        bnrind  = 'Baseline Reference Range Indicator'
        chg     = 'Change from Baseline'
        pchg    = 'Percent Change from Baseline'
        shift1  = 'Shift from Baseline in Ref Range Ind'
        ablfl   = 'Baseline Record Flag'
        anl01fl = 'Analysis Flag 01'
        lbseq   = 'Sequence Number (LB)';
  format trtsdt trtedt adt date9.;
quit;

/*--------------------------------------------------------------------------
  6. QC
--------------------------------------------------------------------------*/
%chk_unique(ds=abctmp.abc_adlb, key=usubjid paramcd visitnum);

title 'ADLB QC: subject x parameter with more than one baseline record (expect 0 rows)';
proc sql;
  select usubjid, paramcd, count(*) as n_baseline
  from abctmp.abc_adlb
  where ablfl = 'Y'
  group by usubjid, paramcd
  having count(*) > 1;
quit;

title 'ADLB QC: subjects with vs without a baseline record, by parameter';
proc sql;
  select paramcd,
         count(distinct usubjid)    as n_subjects,
         sum(ablfl = 'Y')           as n_with_baseline,
         calculated n_subjects - calculated n_with_baseline as n_no_baseline
  from abctmp.abc_adlb
  group by paramcd;
quit;

title 'ADLB QC: records by analysis visit and missing AVAL (test NOT DONE or no visit)';
proc freq data=abctmp.abc_adlb;
  tables avisitn*anl01fl / list missing nocum;
run;

title 'ADLB QC: change from baseline by parameter, visit and treatment';
proc means data=abctmp.abc_adlb(where=(anl01fl = 'Y' and not missing(chg)))
           nway n mean std min max maxdec=2;
  class paramcd avisitn trt01an;
  var chg;
run;

title 'ADLB QC: ALT shift from baseline at Week 12';
proc freq data=abctmp.abc_adlb(where=(paramcd = 'ALT' and avisitn = 12));
  tables trt01an*shift1 / norow nocol nopercent missing;
run;
title;

proc sql;
 create table work.abc_review as
 select count(*) as screened, count(distinct usubjid) as subjects,
        sum(ittfl='Y') as randomized, sum(saffl='Y') as treated,
        sum(ittfl='Y' and saffl='N') as undosed
 from abctmp.abc_adsl;
 create table work.abc_labs as
 select count(*) as lab_rows, count(distinct l.usubjid) as lab_subjects,
        sum(s.saffl ne 'Y') as outside_safety,
        sum(not missing(l.chg) and (missing(l.aval) or missing(l.base)
              or abs(l.chg-(l.aval-l.base))>1e-8)) as change_errors
 from abctmp.abc_adlb l left join abctmp.abc_adsl s on l.usubjid=s.usubjid;
quit;
data work.abc_check;
 merge work.abc_review work.abc_labs;
 if screened ne 60 or subjects ne 60 or randomized ne 56 or treated ne 55
    or undosed ne 1 or lab_subjects ne 55 or outside_safety ne 0 or change_errors ne 0 then do;
    put "ERROR: Review ABC-123 population or laboratory derivations." (_all_)(=);
    abort cancel;
 end;
run;
title 'ABC-123 | Synthetic population and laboratory checks';
proc print data=work.abc_check noobs;run;
title;
libname abctmp clear;
