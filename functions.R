
loadProperties <- function(propertiesPath)
{
  library(data.table)
  propDT <- fread(file = propertiesPath, sep = "=", header = F)
  propNamedList <- setNames(as.list(propDT$V2), propDT$V1)
  print(propNamedList)
  list2env(x = propNamedList, envir = .GlobalEnv)
}

initializeLogger <- function(PARAM_EXPERIMENT_NAME, PARAM_MODEL_NAME)
{
  sink(file = paste0("./logs/",PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"),".log"),
       append = F, 
       type = "output",
       split = T)
  sink(stdout(), 
       type = "message",
       #split = T
       )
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