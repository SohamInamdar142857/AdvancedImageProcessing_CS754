#!/bin/bash
#
# This file is provided under the terms of the 3-clausel BSD license. 
# Please see the file ScriptLicnese.txt for details. 
#
#  This script runs a series of registrations on the provided perfusion data sets
#  by employing QUASI-P
#
# The script must be started from  the root directory of the annotaed data. 
# The results will be written into the given output directory 
#
# An analyis of the registration results based on the correlation and the 
# normalised mean square error of the annotated section of the myocardium is 
# provided in the files $output/cc-stat.txt and $output/nmse-stat.txt 
#

export SCRIPTS=$(pwd)/scripts
export PATH=$PATH:$SCRIPTS
export MAKEFILE=$(pwd)/scripts/Makefile
export ROOT=$(pwd)


REGPER=register-quasiperiodic-mia.sh

id="1 2 3 4 5 7 8 9 10"
series="Stress Rest"

optimizer="gsl:opt=gd,step=0.01"
output=$ROOT/output-quasiperiodic-mia
mkdir -p $output 

prepare() {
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

prepare | xargs --delimiter % -n 1 -P 6 ./run-registration.sh $REGPER

pushd $output 
summary-stat.tcsh
popd 
