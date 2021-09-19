source('functions.R')
source('model_interface.R')

library(data.table)

startTime <- Sys.time()

#loadProperties(propertiesPath = "./prop_TPS_sep2021.properties")
loadProperties(propertiesPath = "./prop_Titanic.properties")

initializeLogger(PARAM_EXPERIMENT_NAME = PARAM_EXPERIMENT_NAME, PARAM_MODEL_NAME = PARAM_MODEL_NAME)

# the code
trainDT_source <- fread(file = PARAM_PATH_TRAIN, stringsAsFactors = T, verbose = F)
testDT_source <- fread(file = PARAM_PATH_TEST, stringsAsFactors = T, verbose = F)

# Feature engineering: add feature numNA
addNumNAPerRow(aDT = trainDT_source)
addNumNAPerRow(aDT = testDT_source)

# Feature engineering: fill NA with mean (per column)
fillNAwithMean(aDT = trainDT_source)
fillNAwithMean(aDT = testDT_source)

print(str(trainDT_source))
print(str(testDT_source))

# -------- TRAIN & TEST -------- #
set.seed(PARAM_SEED)
class(PARAM_MODEL_NAME) <- append(PARAM_MODEL_NAME,class(PARAM_MODEL_NAME))

# determine factor cols
indexFactorCols <- which(sapply(trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)],is.factor))

preppedData <- prepData(modelName = PARAM_MODEL_NAME,
                        aDT = trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)],
                        aLabel = as.numeric(unlist(trainDT_source[,.SD,.SDcols=c(PARAM_LABEL)])),
                        indicesCatCol = indexFactorCols
                        )

trainedModel <- trainWithCV(modelName = PARAM_MODEL_NAME,
                      trainData = preppedData,
                      indicesCatCol = indexFactorCols,
                      numFolds = 2)

numberOfRounds <- getBestIteration(modelName = PARAM_MODEL_NAME, 
                                   aModel = trainedModel)


# -------- TRAIN ON FULL DATASET -------- #

modelFullData <- trainFullData(modelName = PARAM_MODEL_NAME,
                               trainData = preppedData,
                               indicesCatCol = indexFactorCols,
                               numIter = numberOfRounds)

# -------- PREDICT ON TESTSET -------- #

prediction <- predictWithModel(modelName = PARAM_MODEL_NAME,
                               aModel = modelFullData,
                               predictionDT = testDT_source[,.SD,.SDcols=!c(PARAM_IDENTIFIER)]
                               )

pred <- data.table()[, (PARAM_IDENTIFIER) := testDT_source[,.SD,.SDcols=c(PARAM_IDENTIFIER)]][, (PARAM_LABEL) := prediction]

fwrite(x = pred, 
       file = paste0("./data_output/",PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"),".csv"),
       append = F,
       quote = F,
       row.names = F)

gc()
print(Sys.time() - startTime)
print("the end")
sink()

