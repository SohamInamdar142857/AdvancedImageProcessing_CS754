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



id="1 2 3 4 5 7 8 9 10"
series="Stress Rest"
output=output-compensation 

#
# run the ICA-SP tests 
#
prepare_test_ica() {
   passes=5
   opts="nlopt:opt=ld-var1,xtola=0.001,ftolr=0.001,maxiter=300"
   for opt in $opts; do 
       for c_rate in 16 ; do 
	   for c_rate_divide in 2; do 
	       for divcurl in 10; do 
		   for divcurl_divide in 2; do 
		       for d in $id; do 
                           for s in $series; do 
                               indir="$ROOT/Study${d}_${s}"
			       outdir="$output/Study${d}_${s}"
			       mkdir -p $outdir >/dev/null
			       echo " -s $indir -o $outdir -C $c_rate -c $c_rate_divide -D $divcurl -d $divcurl_divide -O $opt -P $passes %"
                           done
		       done 
		   done 
	       done 
	   done 
       done 
   done
}

prepare_test_ica | xargs --delimiter % -n 1 -P 1 ./run-registration.sh $REGICA

#
# run QUASI-P tests  
#
prepare_test_quasip() {
    optimizer="gsl:opt=gd,step=0.01"
    for opt in $optimizer; do 
        for levels in 3; do 
            for ngfscale in 1; do 
	        for divcurl in .01; do 
	            for c_rate in 5; do 
			for cost in "image:cost=ssd" ;  do 
		            for d in $id; do 
                                for s in $series; do 
                                    indir="$ROOT/Study${d}_${s}"
			            outdir="$output/Study${d}_${s}"
			            mkdir -p $outdir >/dev/null
                                    
				    echo "-O $opt -l $levels -n $ngfscale -D $divcurl -C $c_rate -s $indir -o $outdir -c $cost %"
                                done 
			    done 
			done 
		    done 
		done 
	    done 
	done 
    done
}

prepare_test_quasip | xargs --delimiter % -n 1 -P 6 ./run-registration.sh $REGQUASIP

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
