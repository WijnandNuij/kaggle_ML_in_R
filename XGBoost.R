# libraries
library(data.table)
library(xgboost)     # https://xgboost.readthedocs.io/en/latest/parameter.html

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

# split train & test
rowsTrainData <- round(nrow(trainDT_source) * as.numeric(PARAM_PERCENTAGE_TRAIN), digits=0)
trainDT <- trainDT_source[1:rowsTrainData,]
testDT <- trainDT_source[(rowsTrainData+1):nrow(trainDT_source),]

xgbTrainData <- xgb.DMatrix(data = data.matrix(trainDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                            label = as.numeric(unlist(trainDT[,.SD,.SDcols=c(PARAM_LABEL)])))
xgbTestData <- xgb.DMatrix(data = data.matrix(testDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                           label = as.numeric(unlist(testDT[,.SD,.SDcols=c(PARAM_LABEL)])))

xgBoostModel <- xgb.train(data = xgbTrainData,
                          param = list(objective = "binary:logistic",
                                       eval_metric = "auc"),
                          watchlist = list(train = xgbTrainData,
                                           test = xgbTestData),
                          nrounds = 50000,
                          early_stopping_rounds = 100
                          )


# -------- TRAIN ON FULL DATASET -------- #

numberOfRounds <- xgBoostModel$best_iteration

xgbTrainDataFull <- xgb.DMatrix(data = data.matrix(trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                                label = as.numeric(unlist(trainDT_source[,.SD,.SDcols=c(PARAM_LABEL)])))

xgBoostModelFull <- xgb.train(data = xgbTrainDataFull,
                              param = list(objective = "binary:logistic",
                                           eval_metric = "auc"),
                              nrounds = numberOfRounds
                              )


# -------- PREDICT ON TESTSET -------- #

xgbTestFullData <- xgb.DMatrix(data = data.matrix(testDT_source[,.SD,.SDcols=!c(PARAM_IDENTIFIER)]))

prediction <- predict(object = xgBoostModelFull, 
                      xgbTestFullData)

pred <- data.table()[, (PARAM_IDENTIFIER) := testDT_source[,.SD,.SDcols=c(PARAM_IDENTIFIER)]][, (PARAM_LABEL) := prediction]

fwrite(x = pred, 
       file = paste0("./data_output/",PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"),".csv"),
       append = F,
       quote = F,
       row.names = F)

gc()
sink()

# -------- THE END -------- #

