/* Adapted from "Data manipulation and imputation" in this repo.
 *
 * The original script reads five waves (W1-W5) of a longitudinal survey
 * from co.first (a private SAS library) and, among other things:
 *   (a) derives a Belgian region ("Gewest": Vlaanderen/Brussel/Wallonie)
 *       from each wave's province code, and
 *   (b) backward-fills a handful of baseline demographic fields (gender,
 *       urbanization, education, job, household, age group, and Gewest
 *       itself) from later waves into W1 whenever W1 is missing --
 *       exactly the pattern used repeatedly through lines 199-361 of the
 *       original file.
 *
 * This bundle reproduces that logic verbatim against a small inline
 * five-row mock panel shaped like the real wide W1_.._W5_ layout, with
 * one respondent per province bucket plus one respondent who is missing
 * at W1 and must be filled in from a later wave. No real survey data is
 * used or required -- co.first/co.reduced/co.final are replaced by a
 * single WORK dataset built from DATALINES below.
 */

data reduced;
  input Surveyid
        W1_Province $ W2_Province $ W3_Province $ W4_Province $ W5_Province $
        W1_Gender W2_Gender W3_Gender W4_Gender W5_Gender
        W1_Urbanization W2_Urbanization W3_Urbanization W4_Urbanization W5_Urbanization
        W1_Education W2_Education W3_Education W4_Education W5_Education
        W1_Job W2_Job W3_Job W4_Job W5_Job
        W1_Household W2_Household W3_Household W4_Household W5_Household
        W1_Age_group W2_Age_group W3_Age_group W4_Age_group W5_Age_group;
  datalines;
1 10000 10000 10000 10000 10000 1 1 1 1 1 2 2 2 2 2 1 1 1 1 1 3 3 3 3 3 2 2 2 2 2 4 4 4 4 4
2 40000 40000 40000 40000 40000 2 2 2 2 2 1 1 1 1 1 2 2 2 2 2 1 1 1 1 1 1 1 1 1 1 3 3 3 3 3
3 60000 60000 60000 60000 60000 1 1 1 1 1 3 3 3 3 3 1 1 1 1 1 5 5 5 5 5 3 3 3 3 3 2 2 2 2 2
4 99999 99999 99999 4000  4000  . . . 2 2 . . . 1 1 . . . 1 1 . . . 4 4 . . . 2 2 . . . 5 5
5 20001 20001 20001 20001 20001 2 2 2 2 2 4 4 4 4 4 2 2 2 2 2 3 3 3 3 3 4 4 4 4 4 6 6 6 6 6
;
run;

data reduced;
  set reduced;
  length W1_Gewest W2_Gewest W3_Gewest W4_Gewest W5_Gewest $15.;
  if W1_Province in ('10000' '20001'  '30000' '40000' '70000') then W1_Gewest="Vlaanderen";
  else if W1_Province="4000" then W1_Gewest="Brussel";
  else if W1_Province in ("20002" "50000" "60000" "80000" "90000") then W1_Gewest="Wallonie";
  else W1_Gewest='NA';
  if W2_Province in ('10000' '20001'  '30000' '40000' '70000') then W2_Gewest="Vlaanderen";
  else if W2_Province="4000" then W2_Gewest="Brussel";
  else if W2_Province in ("20002" "50000" "60000" "80000" "90000") then W2_Gewest="Wallonie";
  else W2_Gewest='NA';
  if W3_Province in ('10000' '20001'  '30000' '40000' '70000') then W3_Gewest="Vlaanderen";
  else if W3_Province="4000" then W3_Gewest="Brussel";
  else if W3_Province in ("20002" "50000" "60000" "80000" "90000") then W3_Gewest="Wallonie";
  else W3_Gewest='NA';
  if W4_Province in ('10000' '20001'  '30000' '40000' '70000') then W4_Gewest="Vlaanderen";
  else if W4_Province="4000" then W4_Gewest="Brussel";
  else if W4_Province in ("20002" "50000" "60000" "80000" "90000") then W4_Gewest="Wallonie";
  else W4_Gewest='NA';
  if W5_Province in ('10000' '20001'  '30000' '40000' '70000') then W5_Gewest="Vlaanderen";
  else if W5_Province="4000" then W5_Gewest="Brussel";
  else if W5_Province in ("20002" "50000" "60000" "80000" "90000") then W5_Gewest="Wallonie";
  else W5_Gewest='NA';
run;

data final;
  set reduced;
  if W1_Gewest ='NA'  then do;
    if W5_Gewest='Brussel' then W4_Gewest='Brussel';
    if W4_Gewest='Brussel' then W3_Gewest='Brussel';
    if W3_Gewest='Brussel' then W2_Gewest='Brussel';
    if W2_Gewest='Brussel' then W1_Gewest='Brussel';
    if W5_Gewest='Vlaanderen' then W4_Gewest='Vlaanderen';
    if W4_Gewest='Vlaanderen' then W3_Gewest='Vlaanderen';
    if W3_Gewest='Vlaanderen' then W2_Gewest='Vlaanderen';
    if W2_Gewest='Vlaanderen' then W1_Gewest='Vlaanderen';
    if W5_Gewest='Wallonie' then W4_Gewest='Wallonie';
    if W4_Gewest='Wallonie' then W3_Gewest='Wallonie';
    if W3_Gewest='Wallonie' then W2_Gewest='Wallonie';
    if W2_Gewest='Wallonie' then W1_Gewest='Wallonie';
  end;
run;

proc freq data=reduced;
  tables W1_Gewest;
run;
proc freq data=final;
  tables W1_Gewest;
run;

data final;
  set final;
  if W1_Gender =.  then do;
    if W5_Gender=1 then W4_Gender=1;
    if W4_Gender=1 then W3_Gender=1;
    if W3_Gender=1 then W2_Gender=1;
    if W2_Gender=1 then W1_Gender=1;
    if W5_Gender=2 then W4_Gender=2;
    if W4_Gender=2 then W3_Gender=2;
    if W3_Gender=2 then W2_Gender=2;
    if W2_Gender=2 then W1_Gender=2;
  end;
run;

proc print data=final;
  var Surveyid W1_Province W1_Gewest W1_Gender W4_Gewest W4_Gender;
run;
