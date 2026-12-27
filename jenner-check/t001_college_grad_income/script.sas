* SAS MiniProject #1;

*1 - Read in files (sample data stands in for the two .xlsx workbooks);
data income;
  input zip median pop;
  datalines;
19000 62000 20676
19007 45000 26756
19014 93000 10956
19021 43000 5159
19028 34000 27118
19035 102000 19764
19042 39000 15344
19049 98000 35971
19056 78000 18932
19063 54000 7758
19070 65000 14850
19077 35000 17856
19084 66000 13476
19091 53000 21106
19098 69000 25205
19105 43000 22912
19112 117000 26223
19119 96000 17110
19126 54000 17008
19133 92000 19149
19140 43000 36690
19147 70000 1272
19154 69000 38310
19161 71000 34116
19168 56000 27928
19175 86000 19687
19900 87000 30381
19901 52000 16084
;
run;

data grad;
  input zip_code __college_grad_;
  datalines;
19014 0.210
19021 0.180
19028 0.040
19035 0.070
19042 0.040
19049 0.310
19056 0.190
19063 0.350
19070 0.320
19077 0.230
19084 0.110
19091 0.140
19098 0.060
19105 0.280
19112 0.140
19119 0.300
19126 0.190
19133 0.130
19140 0.240
19147 0.290
19154 0.220
19161 0.140
19168 0.220
19175 0.080
19182 0.050
19189 0.160
19196 0.190
19203 0.170
19950 0.090
;
run;

*2&3 - Merge files together;
data grad;
  set grad;
  rename __college_grad_ = CollGrad zip_code=zip;
run;

proc contents data=income;
proc contents data=grad;
run;

proc sort data=income; by zip;
proc sort data=grad; by zip;
data match noinc nograd;
  merge income (in=a) grad (in=b); by zip;
  if a and b then output match;
  else if a then output nograd;
  else output noinc;

proc contents data=match;
proc contents data=noinc;
proc contents data=nograd;
run;


proc print data=noinc (obs=20);
proc print data=nograd (obs=20);
run;


*4a - Quartiles of Coll Grad;
proc univariate data=match;
  var CollGrad;
run;

*4b - CollGradGroup;
proc format;
  value collgradf 1='low' 2='med-low' 3='med-high' 4='high';
data match;
  set match;
  if collgrad > 0.19150 then CollGradGrp = 4;
  else if collgrad > 0.12375 then CollGradGrp = 3;
  else if collgrad > 0.084 then CollGradGrp = 2;
  else if collgrad > . then CollGradGrp = 1;
  label CollGradGrp="College Graduation Group";
  format CollGradGrp collgradf.;

proc contents data=match;
run;

*4c - Median Income Graph;
proc univariate data=match noprint;
  histogram median;
run;

*4d - mean of median by CollGradGrp;
proc means data=match mean;
  var median pop;
  class collgradgrp;
  output out=myout;
proc print data=myout;
  where _type_=1 and _stat_='MEAN';
run;

