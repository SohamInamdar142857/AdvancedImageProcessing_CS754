#
# This file is provided under the terms of the 3-clausel BSD license. 
# Please see the file ScriptLicnese.txt for details. 
#

analyseColumn <- function (values, i) {
  morg <- mean(values[,3*i - 2])
  mreg <- mean(values[,3*i - 1])
  mseg <- mean(values[,3*i])


  org <- values[,3*i - 2] - values[,3*i]
  o <- sqrt(org * org) / abs(morg * mseg)
  
  reg <- values[,3*i - 1] - values[,3*i]
  r <- sqrt(reg * reg) / abs(mreg * mseg)

  result <- c(mean(o), mean(r))
  result 
}

args <- commandArgs(TRUE)
values <- read.table(args[1], header=FALSE)
sections <- as.integer(args[2])


table <- matrix(,sections,2)
for ( i in 1:sections )  {
  table[i,] <- analyseColumn(values,i)
  print(table[i,])
}





