#Predict Ryan’s and Anna’s moves 
library(dplyr)
library(readr)

set.seed(256)

source("scripts/drafts/markov1.R")
source("scripts/drafts/markov2.R")

test_data <- read_csv("data/processed/test.csv", show_col_types = FALSE)

ryan_mat_3x3 <- as.matrix(
  read.csv("results/tables/ryan_transition_matrix_3x3.csv", row.names = 1, check.names = FALSE))

anna_mat_3x3 <- as.matrix(
  read.csv("results/tables/anna_transition_matrix_3x3.csv", row.names = 1, check.names = FALSE))

ryan_mat_9x3 <- as.matrix(
  read.csv("results/tables/ryan_conditional_matrix_9x3.csv", row.names = 1, check.names = FALSE))

anna_mat_9x3 <- as.matrix(
  read.csv("results/tables/anna_conditional_matrix_9x3.csv", row.names = 1, check.names = FALSE))

select_best_move <- function(prob_vec) {
  max_prob <- max(prob_vec)
  tied_moves <- names(prob_vec)[abs(prob_vec - max_prob) < 1e-12]
  if (length(tied_moves) == 1) {
    return(tied_moves)
  } else {
    return(sample(tied_moves, size = 1))
  }
}
#Candidate 1 3x3 Prob Matrix
pred_c1 <- test_data %>%
  rowwise() %>%
  mutate(model = "Candidate 1",
         ryan_predicted_move = select_best_move(
      predict_markov1(ryan_prev_move, ryan_mat_3x3)),
      anna_predicted_move = select_best_move(predict_markov1(anna_prev_move, anna_mat_3x3))) %>%
  ungroup() %>%
  select(round,
         model,
         ryan_predicted_move,
         anna_predicted_move,
         ryan_actual_move = ryan_move,
         anna_actual_move = anna_move)

#Candidate 2 9x3 Conditional Probability Matrix

pred_c2 <- test_data %>%
  rowwise() %>%
  mutate(model = "Candidate 2",
         ryan_predicted_move = select_best_move(
           predict_markov2(ryan_prev_move, ryan_prev_outcome, ryan_mat_9x3)),
         anna_predicted_move = select_best_move(
           predict_markov2(anna_prev_move, anna_prev_outcome, anna_mat_9x3))) %>%
  ungroup() %>%
  select(round,
         model,
         ryan_predicted_move,
         anna_predicted_move,
         ryan_actual_move = ryan_move,
         anna_actual_move = anna_move)

test_predictions <- bind_rows(pred_c1, pred_c2)

dir.create("results/tables", recursive = TRUE, showWarnings = FALSE)
write.csv(test_predictions, "results/tables/test_predictions.csv", row.names = FALSE)