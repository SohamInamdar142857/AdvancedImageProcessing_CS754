#
# This file is provided under the terms of the 3-clausel BSD license. 
# Please see the file ScriptLicnese.txt for details. 
#

.PHONY: allplots stats 
.SUFFIXES:  .pdf .fig 

MNSEPROGRAM=$(SCRIPTS)/mnse.r 
CCPROGRAM=$(SCRIPTS)/cc.r 

allplots: section$(SLICE)01.pdf section$(SLICE)02.pdf section$(SLICE)03.pdf section$(SLICE)04.pdf \
	section$(SLICE)05.pdf section$(SLICE)06.pdf section$(SLICE)07.pdf section$(SLICE)08.pdf \
	section$(SLICE)09.pdf section$(SLICE)10.pdf section$(SLICE)11.pdf section$(SLICE)12.pdf

stats:mnse$(SLICE).txt cc$(SLICE).txt

section$(SLICE)01.fig section$(SLICE)02.fig section$(SLICE)03.fig section$(SLICE)04.fig \
	section$(SLICE)05.fig section$(SLICE)06.fig section$(SLICE)07.fig section$(SLICE)08.fig \
	section$(SLICE)09.fig section$(SLICE)10.fig section$(SLICE)11.fig section$(SLICE)12.fig: stamp-fig$(SLICE)


stamp-fig$(SLICE): curves$(SLICE).plot curves$(SLICE).txt 
	gnuplot curves$(SLICE).plot
	touch stamp-fig$(SLICE)


curves$(SLICE).plot:
	    sed -e "s/\@slice\@/$(SLICE)/" $(SCRIPTS)/curves.plot.in  >curves$(SLICE).plot

cc$(SLICE).txt:curves$(SLICE).txt
	R < $(CCPROGRAM) --vanilla --slave --args $< 12 | sed -s "s/\[1\]//" >$@

mnse$(SLICE).txt:curves$(SLICE).txt
	R < $(MNSEPROGRAM) --vanilla --slave --args $< 12 | sed -s "s/\[1\]//" >$@

curves$(SLICE).txt: segment$(SLICE)-reg.set 
	echo $(DATASET)
	mia-2dsegseriesstats -r $(REFIDX) -c $@ \
	-v var$(SLICE).txt -n 12 -g $< -o $(DATASET)/segment$(SLICE)-dcm.set

.fig.pdf: 
	fig2dev -L pdf $< $@
