/* Run after 01. These are participant counts, not counts of episodes. */
data work.safety;
    set work.arms;
    if exposed > 0 then do;
        ae_fraction=any_ae/exposed;
        stop_fraction=ae_stop/exposed;
    end;
    format ae_fraction stop_fraction percent8.1;
    label any_ae='Participants with an AE through 33 days'
          ae_stop='Participants stopping due to an AE through 12 days';
run;
proc print data=work.safety label noobs;
    var arm exposed any_ae ae_fraction ae_stop stop_fraction;
run;
