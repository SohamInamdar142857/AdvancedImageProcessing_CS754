#!/bin/bash 
#
#
# This file is provided under the terms of the 3-clausel BSD license. 
# Please see the file ScriptLicnese.txt for details. 
#
# 
# This script can be used to run a motion compensation for myocardial 
# perfusion series 
# 
# Requirements:  
#  * your preferred linux distribution (other POSIX-compatible systems 
#    might work as well) 
#  * the bash shell 
#  * installed MIA2 (current git version, tagged gigascience-submission or newer)
#       git clone git://git.code.sf.net/p/mia/mia2 


mglevel="3" 
LV_scale="2.0"
optimizer="nlopt:opt=ld-var1,xtola=0.001,ftolr=0.001,maxiter=300"
skip="2" 
SKIP=$skip 


cost2="image:cost=ssd"
ngfmult=1
divcurl=10000
c_rate=32



print_help() {
    echo $0 options 
    echo " --src   -s directory with original files "
    echo " --out   -o output directory "
    exit 0 
}

register() {
    dataset=$1
    slice=$2 


    #run the motion compensation 
    echo "mia-2dmyoperiodic-nonrigid -i $dataset/segment${slice}-dcm.set -o segment${slice}-reg.set  -O $optimizer   -l $mglevel -k 2    -f spline:rate=$c_rate,penalty=[divcurl:weight=$divcurl]   -1 image:weight=${ngfmult},cost=[ngf:eval=ds]    -V warning     --ref-idx "reference.txt"    -S image:cost=[ngf:eval=ds]    -2 "$cost2"  --max-candidates 60 " > command.txt 
    [ -e segment${slice}-reg.set ] || \
	/usr/bin/time -f "real %e user %U sys %S data %D maxmem %M" -o times.txt \
	mia-2dmyoperiodic-nonrigid -i $dataset/segment${slice}-dcm.set -o segment${slice}-reg.set  \
	    -O $optimizer \
	    -l $mglevel -k 2 \
	    -f spline:rate=$c_rate,penalty=[divcurl:weight=$divcurl] \
	    -1 image:weight=${ngfmult},cost=[ngf:eval=ds] \
	    -V message \
	    --ref-idx "reference.txt" \
	    -S image:cost=[ngf:eval=ds] \
	    -2 "$cost2" \
	    --max-candidates 60 \
        2>&1 | tee log-${slice}.txt 
    
    
    echo DATASET=${dataset} SCRIPTS=${SCRIPTS} SLICE=$slice make -f ${Makefile} allplots
    REFIDX=-1 DATASET=${dataset} SLICE=$slice make -f ${MAKEFILE} allplots 
    REFIDX=-1 DATASET=${dataset} SLICE=$slice make -f ${MAKEFILE} stats  

}

while [ -n "$1" ] ; do 

    case "$1" in 
	--src|-s) 
	src_dir="$2"
	shift
	;;

	--out|-o)
	out_root="$2"
	shift
	;;

	--optimizer|-O)
	optimizer="$2"
	shift
	;;

	-C) 
	c_rate="$2"
	shift
	;;

	-D) 
	divcurl="$2"
	shift
	;;

	-l) 
	mglevel="$2"
	shift
	;;


        -c)
        cost2="$2"
	shift
	;;

        -n)
        ngfmult="$2"
	shift
	;;


	*)
        print "Unknown option: $1"
	print_help
	exit 
	;;

    esac
    shift 
done 

if [ -d "$src_dir" ]; then 
    outdir="$out_root/mia-quasiperiodic-${divcurl}-${c_rate}-${optimizer}-${cost}-${ngfmult}"
    echo $outdir
    mkdir -p "$outdir"
    pushd $outdir
    for slice in  0 1 2; do 
	register $src_dir $slice
    done 
    cat mnse0.txt mnse1.txt mnse2.txt >mnse.txt
    unreg=$(R < $SCRIPTS/mean-singleclm.r --vanilla --slave --args mnse.txt 1 | sed -s "s/\[1\]//")
    reg=$(R < $SCRIPTS/mean-singleclm.r --vanilla --slave --args mnse.txt 2 | sed -s "s/\[1\]//")
    echo "mean normalized square error  " > mnse-stat.txt 
    echo "                mean   sigma    median    min    max " >> mnse-stat.txt 
    echo "unregistered $unreg" >> mnse-stat.txt 
    echo "registered   $reg" >> mnse-stat.txt 


    cat cc0.txt cc1.txt cc2.txt >cc.txt
    unreg=$(R < $SCRIPTS/mean-singleclm.r --vanilla --slave --args cc.txt 1 | sed -s "s/\[1\]//")
    reg=$(R < $SCRIPTS/mean-singleclm.r --vanilla --slave --args cc.txt 2 | sed -s "s/\[1\]//")
    echo "Pearsons correlation coefficient  " > cc-stat.txt 
    echo "                mean   sigma    median    min    max " >> cc-stat.txt 
    echo "unregistered $unreg" >> cc-stat.txt 
    echo "registered   $reg" >> cc-stat.txt 

    popd
fi
