#
# This file is provided under the terms of the 3-clausel BSD license. 
# Please see the file ScriptLicense.txt for details. 
#

args <- commandArgs(TRUE)

values <- read.table(args[1], header=FALSE) 
c <- as.integer(args[2])
s = values[,c]

quality <- c( mean(s), sqrt(var(s)), median(s), min(s), max(s) )
quality


