read_audio <- function(filename, columns) {
  values <- as.matrix(read.csv(file.path("data", filename), header = FALSE,
                               colClasses = "numeric"))
  stopifnot(identical(dim(values), c(1059L, columns + 2L)), all(is.finite(values)))
  unname(values[, seq_len(columns), drop = FALSE])
}

adjusted_rand <- function(x, y) {
  counts <- table(x, y)
  observed <- sum(choose(counts, 2))
  x_pairs <- sum(choose(rowSums(counts), 2))
  y_pairs <- sum(choose(colSums(counts), 2))
  expected <- x_pairs * y_pairs / choose(sum(counts), 2)
  maximum <- (x_pairs + y_pairs) / 2
  if (maximum == expected) return(1)
  (observed - expected) / (maximum - expected)
}

stopifnot(adjusted_rand(c(1, 1, 2, 2), c(2, 2, 1, 1)) == 1,
          isTRUE(all.equal(adjusted_rand(c(1, 1, 2, 2), c(1, 2, 1, 2)), -0.5)))
cat("ARI reference cases: PASS (1 and -0.5)\n")

fit_clusters <- function(audio, representation, k, seed) {
  label <- sprintf("%s k=%d seed=%d", representation, k, seed)
  set.seed(seed)
  fit <- withCallingHandlers(
    stats::kmeans(audio, centers = k, algorithm = "Hartigan-Wong",
                  nstart = 25, iter.max = 100),
    warning = function(w) {
      cat(sprintf("WARNING %s: %s\n", label, conditionMessage(w)))
      invokeRestart("muffleWarning")
    }
  )
  sizes <- tabulate(fit$cluster, nbins = k)
  if (fit$ifault != 0L || fit$iter > 100L ||
      length(fit$cluster) != nrow(audio) || anyNA(fit$cluster) ||
      any(!fit$cluster %in% seq_len(k)) || any(sizes == 0L) ||
      any(sizes != fit$size)) {
    stop(sprintf("Unusable fit %s: ifault=%d, iterations=%d, sizes=%s",
                 label, fit$ifault, fit$iter, paste(sizes, collapse = ",")))
  }
  fit
}

check_range <- function(values, lower) {
  stopifnot(all(is.finite(values)), all(values >= lower), all(values <= 1))
}

audio <- list(
  timbre = read_audio("default_features_1059_tracks.txt", 68L),
  expanded = read_audio("default_plus_chromatic_features_1059_tracks.txt", 116L)
)
shared <- c(1:17, 30:46, 59:75, 88:104)
stopifnot(identical(audio$timbre, audio$expanded[, shared]),
          !anyDuplicated(audio$timbre))
distances <- lapply(audio, stats::dist, method = "euclidean")
seeds <- c(42L, 17L, 73L)
seed_pairs <- combn(seq_along(seeds), 2L)

analyze_k <- function(k) {
  fits <- lapply(names(audio), function(representation) {
    lapply(seeds, function(seed) fit_clusters(audio[[representation]], representation, k, seed))
  })
  primary <- lapply(fits, function(group) group[[1L]])
  within_ari <- lapply(fits, function(group) {
    apply(seed_pairs, 2L, function(pair) {
      adjusted_rand(group[[pair[1L]]]$cluster, group[[pair[2L]]]$cluster)
    })
  })
  cross_ari <- adjusted_rand(primary[[1L]]$cluster, primary[[2L]]$cluster)
  silhouettes <- Map(function(fit, distance) {
    widths <- cluster::silhouette(fit$cluster, distance)[, "sil_width"]
    stopifnot(length(widths) == nrow(audio$timbre))
    check_range(widths, -1)
    mean(widths)
  }, primary, distances)
  check_range(c(cross_ari, unlist(within_ari)), -0.5)

  membership <- data.frame(k = k, source_row_id = seq_len(nrow(audio$timbre)),
                           timbre = paste0("T", primary[[1L]]$cluster),
                           expanded = paste0("E", primary[[2L]]$cluster))
  overlap <- with(membership, table(timbre, expanded))
  stopifnot(sum(overlap) == nrow(audio$timbre),
            all(rowSums(overlap) == primary[[1L]]$size),
            all(colSums(overlap) == primary[[2L]]$size))
  cat(sprintf("\nk=%d raw membership counts\n", k))
  print(addmargins(overlap))
  list(
    summary = data.frame(k = k, cross_feature_ari = cross_ari,
                         min_within_timbre_ari = min(within_ari[[1L]]),
                         min_within_expanded_ari = min(within_ari[[2L]]),
                         timbre_silhouette = silhouettes[[1L]],
                         expanded_silhouette = silhouettes[[2L]]),
    membership = membership,
    seed_ari = data.frame(k = k, seed_1 = seeds[seed_pairs[1L, ]],
                          seed_2 = seeds[seed_pairs[2L, ]],
                          timbre_ari = within_ari[[1L]], expanded_ari = within_ari[[2L]])
  )
}

results <- lapply(2:8, analyze_k)
dir.create("results", showWarnings = FALSE)
for (artifact in c("summary", "membership", "seed_ari")) {
  rows <- do.call(rbind, lapply(results, function(result) result[[artifact]]))
  write.csv(rows, file.path("results", paste0(artifact, ".csv")), row.names = FALSE)
  if (artifact == "summary") print(rows, row.names = FALSE, digits = 7)
}
cat("PASS: 42 fit checks, 7 cross-tab margin checks, ARI and silhouette ranges\n")
