library(lightgbm)

prepData.LightGBM <- function(modelName, aDT, aLabel, indicesCatCol)
{
  print("preparing data with lgb.Dataset")
  lgb.Dataset(data = data.matrix(aDT),
              label = aLabel,
              categorical_feature = indicesCatCol
              )
}

trainWithCV.LightGBM <- function(modelName, trainData, indicesCatCol, numFolds)
{
  numClasses <- nrow(trainDT_source[,.N,PARAM_LABEL])
  theObjective <- ifelse(numClasses > 2, "multiclass", "binary")
  theMetric <- ifelse(numClasses > 2, "auc_mu", "auc")

  
  print("training with lgb.cv")
  lgb.cv(data = trainData,
         obj = theObjective,
         num_class = ifelse(numClasses > 2, numClasses, 1),
         params = list(metric = theMetric),
         nfold = numFolds,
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