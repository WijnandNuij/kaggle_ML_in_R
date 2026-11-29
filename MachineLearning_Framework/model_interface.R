# generic interface to model_xxx functions
# the goal is to implement 1:n models

source("model_interface_LightGBM.R")
source("model_interface_CatBoost.R")
source("model_interface_XGBoost.R")
source("model_interface_H2O_rf.R")
source("model_interface_H2O_gbm.R")
source("model_interface_H2O_automl.R")

prepData <- function(modelName, aDT, aLabel, indicesCatCol)
{
  UseMethod("prepData")
}

trainWithCV <- function(modelName, trainData, indicesCatCol)
{
  UseMethod("trainWithCV")
}

trainFullData <- function(modelName, trainData, indicesCatCol, numIter)
{
  UseMethod("trainFullData")
}

getBestIteration <- function(modelName, aModel)
{
  UseMethod("getBestIteration")
}

predictWithModel <- function(modelName, aModel, predictionDT, indicesCatCol)
{
  UseMethod("predictWithModel")
}

printCrossValResults <- function(modelName, aModel)
{
  UseMethod("printCrossValResults")
}
