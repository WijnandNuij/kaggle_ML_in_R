# Kaggle: Tabular Playground Series - Sep 2021  
https://www.kaggle.com/c/tabular-playground-series-sep-2021  

## Changelog
[#2](/../../issues/2) - read parameters from .properties file  
[#3](/../../issues/3) - add dataset to test on multiple datasets   
[#5](/../../issues/5) - add feature engineering (no of NA values per row)  
[#7](/../../issues/7) - fill NA values with mean  
[#10](/../../issues/10) - categorical variables in parameter models  
[#1](/../../issues/1) - add logging statements + output to log-file  
[#11](/../../issues/11) - cross validation / fit  
[#12](/../../issues/12) - add Sys.time() to log to measure runtime  
[#14](/../../issues/14) - create a (generic) model class with methods  
[#15](/../../issues/15) - run multiple models in one run  
[#16](/../../issues/16) - add parameter to predict class or probability of class  
[#17](/../../issues/17) - print function for each model with results of cross validation model

## Kaggle submissions
### digit-recognizer
model | filedate | runtime | iterations | early_stop | valid-auc | leaderboard
--- | --- | --- | --- | --- | --- | ---
CatBoost | 20210925_1724.csv | 15min | 500 | N | 0.999374756885573 | 0.96639
H2O_gbm | 20210924_1433.csv | 1.48h | 500 | N | NaN | 0.97460
LightGBM | 20210924_1123.csv | 11.9min | 412 | Y | 0.999873179362223 | 0.97896
XGBoost | 20210924_1111.csv | 1.48h | 461 | Y | 0.999408 | 0.97564
  
  
### tabular-playground-series-sep-2021
* Submission #1: LightGBM (0.80406)
* Submission #2: CatBoost (0.80515) / early_stop 19.000+ iterations
* Submission #2: XGBoost (0.79985) / early_stop 96 iterations
* Submission #4: LightGBM (0.81431) / early_stop 284 iterations
* Submission #5: XGBoost (0.81243) / early_stop 69 iterations
* Submission #6: CatBoost (0.81678) / early_stop 4.076 iterations  
* Submission #7: LightGBM (0.81468)
* Submission #8: LightGBM with CV (0.81488)  
  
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
    
## Run on Google Cloud VM - steps (from scrath)
* Create VM (OS: Ubuntu)
* Create Firewall rule in GCP (port 8787 for RStudio server; port 54321 / 54322 for H2O)
* Apply firewall rules to VM
* Install R with apt-get r-base r-base-dev
* Install gdebi with apt-get gdebi-core
* Install Rstudio with wget https://download2.rstudio.org/server/bionic/amd64/rstudio-server-1.4.1717-amd64.deb + sudo gdebi rstudio....  
* Set root password with sudo passwd
* Create user with sudo adduser
* Create personal token on Github.com --> Settings --> Developer Settings --> Personal access tokens
* Git clone https://github.com/WijnandNuij/Kaggle_Tab_sep2021
* Login Rstudio server on http://[external_IP]:8787  
* sudo apt-get install python3-pip
* non-root: pip install kaggle
* Create Kaggle API token via https://www.kaggle.com/ --> Account
* create file and add token to ./Kaggle/kaggle.json
* add libraries to path with: export PATH="$HOME/.local/bin:$PATH"
* kaggle competitions list
* Dowload data with: kaggle competitions download [competition_name]
* install R packages: R --> install.packages("data.table") etc.
* install java (for H2O): sudo apt-get install default-jre
* start h2o (outside R) with: java -Xmx24G -jar /home/wijnand/R/x86_64-pc-linux-gnu-library/3.6/h2o/java/h2o.jar &
* submit to kaggle command: kaggle competitions submit digit-recognizer -f [submission_file].csv -m "submission explain"
* change timezone: sudo timedatectl set-timezone Europe/Amsterdam  
  
  