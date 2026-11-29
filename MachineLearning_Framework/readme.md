# Machine Learning framework  
  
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
### tabular-playground-series-oct-2021
model | filedate | runtime | rounds | early_stop | cv | valid-auc | leaderboard
--- | --- | --- | --- | --- | --- | --- | ---
CatBoost | 20211002_1538.csv | 43min | 3491 | Y | 2 | 0.85606 | 0.85514
LightGBM | 20211002_1544.csv | 5.6min | 381 | Y | 2 | 0.85479 | 0.85433
XGBoost | 20211002_1455.csv | 33min | 82 | Y | 2 | 0.85003 | 0.85037
H2O_gbm | 20211003_1034.csv | 1.2h | 303 | Y | 2 | 0.85410 | 0.85344
H2O_rf | 20211003_1222.csv | 1.8h | 31 | Y | 2 | 0.82890 | 0.82994
  
### digit-recognizer
model | filedate | runtime | rounds | early_stop | cv | valid-auc | leaderboard
--- | --- | --- | --- | --- | --- | --- | ---
CatBoost | 20210925_1724.csv | 15min | 500 | N | 2 | 0.99937 | 0.96639
H2O_gbm | 20210924_1433.csv | 1.48h | 500 | N | 2| NaN | 0.97460
LightGBM | 20210924_1123.csv | 11.9min | 412 | Y | 2 | 0.99987 | 0.97896
XGBoost | 20210924_1111.csv | 1.48h | 461 | Y | 2 | 0.99940 | 0.97564
  
### tabular-playground-series-sep-2021
model | filedate | runtime | rounds | early_stop | cv | valid-auc | leaderboard
--- | --- | --- | --- | --- | --- | --- | ---
CatBoost | 20210926_1036.csv | 28min | 3485 | Y | 2 | 0.81441 | 0.81688
H2O_gbm | 20210926_1249.csv | 1.8h | 4100 | Y | 2 | 0.81278 | 0.81473
LightGBM | 20210926_1037.csv | 2min | 147 | Y | 2 | 0.81219 | 0.81471
XGBoost | 20210926_1059.csv | 21min | 66 | Y | 2 | 0.80921 | 0.81233
  
  
## Models
### LightGBM
* Parameters: https://lightgbm.readthedocs.io/en/latest/Parameters.html
* R documentation: https://lightgbm.readthedocs.io/en/latest/R/reference/
* Cross Validation: built-in with lgb.cv()
* Hyper parameter tuning: https://lightgbm.readthedocs.io/en/latest/Parameters-Tuning.html  
  
### CatBoost
* Parameters: https://catboost.ai/docs/concepts/r-reference_catboost-train.html
* Cross Validation: built-in with catboost.cv()
* Hyper parameter tuning: https://catboost.ai/docs/concepts/parameter-tuning.html  
  
### XGBoost
* Parameters: https://xgboost.readthedocs.io/en/latest/parameter.html
* Cross Validation: built-in with xgb.cv()  
* Hyper parameter tuning: https://xgboost.readthedocs.io/en/latest/tutorials/param_tuning.html  
  
### H2O_rf
* Parameters: https://docs.h2o.ai/h2o/latest-stable/h2o-docs/data-science/drf.html
* Cross Validation: built-in with parameter nfolds  
* Hyper parameter tuning: https://docs.h2o.ai/h2o/latest-stable/h2o-docs/grid-search.html#grid-search-in-r-and-python  
  
### H2O_gbm
* Parameters: https://docs.h2o.ai/h2o/latest-stable/h2o-docs/data-science/gbm.html
* Cross Validation: built-in with parameter nfolds  
* Hyper parameter tuning: https://docs.h2o.ai/h2o/latest-stable/h2o-docs/grid-search.html#grid-search-in-r-and-python  
      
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
* Git clone https://github.com/WijnandNuij/MachineLearning_Framework
* sudo apt-get install python3-pip
* non-root: pip install kaggle
* Create Kaggle API token via https://www.kaggle.com/ --> Account
* create file and add token to ./Kaggle/kaggle.json
* Add libraries to path by adding to .bashrc : export PATH="$HOME/.local/bin:$PATH"
* kaggle competitions list
* Dowload data with: kaggle competitions download [competition_name]
* install R packages: R --> install.packages("data.table") etc.
* install java (for H2O): sudo apt-get install default-jre
* submit to kaggle command: kaggle competitions submit digit-recognizer -f [submission_file].csv -m "submission explain"
* change timezone: sudo timedatectl set-timezone Europe/Amsterdam  
* Login Rstudio server on http://[external_IP]:8787  
* start h2o (outside R) with: java -Xmx24G -jar /home/wijnand/R/x86_64-pc-linux-gnu-library/3.6/h2o/java/h2o.jar >/dev/null &  
  