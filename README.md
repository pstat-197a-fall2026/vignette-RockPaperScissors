Vignette on predicting human Rock-Paper-Scissors moves and game outcomes using Markov chain models; created as a class project for PSTAT 197A in Fall 2026.

## Contributors

- Anna Calkins
- Aileen Tao
- Luke Drushell
- Ryan Chang

## Vignette Abstract

This vignette explores whether human Rock-Paper-Scissors moves and game outcomes can be predicted using Markov chain models. We analyze 300 consecutive rounds played between Ryan and Anna, using the first 240 rounds for training and the remaining 60 rounds for testing.

We compare two models: a first-order Markov model that predicts each player's next move based on their previous move, and an outcome-conditioned model that also considers the previous game's result. Both models use Laplace add-one smoothing to estimate probabilities.

We evaluate the models using individual move prediction accuracy, joint move prediction accuracy, and game outcome prediction accuracy. The outcome-conditioned model improves Ryan's move prediction accuracy from 36.7% to 46.7% and game outcome prediction accuracy from 31.7% to 41.7%, but does not improve Anna's move prediction accuracy.

## Repository Contents

- [`vignette.qmd`](vignette.qmd) is the Quarto source for the teaching vignette, including the explanations and runnable R code.
- [`vignette.html`](vignette.html) is the rendered vignette with embedded resources. Open it in a browser to read the walkthrough.
- `data/raw/` contains the original Rock-Paper-Scissors dataset, `Games-Data.csv`, with 300 consecutive rounds.
- `data/processed/` contains `cleaned_games.csv`, `train.csv`, and `test.csv`.
- `scripts/drafts/` contains the individual R scripts for exploratory data analysis, preprocessing, Markov model estimation, move prediction, game outcome prediction, evaluation, and visualization.
- `scripts/vignette-script.R` is the main reproducibility script, which runs the required analysis scripts and regenerates the processed data, model results, predictions, evaluation tables, and figures.
- `results/tables/` contains the four estimated Markov probability matrices, predictions, and evaluation tables.
- `results/figures/` contains four probability matrix heatmaps and two prediction accuracy comparison charts.
- `LICENSE` contains the repository's license information.

## References

1. Brockbank, E., & Vul, E. (2021). Formalizing opponent modeling with the rock, paper, scissors game. *Games, 12*(3), Article 70. https://doi.org/10.3390/g12030070
2. Little, J. (n.d.). *Laplace add-one smoothing*. Machine Learning and Real-World Data. https://jamielittle.uk/modules/mlrd/03-statistical-classification/05-laplace-smoothing/
3. Powell, V., & Lehe, L. (n.d.). *Markov chains explained visually*. Explained Visually. https://setosa.io/ev/markov-chains/
4. Wang, Z., Xu, B., & Zhou, H.-J. (2014). Social cycling and conditional responses in the rock-paper-scissors game. *Scientific Reports, 4*, Article 5830. https://doi.org/10.1038/srep05830

## How to Reproduce the Analysis

1. Download or clone the repository.
2. Open the repository in RStudio and set the working directory to the repository root. You can open `vignette-RockPaperScissors.Rproj` to use the included RStudio project.
3. Make sure Quarto is installed and the `quarto` command is available in your terminal. Install the R packages used by the analysis and vignette:

   ```r
   install.packages(c("dplyr", "readr", "ggplot2", "knitr", "rmarkdown"))
   ```

4. Run the master script in R:

   ```r
   source("scripts/vignette-script.R")
   ```

   Or run it from a terminal opened at the repository root:

   ```sh
   Rscript scripts/vignette-script.R
   ```

   The master script regenerates the processed datasets, Markov matrices, predictions, evaluation tables, and figures.

5. After the script finishes, render the vignette from a terminal in the repository root:

   ```sh
   quarto render vignette.qmd --to html
   ```

   This runs the vignette's R code and writes `vignette.html` to the repository root. Open the HTML file in a browser to view the result.
