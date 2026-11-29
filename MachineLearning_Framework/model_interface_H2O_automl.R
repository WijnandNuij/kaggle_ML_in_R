library(h2o)

prepData.H2O_automl <- function(modelName, aDT, aLabel, indicesCatCol)
{
  h2o.init()
  print("trying to start h2o: http://127.0.0.1:54321/")
  
  Sys.sleep(time = 2)
  print("back from sleep")

  print("import data in h2o")
  
  as.h2o(x = aDT[ , (PARAM_LABEL) := as.factor(aLabel)],
         use_datatable = T,
         destination_frame = paste0(PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME))
}

trainWithCV.H2O_automl <- function(modelName, trainData, indicesCatCol)
{
  print("training with h2o.automl")
  aModel <- h2o.automl(y = PARAM_LABEL,
                    training_frame = trainData,
                    nfolds = PARAM_CV_NFOLD,
                    stopping_metric = "AUC",
                    sort_metric = "AUC",
                    stopping_tolerance = 0.0001,
                    keep_cross_validation_models = T,
                    project_name = paste0(PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M")),
                    max_runtime_secs = 4 * 60 * 60,
                    exclude_algos = "StackedEnsemble",
                    verbosity = "info"
                    )
}

trainFullData.H2O_automl <- function(modelName, trainData, indicesCatCol, numIter)
{
  NULL
}

getBestIteration.H2O_automl <- function(modelName, aModel)
{
  NULL
}

predictWithModel.H2O_automl <- function(modelName, aModel, predictionDT, indicesCatCol)
{
  # hack
  aModel <- trainedModel
  
  print("predicting with h2o.predict")
    
  predictionDataH2o <- as.h2o(x = predictionDT,
                                use_datatable = T,
                                destination_frame = paste0("PredictionData_",PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME))
    
  predictionFrame <- h2o.predict(object = aModel,
                                   newdata = predictionDataH2o)
  predictionDT <- as.data.table(predictionFrame)
  
  ifelse(PARAM_PREDICT_PROBABILITY,predictionDT[,3],predictionDT[,1])
}

printCrossValResults.H2O_automl <- function(modelName, aModel)
{
  leaderboard <- as.data.table(h2o.get_leaderboard(object = aModel))
  showNum <- min(25,nrow(leaderboard))
  
  print(leaderboard[1:showNum])
  
  for(i in 1:5)
  {
    modelInList <- h2o.getModel(model_id = leaderboard$model_id[i])
    
    print(paste0("Leaderboard model number #", i))
    print(paste0("Model_id: ", modelInList@model_id))
    print(paste0("Algorithm: ", modelInList@algorithm))
    
    print(modelInList@model$model_summary)
    print(modelInList@model$cross_validation_metrics_summary)

    print("======================")
  }
}
