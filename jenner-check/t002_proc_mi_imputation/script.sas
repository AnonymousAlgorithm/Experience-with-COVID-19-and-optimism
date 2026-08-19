/* Adapted from "Data manipulation and imputation" in this repo (lines
 * 367-456), which runs PROC MI on the reduced five-wave panel with an
 * FCS (fully conditional specification) method: DISCRIM for the
 * categorical baseline/demographic variables and REG for the
 * continuous optimism/experience outcomes, keyed by SurveyID.
 *
 * This bundle keeps the same PROC MI shape -- CLASS list, FCS
 * DISCRIM(...)/REG(...) split, NIMPUTE, SEED -- but shrinks the
 * variable list to one wave's worth (W1) and swaps the private
 * co.final input for a small inline mock panel with a few
 * deliberately missing values, so the imputation has something to do.
 * No real survey responses are used.
 */

data final;
  input Surveyid
        W1_risk
        W1_Gender
        W1_Age_group
        W1_Education
        W1_Exp_Pers
        W1_Control_Infection
        W1_Self_Infection
        W1_Self_Outcome_Pos;
  datalines;
1 1 1 3 1 2 1 5 60
2 2 2 4 2 3 2 6 55
3 1 1 2 1 1 . 4 70
4 3 2 5 1 4 3 . 65
5 2 1 3 2 . 2 5 .
6 1 2 4 1 3 1 6 58
7 3 1 2 2 2 . 5 62
8 2 2 3 1 3 2 4 66
9 1 1 5 2 1 1 . 71
10 2 2 4 1 . 3 6 .
;
run;

proc mi data=final out=imputed_noco nimpute=5 seed=123;
  class
    W1_risk
    W1_Gender
    W1_Age_group
    W1_Education;
  fcs discrim(
    W1_risk
    W1_Gender
    W1_Age_group
    W1_Education/CLASSEFFECTS=INCLUDE);
  fcs reg(
    W1_Exp_Pers
    W1_Control_Infection
    W1_Self_Infection
    W1_Self_Outcome_Pos);
  var
    W1_risk
    W1_Gender
    W1_Age_group
    W1_Education
    W1_Exp_Pers
    W1_Control_Infection
    W1_Self_Infection
    W1_Self_Outcome_Pos;
run;

proc print data=imputed_noco (obs=11);
run;
