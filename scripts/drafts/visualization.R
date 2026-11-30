# Run from the project root: Rscript scripts/drafts/visualization.R
library(ggplot2)

model_comparison <- read.csv("results/tables/model_comparison.csv", row.names = 1)
outcome_comparison <- read.csv("results/tables/outcome_comparison.csv", row.names = 1)
test_predictions <- read.csv("results/tables/test_predictions.csv")
outcome_predictions <- read.csv("results/tables/outcome_predictions.csv")

dir.create("results/figures", recursive = TRUE, showWarnings = FALSE)
theme_set(theme_minimal(base_size = 13) +
            theme(panel.grid.minor = element_blank(),
                  plot.title = element_text(face = "bold")))
model_colors <- c("Candidate 1" = "#2878A5", "Candidate 2" = "#C56A29")
percent <- function(x) paste0(round(100 * x, 1), "%")

# Keep matrix rows in their original order and use one probability scale.
save_heatmap <- function(input, player, conditional, output) {
  matrix <- read.csv(input, row.names = 1, check.names = FALSE)
  heatmap_data <- data.frame(
    previous = rep(rownames(matrix), times = ncol(matrix)),
    next_move = rep(names(matrix), each = nrow(matrix)),
    probability = as.vector(as.matrix(matrix))
  )
  heatmap_data$previous <- factor(heatmap_data$previous,
                                  levels = rev(rownames(matrix)))
  heatmap_data$next_move <- factor(heatmap_data$next_move,
                                   levels = c("R", "P", "S"))
  title <- if (conditional) "conditional probabilities" else "transition probabilities"
  y_label <- if (conditional) "Previous move / outcome" else "Previous move"
  plot <- ggplot(heatmap_data, aes(next_move, previous, fill = probability)) +
    geom_tile(color = "white", linewidth = 0.6) +
    geom_text(aes(label = sprintf("%.3f", probability),
                  color = probability > 0.5), size = 4.5) +
    scale_color_manual(values = c("FALSE" = "#172B3A", "TRUE" = "white"),
                       guide = "none") +
    scale_fill_gradient(low = "#F0F6FA", high = "#174F78", limits = c(0, 1),
                        breaks = c(0, 0.25, 0.5, 0.75, 1)) +
    scale_y_discrete(labels = function(x) gsub("_", " / ", x)) +
    labs(title = paste(player, title),
         subtitle = "R = Rock; P = Paper; S = Scissors",
         x = "Next move", y = y_label, fill = "Probability") +
    theme(panel.grid = element_blank())
  ggsave(output, plot, width = 7, height = if (conditional) 7 else 4.5,
         dpi = 300, bg = "white")
}

save_heatmap("results/tables/ryan_transition_matrix_3x3.csv", "Ryan", FALSE,
             "results/figures/ryan_transition_heatmap.png")
save_heatmap("results/tables/anna_transition_matrix_3x3.csv", "Anna", FALSE,
             "results/figures/anna_transition_heatmap.png")
save_heatmap("results/tables/ryan_conditional_matrix_9x3.csv", "Ryan", TRUE,
             "results/figures/ryan_conditional_heatmap.png")
save_heatmap("results/tables/anna_conditional_matrix_9x3.csv", "Anna", TRUE,
             "results/figures/anna_conditional_heatmap.png")

# Use the saved comparison accuracies directly.
move_accuracy <- rbind(
  data.frame(model = model_comparison$model, player = "Ryan",
             accuracy = model_comparison$ryan_accuracy),
  data.frame(model = model_comparison$model, player = "Anna",
             accuracy = model_comparison$anna_accuracy)
)
move_accuracy$player <- factor(move_accuracy$player, levels = c("Ryan", "Anna"))
move_plot <- ggplot(move_accuracy, aes(player, accuracy, fill = model)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.7) +
  geom_hline(yintercept = 1 / 3, linetype = "dashed", color = "#444444") +
  geom_text(aes(label = percent(accuracy)),
            position = position_dodge(width = 0.8), vjust = -0.5, size = 4) +
  scale_fill_manual(values = model_colors) +
  scale_y_continuous(labels = percent, limits = c(0, 1),
                     breaks = seq(0, 1, 0.2), expand = expansion(mult = c(0, 0.02))) +
  labs(title = "Move prediction accuracy", subtitle = "Test rounds 241-300 (60 rounds)",
       x = "Player", y = "Accuracy", fill = "Model",
       caption = "Dashed line: theoretical random move prediction baseline (33.3%).") +
  theme(legend.position = "bottom")
ggsave("results/figures/move_accuracy_comparison.png", move_plot,
       width = 8, height = 5, dpi = 300, bg = "white")

outcome_plot <- ggplot(outcome_comparison, aes(model, outcome_accuracy, fill = model)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = percent(outcome_accuracy)), vjust = -0.5, size = 4) +
  scale_fill_manual(values = model_colors, guide = "none") +
  scale_y_continuous(labels = percent, limits = c(0, 1),
                     breaks = seq(0, 1, 0.2), expand = expansion(mult = c(0, 0.02))) +
  labs(title = "Game outcome prediction accuracy",
       subtitle = "Test rounds 241-300 (60 rounds)", x = "Model", y = "Accuracy")
ggsave("results/figures/outcome_accuracy_comparison.png", outcome_plot,
       width = 7, height = 5, dpi = 300, bg = "white")

# Print tables for use in the vignette; leave the source results unchanged.
summary_table <- data.frame(
  Model = model_comparison$model,
  Ryan = percent(model_comparison$ryan_accuracy),
  Anna = percent(model_comparison$anna_accuracy),
  Joint = percent(model_comparison$joint_accuracy),
  Outcome = percent(outcome_comparison$outcome_accuracy[
    match(model_comparison$model, outcome_comparison$model)])
)
cat("\nPrediction accuracy summary\n")
print(summary_table, row.names = FALSE)

# Win and Loss are from Ryan's perspective; Anna has the opposite result.
# The source CSV spells the actual wins column 'acutal_ryan_wins'.
outcome_count_table <- data.frame(
  Model = outcome_comparison$model,
  Predicted_Win = outcome_comparison$predicted_ryan_wins,
  Actual_Win = outcome_comparison$acutal_ryan_wins,
  Predicted_Loss = outcome_comparison$predicted_ryan_losses,
  Actual_Loss = outcome_comparison$actual_ryan_losses,
  Predicted_Tie = outcome_comparison$predicted_ties,
  Actual_Tie = outcome_comparison$actual_ties
)
cat("\nPredicted and actual outcome counts (Ryan's perspective)\n")
print(outcome_count_table, row.names = FALSE)



move_accuracy_c1 <- data.frame(
  player = c("Ryan", "Anna"),
  accuracy = c(
    model_comparison$ryan_accuracy[1],
    model_comparison$anna_accuracy[1]
  )
)

move_accuracy_c1$player <- factor(move_accuracy_c1$player, levels = c("Ryan", "Anna"))

move_plot <- ggplot(move_accuracy_c1, aes(x = player, y = accuracy, fill = player)) +
  geom_col(width = 0.7) +
  geom_hline(yintercept = 1 / 3, linetype = "dashed", color = "#444444") +
  geom_text(aes(label = percent(accuracy)),
            vjust = -0.5, size = 4) +
  scale_fill_manual(values = c("Ryan" = "#4E79A7", "Anna" = "#E15759")) +
  scale_y_continuous(
    labels = percent,
    limits = c(0, 1),
    breaks = seq(0, 1, 0.2),
    expand = expansion(mult = c(0, 0.02))
  ) +
  labs(
    title = "Move prediction accuracy",
    subtitle = "Candidate Model 1 | Test rounds 241-300 (60 rounds)",
    x = "Player",
    y = "Accuracy",
    caption = "Dashed line: theoretical random move prediction baseline (33.3%)."
  ) +
  theme(legend.position = "none")

ggsave("results/figures/candidate_model_1_move_accuracy.png",
       move_plot, width = 6, height = 5, dpi = 300, bg = "white")




move_accuracy_c2 <- data.frame(
  player = c("Ryan", "Anna"),
  accuracy = c(
    model_comparison$ryan_accuracy[2],
    model_comparison$anna_accuracy[2]
  )
)

move_accuracy_c2$player <- factor(move_accuracy_c2$player, levels = c("Ryan", "Anna"))

move_plot <- ggplot(move_accuracy_c2, aes(x = player, y = accuracy, fill = player)) +
  geom_col(width = 0.7) +
  geom_hline(yintercept = 1 / 3, linetype = "dashed", color = "#444444") +
  geom_text(aes(label = percent(accuracy)),
            vjust = -0.5, size = 4) +
  scale_fill_manual(values = c("Ryan" = "#4E79A7", "Anna" = "#E15759")) +
  scale_y_continuous(
    labels = percent,
    limits = c(0, 1),
    breaks = seq(0, 1, 0.2),
    expand = expansion(mult = c(0, 0.02))
  ) +
  labs(
    title = "Move prediction accuracy",
    subtitle = "Candidate Model 2 | Test rounds 241-300 (60 rounds)",
    x = "Player",
    y = "Accuracy",
    caption = "Dashed line: theoretical random move prediction baseline (33.3%)."
  ) +
  theme(legend.position = "none")

ggsave("results/figures/candidate_model_2_move_accuracy.png",
       move_plot, width = 6, height = 5, dpi = 300, bg = "white")


outcome_comparison_c1 <- outcome_comparison[1, ]

outcome_plot_c1 <- ggplot(outcome_comparison_c1,
                          aes(model, outcome_accuracy, fill = model)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = percent(outcome_accuracy)),
            vjust = -0.5, size = 4) +
  scale_fill_manual(values = model_colors, guide = "none") +
  scale_y_continuous(
    labels = percent,
    limits = c(0, 1),
    breaks = seq(0, 1, 0.2),
    expand = expansion(mult = c(0, 0.02))
  ) +
  labs(
    title = "Game outcome prediction accuracy",
    subtitle = "Candidate Model 1 | Test rounds 241-300 (60 rounds)",
    x = "Model",
    y = "Accuracy"
  )

ggsave("results/figures/outcome_accuracy_c1.png",
       outcome_plot_c1, width = 7, height = 5,
       dpi = 300, bg = "white")


outcome_comparison_c2 <- outcome_comparison[2, ]

outcome_plot_c2 <- ggplot(outcome_comparison_c2,
                          aes(model, outcome_accuracy, fill = model)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = percent(outcome_accuracy)),
            vjust = -0.5, size = 4) +
  scale_fill_manual(values = model_colors, guide = "none") +
  scale_y_continuous(
    labels = percent,
    limits = c(0, 1),
    breaks = seq(0, 1, 0.2),
    expand = expansion(mult = c(0, 0.02))
  ) +
  labs(
    title = "Game outcome prediction accuracy",
    subtitle = "Candidate Model 2 | Test rounds 241-300 (60 rounds)",
    x = "Model",
    y = "Accuracy"
  )

ggsave("results/figures/outcome_accuracy_c2.png",
       outcome_plot_c2, width = 7, height = 5,
       dpi = 300, bg = "white")