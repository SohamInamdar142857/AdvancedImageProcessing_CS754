#
# This file is provided under the terms of the 3-clausel BSD license. 
# Please see the file ScriptLicnese.txt for details. 
#
#
#
# this program evaluates the cross-correlation
#

evaluateCC <- function (val, i) {
  org <- 0.0 
  reg <- 0.0 
  org <- tryCatch(cor(val[3*i - 2], val[3*i]), warning=function(e) {org <- 0.0})
  reg <- tryCatch(cor(val[3*i - 1], val[3*i]), warning=function(e) {reg <- 0.0})
  result <- c(org, reg)
  result 
}

args <- commandArgs(TRUE)
values <- read.table(args[1], header=FALSE)
rows <- as.integer(args[2])

table <- matrix(, rows, 2)

for ( i in 1:rows )  {
  table[i,] <- evaluateCC(values,i)
}

for ( i in 1:rows )  {
  print(table[i,])
}




