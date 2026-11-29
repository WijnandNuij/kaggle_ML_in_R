library(catboost)

prepData.CatBoost <- function(modelName, aDT, aLabel, indicesCatCol)
{
  print("preparing data with catboost.load_pool")
  
  aDT[] <- lapply(aDT, as.numeric)
  
  catboost.load_pool(data = data.matrix(aDT),
                     label = aLabel,
                     cat_features = indicesCatCol-1
                     )
}

trainWithCV.CatBoost <- function(modelName, trainData, indicesCatCol)
{
  print("training with catboost.cv")
  
  lossFunc <- NULL
  custLossFunc <- NULL
  if(PARAM_LABEL_MULTICLASS)
  {
    lossFunc <- "MultiClass"
    custLossFunc <- c('MultiClass','AUC')
  }
  else
  {
    lossFunc <- 'Logloss'
    custLossFunc <- c('Logloss','AUC')
  }

  catboost.cv(pool = trainData,
              fold_count = PARAM_CV_NFOLD,
              stratified = T,
              params = list(iterations = PARAM_MAX_ITERATIONS,
                            early_stopping_rounds = PARAM_EARLY_STOP,
                            use_best_model = T,
                            random_seed = as.numeric(PARAM_SEED),
                            loss_function = lossFunc,
                            custom_loss = custLossFunc # printing only
                            )
              )
}

trainFullData.CatBoost <- function(modelName, trainData, indicesCatCol, numIter)
{
  print("training with catboost.train")
  
  lossFunc <- ifelse(PARAM_LABEL_MULTICLASS,"MultiClass","Logloss")

  catboost.train(learn_pool = trainData,
                 params = list(iterations = numIter,
                               loss_function = lossFunc,
                               random_seed = as.numeric(PARAM_SEED)
                               )
                 )
}

getBestIteration.CatBoost <- function(modelName, aModel)
{
  bestIteration <- 0
  if(PARAM_LABEL_MULTICLASS)
  {
    bestIteration <- as.data.table(aModel)[, .I[test.AUC.type.Mu.mean == max(trainedModel$test.AUC.type.Mu.mean)]]
  }
  else
  {
    bestIteration <- as.data.table(aModel)[, .I[test.AUC.mean == max(trainedModel$test.AUC.mean)]]
  }
  print(paste0("best iteration: ", bestIteration))
  bestIteration
}

predictWithModel.CatBoost <- function(modelName, aModel, predictionDT, indicesCatCol)
{
  print("predicting with catboost.predict")
  
  predictionDT[] <- lapply(predictionDT, as.numeric)
  
  preppedTestData <- catboost.load_pool(data = data.matrix(predictionDT),
                                        cat_features = indicesCatCol-1
                                        )
  
  predType <- ifelse(PARAM_PREDICT_PROBABILITY,"Probability","Class")
  
  catboost.predict(model = aModel,
                   pool = preppedTestData,
                   prediction_type = predType)
}

printCrossValResults.CatBoost <- function(modelName, aModel)
{
  auc <- NULL
  if(PARAM_LABEL_MULTICLASS)
  {
    auc <- max(aModel$test.AUC.type.Mu.mean)
  }
  else
  {
    auc <- max(aModel$test.AUC.mean)
  }
  print("### Catboost Cross validation results ###")
  print(paste0("AUC on validation set: ", auc))
}

# gridsearch.CatBoost(modelName = PARAM_MODEL_NAME, trainData = preppedTrainData, indicesCatCol = indexFactorCols)
gridsearch.CatBoost <- function(modelName, trainData, indicesCatCol)
{
  lossFunc <- NULL
  custLossFunc <- NULL
  if(PARAM_LABEL_MULTICLASS)
  {
    lossFunc <- "MultiClass"
    custLossFunc <- c('MultiClass','AUC')
  }
  else
  {
    lossFunc <- 'Logloss'
    custLossFunc <- c('Logloss','AUC')
  }
  
  
  
  grid <- expand.grid(iterations = NA_integer_,
                      auc = NA_real_,
                      depth = c(4,6,8,10)
                      )
  
  for(i in 1:nrow(grid))
  {
    print(paste0("gridsearch: training with lgb.cv model #", i))

    aModel <- catboost.cv(pool = trainData,
                          fold_count = PARAM_CV_NFOLD,
                          stratified = T,
                          params = list(iterations = PARAM_MAX_ITERATIONS,
                                        early_stopping_rounds = PARAM_EARLY_STOP,
                                        use_best_model = T,
                                        random_seed = as.numeric(PARAM_SEED),
                                        loss_function = lossFunc,
                                        custom_loss = custLossFunc, # printing only
                                        depth = grid[i,"depth"]
                          )
    )
    
    grid[i,"auc"] <- max(aModel$test.AUC.mean)
    grid[i,"iterations"] <- as.data.table(aModel)[, .I[test.AUC.mean == max(aModel$test.AUC.mean)]]
    
    print(grid)
  }
}
