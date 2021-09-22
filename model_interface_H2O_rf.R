library(h2o)

prepData.H2O_rf <- function(modelName, aDT, aLabel, indicesCatCol)
{
  h2o.init(name = "H2o_local_Wijnand",
           startH2O = T,
           min_mem_size = "3G")
  print("trying to start h2o: http://127.0.0.1:54321/")
  
  Sys.sleep(time = 2)
  print("back from sleep")

  print("import data in h2o")
  
  as.h2o(x = aDT[ , (PARAM_LABEL) := as.factor(aLabel)],
         use_datatable = T,
         destination_frame = paste0(PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME))
}

trainWithCV.H2O_rf <- function(modelName, trainData, indicesCatCol, numFolds)
{
  print("training with h2o.randomForest")
  aModel <- h2o.randomForest(y = PARAM_LABEL,
                             training_frame = trainData,
                             nfolds = numFolds,
                             ntrees = PARAM_MAX_ITERATIONS,
                             keep_cross_validation_models = F,
                             stopping_rounds = PARAM_EARLY_STOP,
                             stopping_metric = "AUC",
                             stopping_tolerance = 0.0001,
                             score_each_iteration = F,
                             score_tree_interval = 10,
                             model_id = paste0(PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M")),
                             verbose = T
                             ) 
}

trainFullData.H2O_rf <- function(modelName, trainData, indicesCatCol, numIter)
{
  print("training with h2o.randomForest")
  h2o.randomForest(y = PARAM_LABEL,
                   training_frame = trainData,
                   ntrees = numIter,
                   model_id = paste0("Final_",PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME,"_",format(Sys.time(), "%Y%m%d_%H%M"))
                   )
}

getBestIteration.H2O_rf <- function(modelName, aModel)
{
  print(paste0("best iteration: ", h2o.get_ntrees_actual(aModel)))
  h2o.get_ntrees_actual(aModel)
}

predictWithModel.H2O_rf <- function(modelName, aModel, predictionDT, indicesCatCol)
{
  print("predicting with h2o.predict")
    
  predictionDataH2o <- as.h2o(x = predictionDT,
                                use_datatable = T,
                                destination_frame = paste0("PredictionData_",PARAM_EXPERIMENT_NAME,"_",PARAM_MODEL_NAME))
    
  predictionFrame <- h2o.predict(object = aModel,
                                   newdata = predictionDataH2o)
  predictionDT <- as.data.table(predictionFrame)
  
  ifelse(PARAM_PREDICT_PROBABILITY,predictionDT[,3],predictionDT[,1])
}

printCrossValResults.H2O_rf <- function(modelName, aModel)
{
  print("### H2O_rf Cross validation results ###")
  print(aModel@model$cross_validation_metrics_summary)
}