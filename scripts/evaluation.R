#Model Evaluation using real data

library(dplyr)
library(readr)


set.seed(256)

test_predictions <- read_csv("results/tables/test_predictions.csv", show_col_types = FALSE)
outcome_predictions <- read_csv("results/tables/outcome_predictions.csv", show_col_types = FALSE)

#Move prediction - Model Comparison

model_comparison <- outcome_predictions |>
  filter(model %in% c("Candidate 1", "Candidate 2")) |>
  mutate(
    ryan_correct = ryan_predicted_move == ryan_actual_move,
    anna_correct = anna_predicted_move == anna_actual_move,
    both_correct = ryan_correct & anna_correct
  ) |>
  group_by(model) |>
  summarize(
    ryan_correct_predictions = sum(ryan_correct, na.rm = TRUE),
    ryan_accuracy = mean(ryan_correct, na.rm = TRUE),
    anna_correct_predictions = sum(anna_correct, na.rm = TRUE),
    anna_accuracy = mean(anna_correct, na.rm = TRUE),
    both_correct_predictions = sum(both_correct, na.rm = TRUE),
    joint_accuracy = mean(both_correct, na.rm = TRUE))

#Export move model comparison
dir.create("results/tables", recursive = TRUE, showWarnings = FALSE)
write.csv(model_comparison, "results/tables/model_comparison.csv", row.names = TRUE)



#Game outcome prediction 

outcome_comparison <- outcome_predictions |>
  filter(model %in% c("Candidate 1", "Candidate 2")) |> 
  mutate(
    correct_outcome = outcome_correct,
    predicted_outcome = predicted_outcome,
    actual_outcome = actual_outcome
    ) |>
  group_by(model) |>
  summarize(
    correct_outcomes = sum(correct_outcome, na.rm = TRUE),
    outcome_accuracy = mean(correct_outcome, na.rm = TRUE),
    predicted_ryan_wins = sum(predicted_outcome == "Ryan Win", na.rm = TRUE),
    predicted_ryan_losses = sum(predicted_outcome == "Ryan Loss", na.rm = TRUE),
    predicted_ties = sum(predicted_outcome == "Tie", na.rm = TRUE),
    predicted_anna_wins = sum(predicted_outcome == "Ryan Loss", na.rm = TRUE),
    predicted_anna_losses = sum(predicted_outcome == "Ryan Win", na.rm = TRUE),
    acutal_ryan_wins = sum(actual_outcome == "Ryan Win", na.rm = TRUE),
    actual_ryan_losses = sum(actual_outcome == "Ryan Loss", na.rm = TRUE),
    actual_ties = sum(actual_outcome == "Tie", na.rm = TRUE),
    acutal_anna_wins = sum(actual_outcome == "Ryan Loss", na.rm = TRUE),
    actual_anna_losses = sum(actual_outcome == "Ryan Win", na.rm = TRUE))


#Export game outcome model comparison
write.csv(outcome_comparison, "results/tables/outcome_comparison.csv", row.names = TRUE)

#creating deliverables directory for teaching materials
dir.create("deliverables", showWarnings = FALSE)
