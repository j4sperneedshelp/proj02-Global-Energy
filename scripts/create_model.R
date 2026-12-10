# -- Libraries -- 
library(tidyverse)
library(readxl)

# -- Datasets --
# folders
finput  <- "data/"

# load datasets
IEA_WEB   <- read_csv(here::here(paste0(finput, "cleaned-IEA_WEB.csv")))
OWB_WDI   <- read_csv(here::here(paste0(finput, "cleaned-OWB_WDI.csv")))
OECD_STAN <- read_csv(here::here(paste0(finput, "cleaned-OECD_STAN.csv")))

# load data from figures
STANFORD_INVEST  <- read_csv(here::here(paste0(finput, "cleaned-STANFORD_INVEST.csv")))
STANFORD_DIFFUSION  <- read_csv(here::here(paste0(finput, "cleaned-STANFORD_DIFFUSION.csv")))
STANFORD <- read_csv(here::here(paste0(finput, "cleaned-STANFORD.csv")))

# model datasets
#TODO: split data into 80/20 split training/testing

# -- Model --
#TODO: create model for fitting energy(x) to GDP(y) 

# -- Save --
#TODO: save model using saveRDS(), load elsewhere using readRDS()
#      - allows for model usage without retraining/testing