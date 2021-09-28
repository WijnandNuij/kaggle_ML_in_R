library(lightgbm)

prepData.LightGBM <- function(modelName, aDT, aLabel, indicesCatCol)
{
  print("preparing data with lgb.Dataset")
  lgb.Dataset(data = data.matrix(aDT),
              label = aLabel,
              categorical_feature = indicesCatCol
              )
}

trainWithCV.LightGBM <- function(modelName, trainData, indicesCatCol)
{
  numClasses <- nrow(trainDT_source[,.N,PARAM_LABEL])
  theObjective <- ifelse(numClasses > 2, "multiclass", "binary")
  theMetric <- ifelse(numClasses > 2, "auc_mu", "auc")

  
  print("training with lgb.cv")
  lgb.cv(data = trainData,
         obj = theObjective,
         num_class = ifelse(numClasses > 2, numClasses, 1),
         params = list(metric = theMetric),
         nfold = PARAM_CV_NFOLD,
         stratified = T,
         nrounds = PARAM_MAX_ITERATIONS,
         early_stopping_rounds = PARAM_EARLY_STOP,
         categorical_feature = indicesCatCol,
         record = T,
         verbose = 1)
}

trainFullData.LightGBM <- function(modelName, trainData, indicesCatCol, numIter)
{
  numClasses <- nrow(trainDT_source[,.N,PARAM_LABEL])
  theObjective <- ifelse(numClasses > 2, "multiclass", "binary")
  theMetric <- ifelse(numClasses > 2, "auc_mu", "auc")
  
  print("training with lgb.train")
  lgb.train(data = trainData,
            obj = theObjective,
            num_class = ifelse(numClasses > 2, numClasses, 1),
            params = list(metric = theMetric),
            nrounds = numIter,
            categorical_feature = indicesCatCol,
            verbose = 1
            )
}

getBestIteration.LightGBM <- function(modelName, aModel)
{
  print(paste0("best iteration: ", aModel$best_iter))
  aModel$best_iter
}

predictWithModel.LightGBM <- function(modelName, aModel, predictionDT, indicesCatCol)
{
  print("predicting with predict")
  predType <- aModel$params$objective
  
  prediction <- predict(object = aModel, 
                        data = data.matrix(predictionDT),
                        reshape = T
                        )

  if(predType == "multiclass")
  {
    prediction <- as.data.table(prediction)
    prediction$max_col <- max.col(m = prediction)
    prediction$result <- prediction$max_col - 1
    return(prediction$result)
  }
  else
  {
    if(PARAM_PREDICT_PROBABILITY)
    {
      return(prediction)
    }
    else
    {
      prediction <- round(prediction, digits = 0)
      return(prediction)
    }
    
  }
}

printCrossValResults.LightGBM <- function(modelName, aModel)
{
  print("### LightGBM Cross validation results ###")
  print(paste0("Best score: ", aModel$best_score))
  
  # trainedModel$best_iter
  # trainedModel$best_score
  # trainedModel$record_evals$valid$auc$eval[28]
  
  # trainedModel$boosters[[1]]$booster$eval_valid()[[1]]$name
  # trainedModel$boosters[[1]]$booster$eval_valid()[[1]]$value
  # trainedModel$boosters[[2]]$booster$eval_valid()[[1]]$value
  
  # trainedModel$boosters[[1]]$booster$eval_train()[[1]]$value
  # trainedModel$boosters[[2]]$booster$eval_train()[[1]]$value
}

#gridsearch.LightGBM(modelName = PARAM_MODEL_NAME, trainData = preppedTrainData, indicesCatCol = indexFactorCols)
gridsearch.LightGBM <- function(modelName, trainData, indicesCatCol)
{
  numClasses <- nrow(trainDT_source[,.N,PARAM_LABEL])
  theObjective <- ifelse(numClasses > 2, "multiclass", "binary")
  theMetric <- ifelse(numClasses > 2, "auc_mu", "auc")
  
  grid <- expand.grid(iterations = NA_integer_,
                      auc = NA_real_,
                      learning_rate = c(0.01,0.1,.05),
                      num_leaves = c(31, 63, 127) 
                      #min_data_in_leaf = c(10, 20, 50)
                      )
  
  for(i in 1:nrow(grid))
  {
    print(i)

    print(paste0("gridsearch: training with lgb.cv model #", i))
    aModel <- lgb.cv(data = trainData,
                     obj = theObjective,
                     num_class = ifelse(numClasses > 2, numClasses, 1),
                     params = list(metric = theMetric,
                                   learning_rate = grid[i,"learning_rate"],
                                   num_leaves = grid[i,"num_leaves"]
                                   #min_data_in_leaf = grid[i,"min_data_in_leaf"]
                                   ),
                     nfold = PARAM_CV_NFOLD,
                     stratified = T,
                     nrounds = PARAM_MAX_ITERATIONS,
                     early_stopping_rounds = PARAM_EARLY_STOP,
                     categorical_feature = indicesCatCol,
                     record = T,
                     verbose = 1
                     )
    grid[i,"iterations"] <- aModel$best_iter
    grid[i,"auc"] <- aModel$best_score
  }
  
  print(grid)
}
