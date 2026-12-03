/* Simulated survey rows (100) with the variable names and level labels of Bliss_Code.sas.
   Shows the three CONTRAST statements whose coefficients do not match their labels,
   next to corrected ones, and a reference-coded refit as an independent check. */
DATA termData;
  CALL STREAMINIT(753);
  LENGTH HadSkinCancer $3 Race $9 Income $14 HealthPlan $13;
  DO i = 1 TO 100;
    _STSTR = 1 + MOD(i, 4);
    _PSU = i;
    _LLCPWT = 100 + MOD(i*37, 200);
    r = RAND('UNIFORM');
    IF r < 0.34 THEN Race = "Hispanic"; ELSE IF r < 0.67 THEN Race = "Others"; ELSE Race = "White";
    r = RAND('UNIFORM');
    IF r < 0.34 THEN Income = "$29.9k -"; ELSE IF r < 0.67 THEN Income = "$30k-49.9K"; ELSE Income = "$50k+";
    r = RAND('UNIFORM');
    IF r < 0.34 THEN HealthPlan = "Medicaid"; ELSE IF r < 0.67 THEN HealthPlan = "No Plan"; ELSE HealthPlan = "Other Plans";
    p = 0.15 + 0.2*(Race = "Hispanic") + 0.1*(Income = "$50k+") + 0.2*(HealthPlan = "No Plan");
    IF RAND('UNIFORM') < p THEN HadSkinCancer = "Yes"; ELSE HadSkinCancer = "No";
    OUTPUT;
  END;
  DROP i r p;
RUN;

TITLE "As written: coefficients 1 1, 0 -1 and -1 0";
PROC SURVEYLOGISTIC DATA = termData;
  STRATUM _STSTR; CLUSTER _PSU; WEIGHT _LLCPWT;
  CLASS HadSkinCancer Race Income HealthPlan;
  MODEL HadSkinCancer (REF = "No") = Race Income HealthPlan / LINK = LOGIT;
  CONTRAST 'Hispanic vs. Other' Race 1 1 / ESTIMATE=EXP;
  CONTRAST '29.9k- vs. 30-49k' Income 0 -1 / ESTIMATE=EXP;
  CONTRAST 'No Plan vs. Medicaid' HealthPlan -1 0 / ESTIMATE=EXP;
RUN;

TITLE "Corrected: coefficients 1 -1, 1 -1 and -1 1";
PROC SURVEYLOGISTIC DATA = termData;
  STRATUM _STSTR; CLUSTER _PSU; WEIGHT _LLCPWT;
  CLASS HadSkinCancer Race Income HealthPlan;
  MODEL HadSkinCancer (REF = "No") = Race Income HealthPlan / LINK = LOGIT;
  CONTRAST 'Hispanic vs. Other' Race 1 -1 / ESTIMATE=EXP;
  CONTRAST '29.9k- vs. 30-49k' Income 1 -1 / ESTIMATE=EXP;
  CONTRAST 'No Plan vs. Medicaid' HealthPlan -1 1 / ESTIMATE=EXP;
RUN;

TITLE "Check: reference coding, odds ratios against the named level";
PROC SURVEYLOGISTIC DATA = termData;
  STRATUM _STSTR; CLUSTER _PSU; WEIGHT _LLCPWT;
  CLASS Race (REF="Others") Income (REF="$30k-49.9K") HealthPlan (REF="Medicaid") / PARAM = REF;
  MODEL HadSkinCancer (EVENT="Yes") = Race Income HealthPlan / LINK = LOGIT;
RUN;
