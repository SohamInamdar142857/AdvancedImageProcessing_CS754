#!/bin/bash 

files=$(find . -name "data[0-9]*.dcm")

for f in $files; do 
    if [ ! -f $f.bak ] ; then 
	echo $f 
    
	dcmodify -gin -gse -gst \
            -ma "(0008,1155)=9.9.99.9.9999.9.9.99.99999.9999999999999999999999999" \
	    -m "(0020,0052)=9.9.9.9.9.9.9999.999.9.9.999999999999999999999999999999999999999" \
	    $f 
    fi 
done 



