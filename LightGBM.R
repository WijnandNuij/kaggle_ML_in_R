# libraries
library(data.table)
library(lightgbm)       # https://lightgbm.readthedocs.io/en/latest/Parameters.html

# parameters
source('functions.R')
loadProperties(propertiesPath = "./Kaggle_Tab_sep2021.properties")
#loadProperties(propertiesPath = "./Kaggle_Titanic.properties")

# log file
sink(file = paste0("./logs/",PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"),".log"),
     append = F, 
     type = "output",
     split = T)
sink(stdout(), type = "message")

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

# determine factor cols
indexFactorCols <- which(sapply(trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)],is.factor))

# split train & test
rowsTrainData <- round(nrow(trainDT_source) * as.numeric(PARAM_PERCENTAGE_TRAIN), digits=0)
trainDT <- trainDT_source[1:rowsTrainData,]
testDT <- trainDT_source[(rowsTrainData+1):nrow(trainDT_source),]

trainGbmDataset <- lgb.Dataset(data = data.matrix(trainDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                               label = as.numeric(unlist(trainDT[,.SD,.SDcols=c(PARAM_LABEL)])),
                               categorical_feature = indexFactorCols
                               )

testGbmDataset <- lgb.Dataset(data = data.matrix(testDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                              label = as.numeric(unlist(testDT[,.SD,.SDcols=c(PARAM_LABEL)])),
                              categorical_feature = indexFactorCols
                              )

gbmModel <- lgb.train(data = trainGbmDataset,
                      obj = "binary",
                      params = list(metric = "auc"),
                      valids = list(test = testGbmDataset),
                      nrounds = 50000,
                      early_stopping_rounds = 100,
                      categorical_feature = indexFactorCols,
                      verbose = 1)

gc()

print(paste0("AUC score (train): ",gbmModel$best_score))
print(paste0("AUC score (valids): ",gbmModel$eval_valid()[[1]]$value))
print(paste0("Best iteration: ",gbmModel$best_iter))

# -------- TRAIN ON FULL DATASET -------- #


numberOfRounds <- gbmModel$best_iter

trainFullGbmDataset <- lgb.Dataset(data = data.matrix(trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                                   label = as.numeric(unlist(trainDT_source[,.SD,.SDcols=c(PARAM_LABEL)])),
                                   categorical_feature = indexFactorCols
                                   )

gbmModelFull <- lgb.train(data = trainFullGbmDataset,
                          obj = "binary",
                          params = list(metric = "auc"),
                          nrounds = numberOfRounds,
                          categorical_feature = indexFactorCols,
                          verbose = 1)



# -------- PREDICT ON TESTSET -------- #

prediction <- predict(object = gbmModelFull, 
                      data = data.matrix(testDT_source[,.SD,.SDcols=!c(PARAM_IDENTIFIER)]))

pred <- data.table()[, (PARAM_IDENTIFIER) := testDT_source[,.SD,.SDcols=c(PARAM_IDENTIFIER)]][, (PARAM_LABEL) := prediction]

fwrite(x = pred, 
       file = paste0("./data_output/",PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"),".csv"),
       append = F,
       quote = F,
       row.names = F)

gc()
sink()

# -------- THE END -------- #
