# Music Clustering Case Study

This Shiny app compares how timbre-only versus timbre-plus-chromatic features group the same recordings. See [the case study report](report.md).

## Launch locally

The app needs R and the `shiny` package. If needed, install it in R with `install.packages("shiny")`. From a fresh R session with the working directory set to the project root, run:

```r
shiny::runApp(".", host = "127.0.0.1", port = 8765, launch.browser = FALSE)
```

Open <http://127.0.0.1:8765/>. An equivalent terminal command from the project root is:

```sh
Rscript --vanilla -e 'shiny::runApp(".", host="127.0.0.1", port=8765, launch.browser=FALSE)'
```

The app reads the bundled data and precomputed fits and works offline once Shiny is installed.

## Reproduce the analysis

The audit uses base R. The analysis also needs `cluster` for silhouettes. If missing, install it with `install.packages("cluster")`. From the project root:

```sh
Rscript --vanilla scripts/audit_data.R
Rscript --vanilla scripts/analyze_clusters.R
```

The second command regenerates the three CSVs in `results/`.

## Data attribution

Zhou, F. (2014). *Geographical Origin of Music* [Dataset]. UCI Machine Learning Repository. [Dataset DOI](https://doi.org/10.24432/C5VK5D) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) · [Bundled files and provenance](data/README.md)

## Publication pending

Root-level GitHub launch template. Replace both placeholders after publication:

```r
shiny::runGitHub(repo = "REPO_NAME", username = "GITHUB_ACCOUNT")
```

Live shinyapps.io URL pending.
