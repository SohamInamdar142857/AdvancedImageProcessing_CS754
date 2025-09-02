#!/bin/bash
#
# This file is provided under the terms of the 3-clausel BSD license. 
# Please see the file ScriptLicnese.txt for details. 
#
#  This script runs a series of registrations on the provided perfusion data sets
#  by employing ICA-SP with segmenting an ROI around the left heart ventricle if possible.  
#
# The script must be started from  the root directory of the annotaed data. 
# The results will be written into the given output directory 
#
# An analyis of the registration results based on the correlation and the 
# normalised mean square error of the annotated section of the myocardium is 
# provided in the files $output/cc-stat.txt and $output/nmse-stat.txt 



export SCRIPTS=$(pwd)/scripts
export PATH=$PATH:$SCRIPTS
export MAKEFILE=$(pwd)/scripts/Makefile

export ROOT=$(pwd)
REGICA=register-ica-mia-nr-parallel-freq.sh
REGQUASIP=register-quasiperiodic-mia.sh


series="Stress Rest"
output=output-compensation 


#
# run the combined statistics 
# 
pushd $output 
rm *.txt 
summary-stat.tcsh Rest
summary-stat.tcsh Study ign 
summary-stat.tcsh Stress ign 
summary-stat.tcsh Study 
summary-stat.tcsh Stress

for run in Study Rest Stress; do 
    for measure in cc mnse; do 
	cat ${measure}-${run}-ign-stat.txt ${measure}-${run}-all-stat.txt | sort -gu >${measure}-${run}-summery.txt 
	awk -f $SCRIPTS/stats-to-table.awk ${measure}-${run}-summery.txt >awked-${measure}-${run}-summery.txt
    done
done 

popd 
