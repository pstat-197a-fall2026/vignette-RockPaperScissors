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
  filter(ryan_predicted_move == ryan_actual_move)
ryan_correct_predictions_c1

ryan_accuracy_c1 <- model_c1 |>
  summarize(accuracy = mean(ryan_predicted_move == ryan_actual_move, na.rm = TRUE))
ryan_accuracy_c1

anna_correct_predictions_c1 <- model_c1 |> 
  filter(anna_predicted_move == anna_actual_move)
anna_correct_predictions_c1

anna_accuracy_c1 <- model_c1 |>
  summarize(accuracy = mean(anna_predicted_move == anna_actual_move, na.rm = TRUE))
anna_accuracy_c1

both_correct_predictions_c1 <- model_c1 |>
  summarize(accuracy = mean((ryan_predicted_move == ryan_actual_move) & 
                              (anna_predicted_move == anna_actual_move), na.rm = TRUE))
both_correct_predictions_c1 <- model_c1 |> 
  filter((ryan_predicted_move == ryan_actual_move), (anna_predicted_move == anna_actual_move))
both_correct_predictions_c1


joint_accuracy_c1 <- model_c1 |>
  summarize(accuracy = mean((ryan_predicted_move == ryan_actual_move) & 
                              (anna_predicted_move == anna_actual_move), na.rm = TRUE))
joint_accuracy_c1









#Game outcome prediction


#Model comparison