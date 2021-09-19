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
  print("training with lgb.cv")
  lgb.cv(data = trainData,
         obj = "binary",
         params = list(metric = "auc"),
         nfold = numFolds,
         stratified = T,
         nrounds = 50000,
         early_stopping_rounds = 100,
         categorical_feature = indicesCatCol,
         record = T,
         verbose = 1)
}

trainFullData.LightGBM <- function(modelName, trainData, indicesCatCol, numIter)
{
  print("training with lgb.train")
  lgb.train(data = trainData,
            obj = "binary",
            params = list(metric = "auc"),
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
  predict(object = aModel, 
          data = data.matrix(predictionDT)
          )
}