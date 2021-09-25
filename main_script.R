source('functions.R')
source('model_interface.R')

library(data.table)

startTimeScript <- Sys.time()

loadProperties(propertiesPath = "./prop_titanic.properties")
#loadProperties(propertiesPath = "./prop_digit-recognizer.properties")
#loadProperties(propertiesPath = "./prop_tabular-playground-series-sep-2021.properties")

initializeLogger(PARAM_EXPERIMENT_NAME = PARAM_EXPERIMENT_NAME)

# the code
trainDT_source <- fread(file = PARAM_PATH_TRAIN, stringsAsFactors = T, verbose = F)
testDT_source <- fread(file = PARAM_PATH_TEST, stringsAsFactors = T, verbose = F)

# Feature engineering: add feature numNA
#addNumNAPerRow(aDT = trainDT_source)
#addNumNAPerRow(aDT = testDT_source)

# Feature engineering: fill NA with mean (per column)
#fillNAwithMean(aDT = trainDT_source)
#fillNAwithMean(aDT = testDT_source)

if(PARAM_IDENTIFIER %in% colnames(trainDT_source) == FALSE)
{
  trainDT_source[, (PARAM_IDENTIFIER) := 1:nrow(trainDT_source)]
  testDT_source[, (PARAM_IDENTIFIER) := 1:nrow(testDT_source)]
} 

print(str(trainDT_source))

# determine factor cols
indexFactorCols <- which(sapply(trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)],is.factor))

set.seed(PARAM_SEED)

for(i in seq_len(length(PARAM_MODEL_NAME_LIST)))
{
  startTimeModel <- Sys.time()
  
  PARAM_MODEL_NAME <<- PARAM_MODEL_NAME_LIST[[i]]
  class(PARAM_MODEL_NAME) <- append(PARAM_MODEL_NAME,class(PARAM_MODEL_NAME))
  
  
  preppedTrainData <- prepData(modelName = PARAM_MODEL_NAME,
                               aDT = trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)],
                               aLabel = as.numeric(unlist(trainDT_source[,.SD,.SDcols=c(PARAM_LABEL)])),
                               indicesCatCol = indexFactorCols
                               )
  
  trainedModel <- trainWithCV(modelName = PARAM_MODEL_NAME,
                              trainData = preppedTrainData,
                              indicesCatCol = indexFactorCols
                              )
  
  printCrossValResults(modelName = PARAM_MODEL_NAME,
                       aModel = trainedModel)
  
  numberOfRounds <- getBestIteration(modelName = PARAM_MODEL_NAME, 
                                     aModel = trainedModel)
  
  
  # -------- TRAIN ON FULL DATASET -------- #
  
  modelFullData <- trainFullData(modelName = PARAM_MODEL_NAME,
                                 trainData = preppedTrainData,
                                 indicesCatCol = indexFactorCols,
                                 numIter = numberOfRounds)
  
  # -------- PREDICT ON TESTSET -------- #
  prediction <- predictWithModel(modelName = PARAM_MODEL_NAME,
                                 aModel = modelFullData,
                                 predictionDT = testDT_source[,.SD,.SDcols=!c(PARAM_IDENTIFIER)],
                                 indicesCatCol = indexFactorCols
                                 )
  
  pred <- data.table()[, (PARAM_IDENTIFIER) := testDT_source[,.SD,.SDcols=c(PARAM_IDENTIFIER)]][, (PARAM_LABEL) := prediction]
  
  fwrite(x = pred, 
         file = paste0("./data_output/",PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME[1],"_",format(Sys.time(), "%Y%m%d_%H%M"),".csv"),
         append = F,
         quote = F,
         row.names = F)
  
  print(paste0("the end of model ", PARAM_MODEL_NAME[1]))
  print(Sys.time() - startTimeModel)
  gc()
}

print("the end of the script")
print(Sys.time() - startTimeScript)
sink()
