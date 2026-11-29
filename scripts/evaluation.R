#Model Evaluation using real data

library(dplyr)
library(readr)


set.seed(256)

test_predictions <- read_csv("results/test_predictions.csv", show_col_types = FALSE)
outcome_predictions <- read_csv("results/test_predictions.csv", show_col_types = FALSE)


#Move prediction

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

model_comparison

#Export final model comaprisons
write.csv(model_comparison, "results/model_comparison.csv", row.names = TRUE)

model_comparison


#Game outcome prediction


#Model comparison