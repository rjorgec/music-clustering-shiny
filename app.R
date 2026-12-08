library(shiny)

summary_rows <- read.csv("results/summary.csv")
memberships <- read.csv("results/membership.csv")
seed_pairs <- read.csv("results/seed_ari.csv")
k_values <- 2:8
spaces <- c("Timbre only" = "timbre", "Timbre plus chromatic features" = "expanded")

feature_stats <- function(filename) {
  values <- read.csv(file.path("data", filename), header = FALSE)
  audio <- values[seq_len(ncol(values) - 2L)]
  bounds <- range(vapply(audio, sd, numeric(1)))
  c(Recordings = nrow(values), `Audio features` = ncol(audio),
    `Observed audio SD range` = sprintf("%.3f to %.3f", bounds[1], bounds[2]))
}
features <- rbind(
  feature_stats("default_features_1059_tracks.txt"),
  feature_stats("default_plus_chromatic_features_1059_tracks.txt")
)
feature_table <- data.frame(Representation = names(spaces), features, check.names = FALSE)

overlaps <- lapply(split(memberships, memberships$k), function(rows) {
  with(rows, table(timbre, expanded))
})
format_metric <- function(value) sprintf("%.3f", value)
example <- overlaps[["4"]]
findings <- sprintf(
  paste("At k = 4, %d/%d recordings (%s) in timbre group T2 land in expanded group E2.",
        "Timbre group T1 is spread across E1–E4, with counts of %s, respectively.",
        "The cross-feature ARI of %s shows limited agreement across the full collection.",
        "Within each representation, all three tested seeds give the same partition at k = 4 (ARI 1)."),
  example["T2", "E2"], sum(example["T2", ]),
  sprintf("%.1f%%", 100 * example["T2", "E2"] / sum(example["T2", ])),
  paste(example["T1", ], collapse = ", "),
  format_metric(summary_rows$cross_feature_ari[summary_rows$k == 4])
)
seed_caveat <- sprintf(
  "The expanded fit is more sensitive to initialization at k = 8. Its minimum seed-to-seed ARI is %s.",
  format_metric(min(seed_pairs$expanded_ari[seed_pairs$k == 8]))
)

ui <- fluidPage(
  title = "Music Clustering Case Study",
  tags$head(tags$style(HTML("
    body {background:#f4f6f4;color:#172b28;font-size:16px}
    main {max-width:1160px;margin:0 auto;padding:28px 12px 36px}
    h1,h2,h3 {font-weight:700;letter-spacing:-.025em}
    h1 {font-size:clamp(30px,5vw,52px);margin:0 0 12px}
    h2 {font-size:24px;margin-top:0}
    h3 {font-size:19px}
    .intro {max-width:750px;font-size:18px}
    .nav-tabs {margin:24px 0 18px}
    .nav-tabs a {color:#15544c}
    .panel-section {background:white;border:1px solid #d5dfda;border-radius:12px;
                    padding:18px 20px;margin-bottom:16px}
    .controls {display:flex;flex-wrap:wrap;gap:8px 28px}
    .controls .form-group {margin-bottom:8px}
    .metrics {display:grid;grid-template-columns:repeat(auto-fit,minmax(178px,1fr));gap:12px}
    .metric {background:#edf5f2;border-radius:8px;padding:12px}
    .metric strong {display:block;font-size:28px;color:#164d45}
    .metric p,.caption {margin:0;font-size:14px}
    .table-scroll {overflow-x:auto}
    .shiny-table {width:100%;margin-bottom:8px}
    .overlap-scroll:focus {outline:2px solid #237d70;outline-offset:2px}
    .overlap-scroll .shiny-table th:first-child,
    .overlap-scroll .shiny-table td:first-child {position:sticky;left:0;background:white}
    .methods p {max-width:78ch}
  "))),
  tags$main(
    h1("Music Clustering Case Study"),
    p(class = "intro", "When pitch-class features are added to timbre, how much does that change which recordings group together?"),
    tabsetPanel(
      tabPanel("Comparison",
        div(class = "panel-section",
          div(class = "controls",
            selectInput("k", "Number of groups (k)", k_values, selected = 4, width = "170px"),
            selectInput("representation", "Active representation", spaces, width = "275px")
          ),
          p(class = "caption", "Changing k updates the paired comparison and the active fit. The representation selector changes the active fit’s sizes, silhouette, and seed agreement."),
          p(class = "caption", "All selectable fits were precomputed with the settings in Data and methods.")
        ),
        div(class = "panel-section",
          h2("Agreement and separation"),
          div(class = "metrics",
            div(class = "metric", "Cross-feature ARI", tags$strong(textOutput("cross_ari", inline = TRUE)),
                p("1 means identical groupings. Values near 0 indicate chance-level agreement.")),
            div(class = "metric", "Active fit mean silhouette", tags$strong(textOutput("silhouette", inline = TRUE)),
                p("Near 1 means well separated in the active audio space. Near 0 means overlap.")),
            div(class = "metric", "Active fit minimum seed ARI", tags$strong(textOutput("seed_ari", inline = TRUE)),
                p("Lowest agreement across three seed pairs. Lower values show greater initialization sensitivity."))
          )
        ),
        fluidRow(
          column(6, div(class = "panel-section",
            h2("Active fit group sizes"),
            plotOutput("group_plot", height = "250px")
          )),
          column(6, div(class = "panel-section",
            h2("Paired membership"),
            p(class = "caption", "Raw recording counts and totals. T rows are timbre groups. E columns are expanded groups."),
            div(class = "table-scroll overlap-scroll", tabindex = "0", role = "region",
                `aria-label` = "Paired membership table, scroll horizontally if needed",
                tableOutput("overlap"))
          ))
        ),
        div(class = "panel-section", h2("Findings from the fixed k = 4 illustration"), p(findings),
            h3("Initialization sensitivity at k = 8"), p(seed_caveat))
      ),
      tabPanel("Data and methods",
        div(class = "panel-section methods",
          h2("Question and collection"),
          p("I play guitar and sing in choirs, so I pay attention to tone color as well as pitch. On guitar, I can play the same note twice and change its sound just by picking it differently. That’s a change in timbre. Pitch class describes a different aspect of the sound: a low C and a high C both belong to the pitch class C. I wanted to see whether recordings grouped by timbre would still group together once the analysis included pitch-class information."),
          p("Each row represents one recording. Fang Zhou’s UCI Geographical Origin of Music dataset contains 1,059 recordings from a personal collection spanning 33 countries or areas. Its traditional, ethnic, and world music selection limits how broadly these results can be applied, as much of the data has nonstandard instrumentation."),
          p("Zhou, F. (2014). Geographical Origin of Music. UCI Machine Learning Repository.",
            tags$a(href = "https://doi.org/10.24432/C5VK5D", "Dataset citation"),
            " · ", tags$a(href = "https://creativecommons.org/licenses/by/4.0/", "CC BY 4.0")),
          h2("Data checks"),
          p("The audit found 1,059 × 70 and 1,059 × 118 numeric tables, each ending with latitude and longitude. The 68 shared audio columns reconstruct all 1,059 unique timbre vectors exactly in the same row order. UCI describes the 48 other audio features as chromatic. Geographic coordinates were excluded."),
          div(class = "table-scroll", tableOutput("features")),
          h2("Modeling"),
          p("K-means minimizes the sum of squared Euclidean distances from each recording to its assigned group centroid. In the basic algorithm, each recording is assigned to its nearest centroid, then each centroid is updated to the mean of the assigned recordings. Hartigan–Wong refines the partition by moving points to reduce the same objective."),
          p("The supplied audio columns have near-unit standard deviations and were used without additional scaling. The expanded squared distance adds 48 squared feature differences to the timbre distance, which can change which recordings are close."),
          p("The saved Hartigan–Wong fits use k = 2–8, nstart = 25 and iter.max = 100. Seed 42 supplies the primary fits. Seeds 17 and 73 repeat the fitting procedure to measure sensitivity to initialization."),
          h2("Evaluation and interpretation"),
          p("Adjusted Rand index (ARI) compares which recording pairs share a group, correcting for agreement expected by chance. It ignores label names. The seed metric is the minimum ARI over the three seed pairs within the active representation."),
          p("For each recording, silhouette compares average Euclidean distance to its own group with that to the nearest other group. Negative values indicate that another group is closer on average. The timbre and expanded silhouettes each use their own full audio space."),
          p("This is exploratory clustering of the full collection. T and E labels identify fitted groups. They carry no genre, musical key, or cultural category meaning.")
        )
      )
    )
  )
)

server <- function(input, output, session) {
  selected_k <- reactive({
    validate(need(length(input$k) == 1L && input$k %in% as.character(k_values),
                  "Choose a group count from 2 through 8."))
    as.integer(input$k)
  })
  active_space <- reactive({
    validate(need(length(input$representation) == 1L && input$representation %in% spaces,
                  "Choose an available audio representation."))
    input$representation
  })
  paired <- reactive(overlaps[[as.character(selected_k())]])
  metrics <- reactive(summary_rows[summary_rows$k == selected_k(), ])
  group_counts <- reactive({
    if (active_space() == "timbre") rowSums(paired()) else colSums(paired())
  })
  overlap_table <- reactive({
    counts <- unclass(addmargins(paired()))
    rownames(counts)[nrow(counts)] <- "Total"
    colnames(counts)[ncol(counts)] <- "Total"
    counts
  })

  output$cross_ari <- renderText(format_metric(metrics()$cross_feature_ari))
  output$silhouette <- renderText(format_metric(metrics()[[paste0(active_space(), "_silhouette")]]))
  output$seed_ari <- renderText(format_metric(metrics()[[paste0("min_within_", active_space(), "_ari")]]))
  output$overlap <- renderTable(overlap_table(), rownames = TRUE, digits = 0, spacing = "s")
  output$features <- renderTable(feature_table, spacing = "s")
  output$group_plot <- renderPlot({
    counts <- group_counts()
    par(mar = c(3, 4, 1, 0.5))
    centers <- barplot(counts, col = "#237d70", border = NA, las = 1,
                       ylim = c(0, 1.18 * max(counts)), ylab = "Recordings")
    text(centers, counts, counts, pos = 3, cex = 0.9)
  })
}

shinyApp(ui, server)
