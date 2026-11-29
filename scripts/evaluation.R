# Model Evaluation using real data:

library(dplyr)
library(readr)


set.seed(256)

test_predictions <- read_csv("results/test_predictions.csv", show_col_types = FALSE)
outcome_predictions <- read_csv("results/test_predictions.csv", show_col_types = FALSE)
