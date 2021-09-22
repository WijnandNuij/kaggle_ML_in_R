
loadProperties <- function(propertiesPath)
{
  library(data.table)
  propDT <- fread(file = propertiesPath, sep = "=", header = F)
  propNamedList <- setNames(as.list(propDT$V2), propDT$V1)
  
  propNamedList$PARAM_MODEL_NAME_LIST <- as.list(strsplit(x = propNamedList$PARAM_MODEL_NAME_LIST, split = ",")[[1]])
  propNamedList$PARAM_PERCENTAGE_TRAIN <- as.numeric(propNamedList$PARAM_PERCENTAGE_TRAIN)
  propNamedList$PARAM_PREDICT_PROBABILITY <- as.logical(propNamedList$PARAM_PREDICT_PROBABILITY)
  propNamedList$PARAM_LABEL_MULTICLASS <- as.logical(propNamedList$PARAM_LABEL_MULTICLASS)
  propNamedList$PARAM_MAX_ITERATIONS <- as.integer(propNamedList$PARAM_MAX_ITERATIONS)
  propNamedList$PARAM_EARLY_STOP <- as.integer(propNamedList$PARAM_EARLY_STOP)
  
  print(propNamedList)
  list2env(x = propNamedList, envir = .GlobalEnv)
}

initializeLogger <- function(PARAM_EXPERIMENT_NAME)
{
  logFile <- file(description = paste0("./logs/",PARAM_EXPERIMENT_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"),".log"),
                  open = "wt")
  sink(logFile,
       append = F, 
       type = "output",
       split = T)
  sink(logFile, 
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