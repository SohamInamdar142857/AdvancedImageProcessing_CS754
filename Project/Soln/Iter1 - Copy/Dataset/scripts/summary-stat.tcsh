#!/bin/tcsh
#
# This file is provided under the terms of the 3-clausel BSD license. 
# Please see the file ScriptLicnese.txt for details. 
#
# This file is sues to collect the stats for CC and MNSE from the subdirectories 
# parameters: 
#  1:     Study type: Rest|Stress|Study (Study = Rest+Stress)   
#  2:     if given, ignore slices for which at leas one CC value is 0.0
#

if ( "x${2}" != "x" ) then 
    set sets="${1}-ign"
    set ign="true"
else 
    set sets="${1}-all"
    set ign="false"
endif 

rm cc-${sets}-*.txt
foreach f ( `find . -name "cc[0-2].txt" | grep $1` )
    if ( "x$ign" == "xtrue"  ) then 
	grep "0\.0000" $f || cat $f >> cc-${sets}-$f:h:t.txt
    else 
	cat $f >> cc-${sets}-$f:h:t.txt
    endif 
end 

echo "                mean   sigma    median    min    max " >> cc-${sets}-stat.txt 
foreach f ( `ls cc-${sets}-mia-*.txt `) 
     echo "eval unreg $f"
     set unreg=`R < $SCRIPTS/mean-singleclm.r --vanilla --slave --args $f 1 | sed -s "s/\[1\]//"`
     echo "eval reg"
     set reg=`R < $SCRIPTS/mean-singleclm.r --vanilla --slave --args $f 2 | sed -s "s/\[1\]//"` 
     echo "$unreg unregistered $f" >> cc-stat.txt.tmp
     echo "$reg registered $f" >> cc-stat.txt.tmp 
end 

sort -gu cc-stat.txt.tmp > cc-${sets}-stat.txt
awk -f $SCRIPTS/stats-to-table.awk cc-${sets}-stat.txt >cc-${sets}-stat-awked.txt
rm cc-stat.txt.tmp


rm mnse-${sets}-*.txt
foreach f ( `find . -name "mnse[0-2].txt" | grep $1` )
    if ( "x$ign" == "xtrue"  ) then 
	grep "[1-9][0-9]\." $f || cat $f >> mnse-${sets}-$f:h:t.txt
    else 
	cat $f >> mnse-${sets}-$f:h:t.txt
    endif 
end 

echo "                mean   sigma    median    min    max " >> mnse-${sets}-stat.txt 
foreach f ( `ls mnse-${sets}-mia-*.txt `) 
     echo "eval unreg $f"
     set unreg=`R < $SCRIPTS/mean-singleclm.r --vanilla --slave --args $f 1 | sed -s "s/\[1\]//"`
     echo "eval reg"
     set reg=`R < $SCRIPTS/mean-singleclm.r --vanilla --slave --args $f 2 | sed -s "s/\[1\]//"` 
     echo "$unreg unregistered $f" >> mnse-stat.txt.tmp
     echo "$reg registered $f" >> mnse-stat.txt.tmp 
end 

sort -gu mnse-stat.txt.tmp > mnse-${sets}-stat.txt
awk -f $SCRIPTS/stats-to-table.awk mnse-${sets}-stat.txt >mnse-${sets}-stat-awked.txt
rm mnse-stat.txt.tmp
