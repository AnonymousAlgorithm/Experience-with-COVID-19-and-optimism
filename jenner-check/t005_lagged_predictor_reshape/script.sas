/* Adapted from "Personal experience with lagged values control.sas" in
 * this repo (lines 53-217). The original takes the wide five-wave panel
 * and, for waves 2-5, carries forward the *prior* wave(s)' Control_*
 * measures as one-, two-, and three-wave-lagged predictors
 * (Control_Infection_P / _P2 / _P3 etc), missing (.) where a lag that
 * far back doesn't exist yet -- e.g. wave 2 has only a 1-wave lag, wave
 * 4 has 1/2/3-wave lags all populated. Each wave is OUTPUT as its own
 * row, exactly as in the source.
 *
 * This bundle keeps that reshape-with-lag logic verbatim for a trimmed
 * two-variable case (Control_Infection, Control_Outcome_Pos) against a
 * small inline four-subject wide mock panel instead of the private
 * co.imputed_noco library. No real survey data used.
 */

data control;
  input surveyid
        W1_Control_Infection W2_Control_Infection W3_Control_Infection W4_Control_Infection W5_Control_Infection
        W1_Control_Outcome_Pos W2_Control_Outcome_Pos W3_Control_Outcome_Pos W4_Control_Outcome_Pos W5_Control_Outcome_Pos;
  datalines;
1 2 3 3 4 4 60 62 65 68 70
2 1 1 2 2 3 55 56 58 60 63
3 3 3 4 4 5 70 72 74 75 78
4 2 2 2 3 3 58 59 60 61 63
;
run;

data control;
  set control;
  wave=2;
  Control_Infection=W2_Control_Infection;
  Control_Outcome_Pos=W2_Control_Outcome_Pos;

  Control_Infection_P=W1_Control_Infection;
  Control_Pos_p=W1_Control_Outcome_Pos;

  Control_Infection_P2=.;
  Control_Pos_p2=.;

  Control_Infection_P3=.;
  Control_Pos_p3=.;
  output;

  wave=3;
  Control_Infection=W3_Control_Infection;
  Control_Outcome_Pos=W3_Control_Outcome_Pos;

  Control_Infection_P=W2_Control_Infection;
  Control_Pos_p=W2_Control_Outcome_Pos;

  Control_Infection_P2=W1_Control_Infection;
  Control_Pos_p2=W1_Control_Outcome_Pos;

  Control_Infection_P3=.;
  Control_Pos_p3=.;
  output;

  wave=4;
  Control_Infection=W4_Control_Infection;
  Control_Outcome_Pos=W4_Control_Outcome_Pos;

  Control_Infection_P=W3_Control_Infection;
  Control_Pos_p=W3_Control_Outcome_Pos;

  Control_Infection_P2=W2_Control_Infection;
  Control_Pos_p2=W2_Control_Outcome_Pos;

  Control_Infection_P3=W1_Control_Infection;
  Control_Pos_p3=W1_Control_Outcome_Pos;
  output;

  wave=5;
  Control_Infection=W5_Control_Infection;
  Control_Outcome_Pos=W5_Control_Outcome_Pos;

  Control_Infection_P=W4_Control_Infection;
  Control_Pos_p=W4_Control_Outcome_Pos;

  Control_Infection_P2=W3_Control_Infection;
  Control_Pos_p2=W3_Control_Outcome_Pos;

  Control_Infection_P3=W2_Control_Infection;
  Control_Pos_p3=W2_Control_Outcome_Pos;
  output;

  drop W1_Control_Infection W2_Control_Infection W3_Control_Infection W4_Control_Infection W5_Control_Infection
       W1_Control_Outcome_Pos W2_Control_Outcome_Pos W3_Control_Outcome_Pos W4_Control_Outcome_Pos W5_Control_Outcome_Pos;
run;

proc sort data=control;
  by surveyid wave;
run;

proc print data=control;
  var surveyid wave Control_Infection Control_Infection_P Control_Infection_P2 Control_Infection_P3;
run;
