# parameters
PARAM_PATH_TRAIN <- "./data_input/train.csv"
PARAM_PATH_TEST <- "./data_input/test.csv"
PARAM_SEED <- 1234
PARAM_PERCENTAGE_TRAIN <- 0.8
PARAM_LABEL <- "claim"
PARAM_IDENTIFIER <- "id"
PARAM_MODEL_NAME <- "CatBoost"

# libraries
library(data.table)
library(catboost)     # https://catboost.ai/docs/concepts/r-reference_catboost-train.html

# the code
trainDT_source <- fread(file = PARAM_PATH_TRAIN, verbose = F)
testDT_source <- fread(file = PARAM_PATH_TEST, verbose = F)

# -------- TRAIN & TEST -------- #
set.seed(PARAM_SEED)

# split train & test
rowsTrainData <- round(nrow(trainDT_source) * PARAM_PERCENTAGE_TRAIN, digits=0)
trainDT <- trainDT_source[1:rowsTrainData,]
testDT <- trainDT_source[(rowsTrainData+1):nrow(trainDT_source),]

train_pool <- catboost.load_pool(data = as.matrix(trainDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                                 label = as.numeric(unlist(trainDT[,.SD,.SDcols=c(PARAM_LABEL)]))
                                 )
test_pool <- catboost.load_pool(data = as.matrix(testDT[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                                label = as.numeric(unlist(testDT[,.SD,.SDcols=c(PARAM_LABEL)]))
                                )

catBoostModel <- catboost.train(learn_pool = train_pool,
                                test_pool = test_pool,
                                params = list(iterations = 100000,
                                              early_stopping_rounds = 100,
                                              loss_function = 'Logloss', #optimization
                                              custom_loss = c('Logloss', 'AUC'), # printing only 
                                              use_best_model = T,
                                              random_seed = PARAM_SEED
                                              )
                                )

gc()
#catboost.eval_metrics(model = catBoostModel, pool = test_pool, metrics = list("AUC"))


# -------- TRAIN ON FULL DATASET -------- #

numberOfRounds <- catBoostModel$tree_count

trainFull_pool <- catboost.load_pool(data = as.matrix(trainDT_source[,.SD,.SDcols=!c(PARAM_LABEL,PARAM_IDENTIFIER)]),
                                     label = as.numeric(unlist(trainDT_source[,.SD,.SDcols=c(PARAM_LABEL)]))
                                     )

catBoostModelFull <- catboost.train(learn_pool = trainFull_pool,
                                    params = list(iterations = numberOfRounds,
                                                  loss_function = 'Logloss', #optimization
                                                  random_seed = PARAM_SEED
                                                  )
                                    ) 



# -------- PREDICT ON TESTSET -------- #

testFull_pool <- catboost.load_pool(data = as.matrix(testDT_source[,.SD,.SDcols=!c(PARAM_IDENTIFIER)]))

prediction <- catboost.predict(model = catBoostModelFull,
                               pool = testFull_pool,
                               prediction_type = "Probability")

pred <- data.table()[, (PARAM_IDENTIFIER) := testDT_source[,.SD,.SDcols=c(PARAM_IDENTIFIER)]][, (PARAM_LABEL) := prediction]

fwrite(x = pred, 
       file = paste0("./data_output/",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"),".csv"),
       append = F,
       quote = F,
       row.names = F)

gc()

# -------- THE END -------- #
