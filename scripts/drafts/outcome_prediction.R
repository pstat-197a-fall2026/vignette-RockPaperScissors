library(dplyr)
library(readr)

source("scripts/drafts/game.R")

test_predictions <- read_csv("results/tables/test_predictions.csv", show_col_types = FALSE)
test_data <- read_csv("data/processed/test.csv", show_col_types = FALSE)

#Extract the actual round outcomes from data/processed/test.csv
actual_outcomes <- test_data %>%
  select(round, raw_ryan_outcome = ryan_outcome) %>%
  mutate(actual_outcome = format_actual_ryan_outcome(raw_ryan_outcome)) %>%
  select(round, actual_outcome)

#Calculate predicted outcomes, Anna's opposite outcome, and accuracy
outcome_predictions <- test_predictions %>%
  left_join(actual_outcomes, by = "round") %>%
  mutate(predicted_outcome = determine_ryan_outcome(ryan_predicted_move, anna_predicted_move),
         anna_predicted_outcome = determine_anna_outcome(predicted_outcome),
         outcome_correct = (predicted_outcome == actual_outcome)) %>%
  select(round,
         model,
         ryan_predicted_move,
         anna_predicted_move,
         predicted_outcome,
         ryan_actual_move,
         anna_actual_move,
         actual_outcome,
         outcome_correct)

#Export final outcome predictions
dir.create("results/tables", recursive = TRUE, showWarnings = FALSE)
write.csv(outcome_predictions, "results/tables/outcome_predictions.csv", row.names = FALSE)