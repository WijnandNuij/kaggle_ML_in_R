library(xgboost)

prepData.XGBoost <- function(modelName, aDT, aLabel, indicesCatCol)
{
  print("preparing data with xgb.DMatrix")
  xgb.DMatrix(data = data.matrix(aDT),
              label = aLabel
              )
}

trainWithCV.XGBoost <- function(modelName, trainData, indicesCatCol, numFolds)
{
  print("training with xgb.cv")
  
  obj <- ifelse(PARAM_PREDICT_PROBABILITY,"binary:logistic","binary:hinge")
  
  xgb.cv(data = trainData,
         nfold = numFolds,
         stratified = T,
         params = list(objective = obj,
                       eval_metric = "auc"),
         nrounds = 10000,
         early_stopping_rounds = 100
         )
}

trainFullData.XGBoost <- function(modelName, trainData, indicesCatCol, numIter)
{
  print("training with xgb.train")
  
  obj <- ifelse(PARAM_PREDICT_PROBABILITY,"binary:logistic","binary:hinge")
  
  xgb.train(data = trainData,
            param = list(objective = obj,
                         eval_metric = "auc"),
            nrounds = numIter
            )
}

getBestIteration.XGBoost <- function(modelName, aModel)
{
  print(paste0("best iteration: ", aModel$best_iteration))
  aModel$best_iteration
}

predictWithModel.XGBoost <- function(modelName, aModel, predictionDT, indicesCatCol)
{
  print("predicting with predict")
  aPrediction <- predict(object = aModel,
                         xgb.DMatrix(data.matrix(predictionDT))
                         )
}

printCrossValResults.XGBoost <- function(modelName, aModel)
{
  print("### XGBoost Cross validation results ###")
  print(aModel$evaluation_log[aModel$best_iteration])
}


