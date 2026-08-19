/* Adapted from "Analysis own experience.sas" in this repo (lines 264-278),
 * the PROC MIANALYZE step that pools PROC MIXED's per-imputation fixed
 * effects (via Rubin's rules) across the multiple datasets PROC MI
 * produced upstream. The original reads r.fixed -- itself the ODS OUTPUT
 * SOLUTIONF= from a PROC MIXED run BY _imputation_ -- and pools with
 * CLASS/MODELEFFECTS mirroring the MIXED model's predictor list.
 *
 * This bundle keeps the PROC MIANALYZE CLASS/MODELEFFECTS shape intact
 * but supplies its own small "fixed" input built inline to look like
 * five imputations' worth of PROC MIXED SOLUTIONF output for a
 * one-predictor model (time_since_exp, two levels plus intercept), so
 * pooling has real between-imputation variability to combine. No real
 * survey data or model results are used -- the parameter estimates
 * below are fabricated for illustration only.
 */

data fixed;
  input _imputation_ Effect $ time_since_exp $ Estimate StdErr DF;
  datalines;
1 Intercept    .  0.82 0.041 95
1 time_since_exp 0 0.35 0.052 95
1 time_since_exp 1 0.61 0.055 95
2 Intercept    .  0.79 0.043 95
2 time_since_exp 0 0.33 0.050 95
2 time_since_exp 1 0.58 0.057 95
3 Intercept    .  0.85 0.040 95
3 time_since_exp 0 0.37 0.053 95
3 time_since_exp 1 0.63 0.054 95
4 Intercept    .  0.81 0.042 95
4 time_since_exp 0 0.34 0.051 95
4 time_since_exp 1 0.60 0.056 95
5 Intercept    .  0.83 0.041 95
5 time_since_exp 0 0.36 0.052 95
5 time_since_exp 1 0.62 0.055 95
;
run;

proc mianalyze parms=fixed;
  class time_since_exp;
  modeleffects intercept time_since_exp;
  ods output ParameterEstimates=combined;
run;

proc print data=combined;
run;
