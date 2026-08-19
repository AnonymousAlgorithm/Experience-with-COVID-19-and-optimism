/* Adapted from "Vicarious experience with lagged values control.sas.sas"
 * in this repo, specifically the %macro analysis_v(yvar=,xvar=) pattern
 * (lines 223-254) that this repo uses throughout: a parameterized macro
 * wrapping a PROC step, invoked repeatedly over every outcome/predictor
 * combination the paper reports (self_infection x Control_Infection_p,
 * other_infection x Control_Infection_p, self_outcome_pos x
 * Control_pos_p, and again against the p2/p3 lags).
 *
 * This bundle keeps the same %macro(yvar=,xvar=) shape and the same
 * nine-call invocation pattern (three outcomes x three lags) as the
 * source, but swaps the PROC MIXED/MIANALYZE body for PROC MEANS so the
 * macro-expansion mechanics (parameter substitution across nine calls
 * against one shared WORK dataset) are what's actually being exercised,
 * against a small inline mock panel instead of the private "vicarious"
 * library. No real survey data used.
 */

data vicarious;
  input surveyid self_infection other_infection self_outcome_pos
        Control_Infection_p Control_Infection_p2 Control_Infection_p3
        Control_pos_p Control_pos_p2 Control_pos_p3;
  datalines;
1 4 3 60 2 1 . 58 55 .
2 5 4 65 3 2 1 62 60 57
3 3 2 55 1 . . 50 . .
4 6 5 70 4 3 2 68 65 61
5 4 4 62 2 2 1 59 58 56
6 5 3 58 3 1 . 55 52 .
;
run;

%macro analysis_v(yvar=,xvar=);
  proc means data=vicarious n mean std min max maxdec=2;
    var &yvar &xvar;
  run;
%mend analysis_v;

%analysis_v(yvar=self_infection,xvar=Control_Infection_p)
%analysis_v(yvar=other_infection,xvar=Control_Infection_p)
%analysis_v(yvar=self_outcome_pos,xvar=Control_pos_p)

%analysis_v(yvar=self_infection,xvar=Control_Infection_p2)
%analysis_v(yvar=other_infection,xvar=Control_Infection_p2)
%analysis_v(yvar=self_outcome_pos,xvar=Control_pos_p2)

%analysis_v(yvar=self_infection,xvar=Control_Infection_p3)
%analysis_v(yvar=other_infection,xvar=Control_Infection_p3)
%analysis_v(yvar=self_outcome_pos,xvar=Control_pos_p3)
