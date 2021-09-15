library(catboost)

prepData.CatBoost <- function(modelName, aDT, aLabel, indicesCatCol)
{
  print("preparding data with catboost.load_pool")
  catboost.load_pool(data = data.matrix(aDT),
                     label = aLabel,
                     cat_features = indicesCatCol-1
                     )
}

trainWithCV.CatBoost <- function(modelName, trainData, indicesCatCol, numFolds)
{
  print("training with catboost.cv")
  catboost.cv(pool = trainData,
              fold_count = numFolds,
              stratified = T,
              params = list(iterations = 100000,
                            early_stopping_rounds = 100,
                            loss_function = 'Logloss', #optimization
                            custom_loss = c('Logloss', 'AUC'), # printing only 
                            use_best_model = T,
                            random_seed = as.numeric(PARAM_SEED)
                            )
              )
}

trainFullData.CatBoost <- function(modelName, trainData, indicesCatCol, numIter)
{
  print("training with catboost.train")
  catboost.train(learn_pool = trainData,
                 params = list(iterations = numIter,
                               loss_function = 'Logloss', #optimization
                               random_seed = as.numeric(PARAM_SEED)
                               )
                 )
}

getBestIteration.CatBoost <- function(modelName, aModel)
{
  print(paste0("best iteration: ", aModel$tree_count))
  aModel$tree_count
}

predictWithModel.CatBoost <- function(modelName, aModel, predictionDT)
{
  print("predicting with catboost.predict")
  catboost.predict(model = aModel,
                   pool = predictionDT,
                   prediction_type = "Probability")
}
