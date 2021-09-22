# Kaggle: Tabular Playground Series - Sep 2021  
https://www.kaggle.com/c/tabular-playground-series-sep-2021  

## Log & Submissions
* Submission #1: LightGBM (0.80406)
* Submission #2: CatBoost (0.80515) / early_stop 19.000+ iterations
* Submission #2: XGBoost (0.79985) / early_stop 96 iterations  
  
Fixed:  
[#2](/../../issues/2) - read parameters from .properties file  
[#3](/../../issues/3) - add dataset to test on multiple datasets   
[#5](/../../issues/5) - add feature engineering (no of NA values per row)  
[#7](/../../issues/7) - fill NA values with mean  
[#10](/../../issues/10) - categorical variables in parameter models  
[#1](/../../issues/1) - add logging statements + output to log-file  
  
* Submission #4: LightGBM (0.81431) / early_stop 284 iterations
* Submission #5: XGBoost (0.81243) / early_stop 69 iterations
* Submission #6: CatBoost (0.81678) / early_stop 4.076 iterations  
  
Fix: train LightGBM on full dataset  
  
* Submission #7: LightGBM (0.81468)
* Submission #8: LightGBM with CV (0.81488)  

[#11](/../../issues/11) - cross validation / fit  
[#12](/../../issues/12) - add Sys.time() to log to measure runtime  
[#14](/../../issues/14) - create a (generic) model class with methods  
[#15](/../../issues/15) - run multiple models in one run  
[#16](/../../issues/16) - add parameter to predict class or probability of class  
[#17](/../../issues/17) - print function for each model with results of cross validation model
  
## Models
### LightGBM
* Parameters: https://lightgbm.readthedocs.io/en/latest/Parameters.html
* R documentation: https://lightgbm.readthedocs.io/en/latest/R/reference/
* Cross Validation: built-in with lgb.cv()
  
### CatBoost
* Parameters: https://catboost.ai/docs/concepts/r-reference_catboost-train.html
* Cross Validation: built-in with catboost.cv()
  
### XGBoost
* Parameters: https://xgboost.readthedocs.io/en/latest/parameter.html
* Cross Validation: built-in with xgb.cv()  
  
### H2O_rf
* Parameters: https://docs.h2o.ai/h2o/latest-stable/h2o-docs/data-science/drf.html
* Cross Validation: built-in with parameter nfolds  
  
### H2O_gbm
* Parameters: https://docs.h2o.ai/h2o/latest-stable/h2o-docs/data-science/gbm.html
* Cross Validation: built-in with parameter nfolds  
  
## Links  
Nice script with gridsearch:  
https://github.com/mayer79/diamonds/blob/b93a4124f2129fdf6ad15b0a690e295dc8fc26e5/r/diamonds.R  
  