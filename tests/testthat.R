library(testthat)
library(BioSIM.API)

if (!require(httr2)) 
{
  install.packages("httr2")
  library(httr2)
}

if (!require(jsonlite)) 
{
  install.packages("jsonlite")
  library(jsonlite)
}



test_check("BioSIM.API")

#test_dir("E:/BioSIM_API/tests/testthat/")