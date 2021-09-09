
loadProperties <- function(propertiesPath)
{
  library(data.table)
  propDT <- fread(file = propertiesPath, sep = "=", header = F)
  propNamedList <- setNames(as.list(propDT$V2), propDT$V1)
  print(propNamedList)
  list2env(x = propNamedList, envir = .GlobalEnv)
}

fillNAwithMean <- function(aDT)
{
  colNamesNumeric <- names(which(sapply(aDT,is.numeric)))
  
  aDT[, (colNamesNumeric) := lapply(colNamesNumeric, function(x)
  {
    x <- get(x)
    x[is.na(x)] <- mean(x, na.rm = T)
    x
  }
  )]
  
  aDT
}

addNumNAPerRow <- function(aDT)
{
  aDT[, numNA := sum(is.na(.SD)), by = 1:nrow(aDT)]
}