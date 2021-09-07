# parameters
PARAM_PATH_TRAIN <- "./data_input/train.csv"
PARAM_PATH_TEST <- "./data_input/test.csv"
PARAM_SEED <- 1234
PARAM_PERCENTAGE_TRAIN <- 0.8
PARAM_LABEL <- "claim"
PARAM_IDENTIFIER <- "id"
PARAM_MODEL_NAME <- "XGBoost"

# libraries
library(data.table)
library(xgboost)     # https://xgboost.readthedocs.io/en/latest/parameter.html

# the code
trainDT_source <- fread(file = PARAM_PATH_TRAIN, verbose = F)
testDT_source <- fread(file = PARAM_PATH_TEST, verbose = F)

# -------- TRAIN & TEST -------- #
set.seed(PARAM_SEED)

# split train & test
rowsTrainData <- round(nrow(trainDT_source) * PARAM_PERCENTAGE_TRAIN, digits=0)
trainDT <- trainDT_source[1:rowsTrainData,]
testDT <- trainDT_source[(rowsTrainData+1):nrow(trainDT_source),]

xgbTrainData <- xgb.DMatrix(data = as.matrix(trainDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                            label = as.numeric(unlist(trainDT[,.SD,.SDcols=c(PARAM_LABEL)])))
xgbTestData <- xgb.DMatrix(data = as.matrix(testDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                           label = as.numeric(unlist(testDT[,.SD,.SDcols=c(PARAM_LABEL)])))

xgBoostModel <- xgb.train(data = xgbTrainData,
                          param = list(objective = "binary:logistic",
                                       eval_metric = "auc"),
                          watchlist = list(train = xgbTrainData,
                                           test = xgbTestData),
                          early_stopping_rounds = 100,
                          nrounds = 3
                          )


# -------- TRAIN ON FULL DATASET -------- #

numberOfRounds <- xgBoostModel$best_iteration

xgbTrainDataFull <- xgb.DMatrix(data = as.matrix(trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                                label = as.numeric(unlist(trainDT_source[,.SD,.SDcols=c(PARAM_LABEL)])))

xgBoostModelFull <- xgb.train(data = xgbTrainDataFull,
                              param = list(objective = "binary:logistic",
                                           eval_metric = "auc"),
                              nrounds = numberOfRounds
                              )


# -------- PREDICT ON TESTSET -------- #

xgbTestFullData <- xgb.DMatrix(data = as.matrix(testDT_source[,.SD,.SDcols=!c(PARAM_IDENTIFIER)]))

prediction <- predict(object = xgBoostModelFull, 
                      xgbTestFullData)

pred <- data.table()[, (PARAM_IDENTIFIER) := testDT_source[,.SD,.SDcols=c(PARAM_IDENTIFIER)]][, (PARAM_LABEL) := prediction]

fwrite(x = pred, 
       file = paste0("./data_output/",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"),".csv"),
       append = F,
       quote = F,
       row.names = F)


# -------- THE END -------- #

