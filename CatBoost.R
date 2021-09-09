# libraries
library(data.table)
library(catboost)     # https://catboost.ai/docs/concepts/r-reference_catboost-train.html

# parameters
source('functions.R')
#loadProperties(propertiesPath = "./Kaggle_Tab_sep2021.properties")
loadProperties(propertiesPath = "./Kaggle_Titanic.properties")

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

# -------- TRAIN & TEST -------- #
set.seed(as.numeric(PARAM_SEED))

# determine factor cols
indexFactorCols <- which(sapply(trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)],is.factor))

# split train & test
rowsTrainData <- round(nrow(trainDT_source) * as.numeric(PARAM_PERCENTAGE_TRAIN), digits=0)
trainDT <- trainDT_source[1:rowsTrainData,]
testDT <- trainDT_source[(rowsTrainData+1):nrow(trainDT_source),]

train_pool <- catboost.load_pool(data = data.matrix(trainDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                                 label = as.numeric(unlist(trainDT[,.SD,.SDcols=c(PARAM_LABEL)])),
                                 cat_features = indexFactorCols-1
                                 )
test_pool <- catboost.load_pool(data = data.matrix(testDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                                label = as.numeric(unlist(testDT[,.SD,.SDcols=c(PARAM_LABEL)])),
                                cat_features = indexFactorCols-1
                                )

catBoostModel <- catboost.train(learn_pool = train_pool,
                                test_pool = test_pool,
                                params = list(iterations = 100000,
                                              early_stopping_rounds = 100,
                                              loss_function = 'Logloss', #optimization
                                              custom_loss = c('Logloss', 'AUC'), # printing only 
                                              use_best_model = T,
                                              random_seed = as.numeric(PARAM_SEED)
                                              )
                                )

gc()
#catboost.eval_metrics(model = catBoostModel, pool = test_pool, metrics = list("AUC"))


# -------- TRAIN ON FULL DATASET -------- #

numberOfRounds <- catBoostModel$tree_count

trainFull_pool <- catboost.load_pool(data = data.matrix(trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                                     label = as.numeric(unlist(trainDT_source[,.SD,.SDcols=c(PARAM_LABEL)])),
                                     cat_features = indexFactorCols-1
                                     )

catBoostModelFull <- catboost.train(learn_pool = trainFull_pool,
                                    params = list(iterations = numberOfRounds,
                                                  loss_function = 'Logloss', #optimization
                                                  random_seed = as.numeric(PARAM_SEED)
                                                  )
                                    ) 



# -------- PREDICT ON TESTSET -------- #

testFull_pool <- catboost.load_pool(data = data.matrix(testDT_source[,.SD,.SDcols=!c(PARAM_IDENTIFIER)]),
                                    cat_features = indexFactorCols-1)

prediction <- catboost.predict(model = catBoostModelFull,
                               pool = testFull_pool,
                               prediction_type = "Probability")

pred <- data.table()[, (PARAM_IDENTIFIER) := testDT_source[,.SD,.SDcols=c(PARAM_IDENTIFIER)]][, (PARAM_LABEL) := prediction]

fwrite(x = pred, 
       file = paste0("./data_output/",PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"),".csv"),
       append = F,
       quote = F,
       row.names = F)

gc()
sink()

# -------- THE END -------- #
