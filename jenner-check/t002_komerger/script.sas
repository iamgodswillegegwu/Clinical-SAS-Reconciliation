/* Sample study files for this run (the original reads CSVs from /folders/myfolders/ko) */
filename aecsv "HZNP-KRY-202_AE.csv";
filename cmcsv "HZNP-KRY-202_CM.csv";
filename mhcsv "HZNP-KRY-202_MH.csv";
data _null_;
file aecsv;
put 'Subject,AETERM,AESTDT_RAW,AESTTM,AEONGO,AEENDT_RAW,AEENTM,AEOUT,AEACN,AEGRADE,AEREL,AESER';
put '2001,10019211,2021-01-05,08:30,N,2021-01-07,17:00,Recovered,None,1,Unrelated,N';
put '2002,10028813,2021-02-10,09:15,Y,2021-02-20,11:00,Ongoing,Dose reduced,2,Possible,N';
put '2003,10037844,2021-03-01,12:00,N,2021-03-12,10:30,Recovered,Drug withdrawn,3,Probable,Y';
file cmcsv;
put 'Subject,CMTERM,CMINDC,CMSTDT_RAW,CMONGO,CMENDT_RAW,CMDOSU,CMDOSE,CMFREQ,CMROUTE';
put '2001,20001,Headache,2021-01-05,N,2021-01-06,mg,500,BID,Oral';
put '2002,20002,Nausea,2021-02-10,Y,2021-02-12,mg,4,QD,Oral';
file mhcsv;
put 'Subject,MHTERM,MHSTDT_RAW,MHONGO,MHENDT_RAW,MHCTC';
put '2001,30001,2010-05-01,Y,2010-06-01,1';
put '2003,30002,2015-07-20,Y,2015-08-01,2';
run;

%macro one (a = , b = );
proc import 
datafile= "&a"
out= Work.&b
dbms=csv replace;
guessingrows= max;
run;
%mend one;

%one (a = HZNP-KRY-202_AE.csv, b = AE );
%one (a = HZNP-KRY-202_CM.csv, b = CM );
%one (a = HZNP-KRY-202_MH.csv, b = MH );


data CM1;
retain Subject Domain CMTERM CMINDC CMSTDT_RAW CMONGO CMENDT_RAW CMDOSU CMDOSE CMFREQ CMROUTE;
set work.CM;
Indication = '';
Administered_Dose_at_Each_Intake = .;
Reason_for_Medication = '';
Dose_Unit = '';
Frequency = '';
Domain = 'CM';
Route_of_Administration = '';
keep Subject Domain CMTERM CMINDC CMSTDT_RAW CMONGO CMENDT_RAW CMDOSU CMDOSE CMFREQ CMROUTE;
rename Subject = Patient_ID;
rename CMTERM  = Term;
rename CMINDC = Indication;
rename CMSTDT_RAW = Start_Date;
rename CMONGO = Continuing;
rename CMENDT_RAW = End_Date;
rename CMDOSU = Dose_Unit;
rename CMDOSE = Administered_Dose_at_Each_Intake;
rename CMFREQ = Frequency;
rename CMROUTE = Route_of_Administration;
run;

data AE1;
retain Subject Domain AETERM AESTDT_RAW AESTTM AEONGO AEENDT_RAW AEENTM AEOUT AEACN AEGRADE AEREL AESER;
set work.AE;
Indication = '';
Administered_Dose_at_Each_Intake = .;
Reason_for_Medication = '';
Dose_Unit = '';
Frequency = '';
Domain = 'AE';
Route_of_Administration = '';
keep Subject Domain AETERM AESTDT_RAW AESTTM AEONGO AEENDT_RAW AEENTM AEOUT AEACN AEGRADE AEREL AESER;
set work.AE;
format AETERM best12. ;
rename Subject = Patient_ID;
rename AETERM = Term;
rename AESTDT_RAW = Start_Date;
rename AESTTM = Start_Time;
rename AEONGO = Continuing;
rename AEENDT_RAW = End_Date;
rename AEENTM = End_Time;
rename AEOUT = Outcome;
rename AEACN = AE_Action_Taken;
rename AEGRADE = Grade;
rename AEREL = Relation_to_Study_Treat;
rename AESER = Serious;
run;

data MH1;
retain Subject Domain MHTERM MHSTDT_RAW MHONGO MHENDT_RAW MHCTC;
set work.MH;
Indication = '';
Administered_Dose_at_Each_Intake = .;
Dose_Unit = '';
Frequency = '';
Reason_for_Medication = '';
Route_of_Administration = '';
Domain = 'MH';
keep Subject Domain MHTERM MHSTDT_RAW MHONGO MHENDT_RAW MHCTC;
set work.MH;
format CMROUTE best12. ;
rename Subject = Patient_ID;
rename MHTERM = Term;
rename MHSTDT_RAW = Start_Date;
rename MHONGO = Continuing;
rename MHENDT_RAW = End_Date;
rename MHCTC = Grade;
run;

data COMPLETE;
merge work.AE1 work.CM1 work.MH1;
by Domain;

proc sort data=work.complete out=work._comp_;
by Patient_ID;

proc export 
  data=work._COMP_
  dbms=xlsx 
  outfile="HZNP-KRY-202_AE_CM_MH.xlsx" 
  replace;
run;