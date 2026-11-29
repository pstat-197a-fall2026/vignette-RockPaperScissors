#game outcome from Ryan perspective
determine_ryan_outcome <- function(ryan_move, anna_move) {
  dplyr::case_when(ryan_move == anna_move ~ "Tie",
                   (ryan_move == "R" & anna_move == "S") |
                     (ryan_move == "P" & anna_move == "R") |
                     (ryan_move == "S" & anna_move == "P") ~ "Ryan Win", TRUE ~ "Ryan Loss")
}
#game outcome from Anna perspective
determine_anna_outcome <- function(ryan_outcome) {
  dplyr::case_when(ryan_outcome == "Ryan Win" ~ "Anna Loss",
                   ryan_outcome == "Ryan Loss" ~ "Anna Win", TRUE ~ "Tie")
}

format_actual_ryan_outcome <- function(raw_outcome) {
  dplyr::case_when(raw_outcome == "Win" ~ "Ryan Win",
                   raw_outcome == "Loss" ~ "Ryan Loss",
                   TRUE ~ "Tie")
}