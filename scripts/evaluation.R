#Model Evaluation using real data

library(dplyr)
library(readr)


set.seed(256)

test_predictions <- read_csv("results/test_predictions.csv", show_col_types = FALSE)
outcome_predictions <- read_csv("results/test_predictions.csv", show_col_types = FALSE)


#Move prediction

#Candidate model 1

model_c1 <- outcome_predictions |> 
  filter(model == "Candidate 1")

ryan_correct_predictions_c1 <- model_c1 |> 
  filter(ryan_predicted_move == ryan_actual_move) |> 
  nrow()
ryan_correct_predictions_c1

ryan_accuracy_c1 <- model_c1 |>
  summarize(ryan_accuracy_c1 = mean(ryan_predicted_move == ryan_actual_move, na.rm = TRUE))
ryan_accuracy_c1

anna_correct_predictions_c1 <- model_c1 |> 
  filter(anna_predicted_move == anna_actual_move) |> 
  nrow()
anna_correct_predictions_c1

anna_accuracy_c1 <- model_c1 |>
  summarize(anna_accuracy_c1 = mean(anna_predicted_move == anna_actual_move, na.rm = TRUE))
anna_accuracy_c1

both_correct_predictions_c1 <- model_c1 |> 
  filter((ryan_predicted_move == ryan_actual_move) & (anna_predicted_move == anna_actual_move)) |> 
  nrow()
both_correct_predictions_c1


joint_accuracy_c1 <- model_c1 |>
  summarize(joint_accuracy_c1 = mean((ryan_predicted_move == ryan_actual_move) & 
                              (anna_predicted_move == anna_actual_move), na.rm = TRUE))
joint_accuracy_c1








#
model_comparison <- data.frame(ryan_correct_predictions_c2, ryan_accuracy_c2, 
                               anna_correct_predictions_c2, anna_accuracy_c2,
                               both_correct_predictions_c2, joint_accuracy_c2)

model_comparison
  
  test_predictions %>%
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


#Game outcome prediction


#Model comparison