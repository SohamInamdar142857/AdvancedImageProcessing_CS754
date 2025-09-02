#!/bin/bash 
#
# convert all png-linking segmentation sets to sets linking to the 
# dicom files 

files=$(find . -name "*-png.set") 

for f in $files; do 
    out=$(echo $f | sed -e "s/png/dcm/")
    sed -e "s/png/dcm/" $f > $out
done 
