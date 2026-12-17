/* Run after 01. Preserve empty arms and posted means. */
data work.endpoint;
    set work.arms;
    denominator_gap = exposed - gir_n;
    label gir_n='Day 12 analysis N'
          gir_mean='Maximal glucose infusion rate, mean (mg/kg/min)'
          denominator_gap='Safety N minus Day 12 N';
    format gir_mean 8.2;
run;
proc print data=work.endpoint label noobs;
    var arm exposed gir_n denominator_gap gir_mean;
run;
