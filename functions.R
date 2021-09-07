
loadProperties <- function(propertiesPath)
{
  library(data.table)
  propDT <- fread(file = propertiesPath, sep = "=", header = F)
  propNamedList <- setNames(as.list(propDT$V2), propDT$V1)
  list2env(x = propNamedList, envir = .GlobalEnv)
}
