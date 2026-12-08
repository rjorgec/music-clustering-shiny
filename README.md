## Music Clustering Case Study

This Shiny app uses k-means to group 1,059 recordings by timbre, then asks how those groups change when pitch-class features are added. See [the case study report](report.md) for the methods and findings.

## Run the app

[Open the live Shiny app](https://rjcroesball.shinyapps.io/music-clustering-shiny/)

To launch the app directly from GitHub in R or RStudio, run the following command. If needed, install Shiny first with `install.packages("shiny")`.

```r
shiny::runGitHub(repo = "music-clustering-shiny", username = "rjorgec", ref = "main")
```

## Launch locally

From a fresh R session with the working directory set to the project root, run:

```r
shiny::runApp(".", host = "127.0.0.1", port = 8765, launch.browser = FALSE)
```

Open <http://127.0.0.1:8765/> in your browser. To launch from a terminal instead, run this from the project root:

```sh
Rscript --vanilla -e 'shiny::runApp(".", host = "127.0.0.1", port = 8765, launch.browser = FALSE)'
```

The local app reads the bundled data and precomputed clustering results. Once Shiny is installed, it works offline.

## Reproduce the analysis

The data audit uses base R. The clustering analysis also uses the `cluster` package to calculate silhouette widths. If needed, install it in R with `install.packages("cluster")`.

Run both scripts from the project root:

```sh
Rscript --vanilla scripts/audit_data.R
Rscript --vanilla scripts/analyze_clusters.R
```

The first script checks the data and verifies that the two feature sets describe the same recordings in the same order. The second regenerates the three CSV files in `results/` containing summary metrics, cluster memberships, and agreement across random seeds.

## Data attribution

Zhou, F. (2014). *Geographical Origin of Music* [Dataset]. UCI Machine Learning Repository.

[Dataset DOI](https://doi.org/10.24432/C5VK5D) · [CC BY 4.0 license](https://creativecommons.org/licenses/by/4.0/) · [Bundled files and provenance](data/README.md)
