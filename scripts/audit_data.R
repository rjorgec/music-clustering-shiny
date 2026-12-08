options(warn = 1)
tolerance <- 1e-8
expected_rows <- 1059L

audit_table <- function(filename, audio_count) {
  path <- file.path("data", filename)
  widths <- count.fields(path, sep = ",", quote = "", comment.char = "",
                         blank.lines.skip = FALSE)
  if (length(widths) != expected_rows || any(widths != audio_count + 2L)) {
    stop("Unexpected row count or field widths in ", path)
  }
  raw <- as.matrix(read.csv(path, header = FALSE, colClasses = "character",
                            na.strings = NULL, quote = "", comment.char = ""))
  tokens <- trimws(raw)
  values <- matrix(suppressWarnings(as.numeric(tokens)), nrow = nrow(raw))
  missing <- tokens %in% c("", "NA")
  invalid <- is.na(values) & !is.nan(values) & !missing
  nonfinite <- is.infinite(values) | is.nan(values)

  cat(sprintf("\n%s\n  dimensions=%d x %d; audio=%d; MD5=%s\n",
              filename, nrow(values), ncol(values), audio_count, tools::md5sum(path)))
  cat(sprintf("  invalid numeric tokens=%d; missing=%d; non-finite (NaN/Inf)=%d\n",
              sum(invalid), sum(missing), sum(nonfinite)))
  if (any(invalid | missing | nonfinite)) {
    stop("Expected finite numeric values throughout ", path)
  }

  audio <- values[, seq_len(audio_count), drop = FALSE]
  coordinates <- values[, audio_count + 1:2, drop = FALSE]
  means <- colMeans(audio)
  sds <- apply(audio, 2L, sd)
  zero <- which(sds == 0)
  cat(sprintf("  audio column means range=[%.9g, %.9g]; SDs range=[%.9g, %.9g]\n",
              min(means), max(means), min(sds), max(sds)))
  cat("  zero-variance columns:", if (length(zero)) paste(zero, collapse = ", ") else "none", "\n")
  cat(sprintf("  latitude=[%g, %g]; longitude=[%g, %g]\n",
              min(coordinates[, 1L]), max(coordinates[, 1L]),
              min(coordinates[, 2L]), max(coordinates[, 2L])))
  if (any(abs(coordinates[, 1L]) > 90) || any(abs(coordinates[, 2L]) > 180)) {
    stop("Coordinates outside documented latitude/longitude bounds in ", path)
  }
  list(audio = audio, coordinates = coordinates)
}

baseline <- audit_table("default_features_1059_tracks.txt", 68L)
expanded <- audit_table("default_plus_chromatic_features_1059_tracks.txt", 116L)
audio_diff <- abs(baseline$audio - expanded$audio[, seq_len(ncol(baseline$audio))])
coordinate_diff <- abs(baseline$coordinates - expanded$coordinates)
cat(sprintf("\nSame-row comparison (absolute tolerance %.0e)\n", tolerance))
cat(sprintf("  audio max absolute difference=%.9g; mismatching rows=%d/%d\n",
            max(audio_diff), sum(rowSums(audio_diff > tolerance) > 0), nrow(audio_diff)))
cat(sprintf("  coordinates max absolute difference=%.9g; agreeing rows=%d/%d\n",
            max(coordinate_diff), sum(rowSums(coordinate_diff > tolerance) == 0),
            nrow(coordinate_diff)))
cat(sprintf("  exact duplicate baseline audio rows after the first occurrence=%d\n",
            sum(duplicated(baseline$audio))))

cat("\nAudio-only column alignment (original row order)\n")
baseline_columns <- seq_len(ncol(baseline$audio))
expanded_columns <- seq_len(ncol(expanded$audio))
exact <- vector("list", length(baseline_columns))
additional <- exact
for (i in baseline_columns) {
  differences <- vapply(expanded_columns, function(j) {
    max(abs(baseline$audio[, i] - expanded$audio[, j]))
  }, numeric(1))
  exact[[i]] <- which(differences == 0)
  additional[[i]] <- which(differences > 0 & differences <= tolerance)
}

report_matches <- function(label, candidates) {
  counts <- lengths(candidates)
  cat(sprintf("  %s: zero=%d; one=%d; multiple=%d\n",
              label, sum(counts == 0), sum(counts == 1), sum(counts > 1)))
}
report_matches("Exact matches", exact)
report_matches(sprintf("Additional candidates at <= %.0e", tolerance), additional)
for (i in which(lengths(exact) != 1L | lengths(additional) > 0L)) {
  cat(sprintf("  baseline %d: exact=[%s]; additional=[%s]\n", i,
              paste(exact[[i]], collapse = ", "), paste(additional[[i]], collapse = ", ")))
}

alignment_passed <- FALSE
if (all(lengths(exact) == 1L)) {
  mapping <- unlist(exact, use.names = FALSE)
  distinct <- length(unique(mapping))
  cat(sprintf("  distinct expanded matches=%d/%d\n", distinct, length(mapping)))
  if (distinct == length(mapping)) {
    # Start a new range whenever the next index is not consecutive.
    starts <- c(1L, which(diff(mapping) != 1L) + 1L)
    ends <- c(starts[-1L] - 1L, length(mapping))
    for (run in seq_along(starts)) {
      i <- starts[run]
      j <- ends[run]
      cat(sprintf("  baseline %d–%d -> expanded %d–%d\n", i, j, mapping[i], mapping[j]))
    }
    extra <- setdiff(expanded_columns, mapping)
    groups <- split(extra, cumsum(c(TRUE, diff(extra) != 1L)))
    ranges <- vapply(groups, function(indices) {
      if (length(indices) == 1L) as.character(indices) else paste(range(indices), collapse = "–")
    }, character(1))
    cat("  complementary expanded audio columns:", paste(ranges, collapse = ", "), "\n")

    reconstructed <- expanded$audio[, mapping, drop = FALSE]
    difference <- abs(baseline$audio - reconstructed)
    mismatches <- sum(rowSums(difference != 0) > 0)
    cat(sprintf("  reconstruction=%d x %d; max absolute difference=%.9g; mismatching rows=%d/%d\n",
                nrow(reconstructed), ncol(reconstructed), max(difference),
                mismatches, nrow(reconstructed)))
    alignment_passed <- mismatches == 0L && !anyDuplicated(baseline$audio)
  }
}
cat("  Alignment check:", if (alignment_passed) "PASS" else "FAIL", "\n")
