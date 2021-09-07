# parameters
PARAM_PATH_TRAIN <- "./data_input/train.csv"
PARAM_PATH_TEST <- "./data_input/test.csv"
PARAM_SEED <- 1234
PARAM_PERCENTAGE_TRAIN <- 0.8
PARAM_LABEL <- "claim"
PARAM_IDENTIFIER <- "id"
PARAM_MODEL_NAME <- "LightGBM"

# libraries
library(data.table)
library(lightgbm)       # https://lightgbm.readthedocs.io/en/latest/Parameters.html

# the code
trainDT_source <- fread(file = PARAM_PATH_TRAIN, verbose = F)
testDT_source <- fread(file = PARAM_PATH_TEST, verbose = F)

# -------- TRAIN & TEST -------- #
set.seed(PARAM_SEED)
 
# split train & test
rowsTrainData <- round(nrow(trainDT_source) * PARAM_PERCENTAGE_TRAIN, digits=0)
trainDT <- trainDT_source[1:rowsTrainData,]
testDT <- trainDT_source[(rowsTrainData+1):nrow(trainDT_source),]

trainGbmDataset <- lgb.Dataset(data = as.matrix(trainDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                               label = as.numeric(unlist(trainDT[,.SD,.SDcols=c(PARAM_LABEL)]))
                               )

testGbmDataset <- lgb.Dataset(data = as.matrix(testDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                              label = as.numeric(unlist(testDT[,.SD,.SDcols=c(PARAM_LABEL)]))
                              )

gbmModel <- lgb.train(data = trainGbmDataset,
                      obj = "binary",
                      params = list(metric = "auc"),
                      valids = list(test = testGbmDataset),
                      nrounds = 5000,
                      early_stopping_rounds = 100,
                      verbose = 1)

gc()

# -------- TRAIN ON FULL DATASET -------- #


numberOfRounds <- gbmModel$best_iter

trainFullGbmDataset <- lgb.Dataset(data = as.matrix(trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                                   label = as.numeric(unlist(trainDT_source[,.SD,.SDcols=c(PARAM_LABEL)])))

gbmModelFull <- lgb.train(data = trainGbmDataset,
                          obj = "binary",
                          params = list(metric = "auc"),
                          nrounds = gbmModel$best_iter,
                          verbose = 1)
gc()



# -------- PREDICT ON TESTSET -------- #

prediction <- predict(object = gbmModelFull, 
                      data = as.matrix(testDT_source[,.SD,.SDcols=!c(PARAM_IDENTIFIER)]))

pred <- data.table()[, (PARAM_IDENTIFIER) := testDT_source[,.SD,.SDcols=c(PARAM_IDENTIFIER)]][, (PARAM_LABEL) := prediction]

fwrite(x = pred, 
       file = paste0("./data_output/",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"),".csv"),
       append = F,
       quote = F,
       row.names = F)


# -------- THE END -------- #
