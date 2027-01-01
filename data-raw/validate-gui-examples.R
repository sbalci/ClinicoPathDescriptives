#!/usr/bin/env Rscript
# Validate the GUI-saved teaching workbooks without starting jamovi or writing to them.
# Rscript --vanilla data-raw/validate-gui-examples.R [directory-containing-omv-files]
# Requires jmvcore, jmvReadWrite, RProtoBuf, jsonlite, yaml and png.
suppressPackageStartupMessages(library(RProtoBuf))
readProtoFiles(system.file("jamovi.proto", package = "jmvcore", mustWork = TRUE))
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
root <- dirname(dirname(normalizePath(script, mustWork = TRUE)))
args <- commandArgs(TRUE)
if (length(args) > 1L) stop("Expected at most one directory.")
folder <- if (length(args)) args[1] else file.path(root, "data")

checks <- 0L
context <- "catalog"
check <- function(ok, label) {
  if (!isTRUE(ok)) stop(context, " - ", label, call. = FALSE)
  checks <<- checks + 1L
}
equal <- function(actual, expected, label) {
  delta <- all.equal(actual, expected, check.attributes = FALSE, tolerance = 1e-8)
  check(isTRUE(delta), paste(label, paste(delta, collapse = ", ")))
}

# The order here follows the saved document, including repeated analyses.
# Note fragments test the teaching instructions without pinning layout or punctuation.
model <- function(name, ..., images = character()) {
  list(name = name, options = list(...), images = images)
}
book <- function(rows, note, ...) list(rows = rows, note = note, models = list(...))
pyramid <- function(age, gender, split) {
  model("agepyramid", age = age, gender = gender, female = "Female", male = "Male",
        age_groups = "custom", bin_width = 5, age_interval = "left", plot_values = "count",
        enableGGCharts = split, images = c("plot", if (split) "plotGGCharts"))
}
summary_model <- function(vars, diagnostic) {
  model("summarydata", vars = vars, distr = diagnostic, outliers = diagnostic,
        report_sentences = diagnostic, distribution_plots = TRUE, images = "distributionPlots")
}
books <- list(
  histopathologyDescriptives.omv = book(250, c("245", "248", "Holm", "Counts"),
    model("tableone", vars = c("Sex", "Age", "Race", "PreinvasiveComponent", "LVI"),
          sty = "t3", excl = TRUE),
    model("alluvial", vars = c("TStage", "LVI", "PNI", "Mortality5yr"),
          excl = TRUE, engine = "easyalluvial", images = "plot"),
    pyramid("Age", "Sex", FALSE),
    model("crosstable", vars = c("Age", "Sex", "LVI", "PNI"), group = "Mortality5yr",
          sty = "nejm", excl = TRUE, styledTable = TRUE),
    summary_model(c("Age", "MeasurementA", "MeasurementB"), FALSE),
    model("reportcat", vars = c("Sex", "Race", "LVI", "PNI")),
    model("vartree", vars = c("Race", "Sex"), prunebelow = "Race", pruneLevel1 = "Bi-Racial",
          pruneLevel2 = "Hawaiian", excl = TRUE, pct = TRUE, useprunesmaller = TRUE,
          prunesmaller = 5),
    model("venn", var1 = "LVI", var1true = "Present", var2 = "PNI", var2true = "Present",
          var3 = NULL, show_ggvenn = TRUE, clinicalSummary = TRUE, images = "plotGgvenn"),
    model("chisqposttest", rows = "Grade_Level", cols = "Group", counts = NULL,
          posthoc = "holm", testSelection = "auto", exp = TRUE, showResiduals = TRUE,
          showDetailedTables = TRUE, plot = TRUE, images = "plot")),
  tableone_test.omv = book(150, c("four styles", "laboratory"),
    model("tableone", vars = c("Age", "Sex"), sty = "t1", excl = FALSE,
          showSummary = TRUE, showAbout = TRUE, showReportSentence = TRUE),
    model("tableone", vars = c("TumorSize", "TumorStage", "Grade", "LymphNodes", "LVI",
                               "PNI", "PreinvasiveComponent", "TumorType"),
          sty = "t2", excl = FALSE),
    model("tableone", vars = c("Hemoglobin", "WBC", "Ki67", "CA199"), sty = "t3", excl = TRUE),
    model("tableone", vars = c("Treatment", "Response", "VitalStatus"), sty = "t4", excl = FALSE)),
  agepyramid_test.omv = book(500, c("bin width", "5 to 10", "denominator"),
    pyramid("age", "gender", TRUE)),
  benford_test.omv = book(500, c("population_size", "500", "psa_level", "460"),
    model("benford", var = "population_size", digits = 1, images = "plot"),
    model("benford", var = "psa_level", digits = 2, images = "plot")),
  checkdata_test.omv = book(200, c("study_site", "age_perfect", "alt_high_outliers"),
    model("checkdata", var = "study_site", showDistribution = TRUE, rareCategoryThreshold = 5,
          showDuplicates = TRUE, showPatterns = TRUE, showSummary = TRUE),
    model("checkdata", var = "age_perfect", showOutliers = TRUE, showDistribution = FALSE),
    model("checkdata", var = "alt_high_outliers", showOutliers = TRUE, outlierTransform = "none")),
  dataquality_test.omv = book(205, c("21 of 205", "genetic_test_very_high_missing"),
    model("dataquality", check_duplicates = TRUE, check_missing = TRUE, showSummary = TRUE,
          missing_threshold_visual = 10, plot_data_overview = TRUE, plot_missing_patterns = TRUE,
          plot_data_types = TRUE,
          images = c("plotDataOverview", "plotMissingPatterns", "plotDataTypes"))),
  reportcat_test.omv = book(300, c("biomarker_optional", "40/120", "40/300"),
    model("reportcat")),
  summarydata_test.omv = book(200, c("54, 51, 55 and 40", "32 of 200", "Method comparison"),
    summary_model(c("age_normal", "weight_normal"), TRUE),
    summary_model(c("psa_mild_skew", "crp_moderate_skew"), FALSE),
    model("categorize", var = "age_normal", method = "quantile", nbins = 4,
          includelowest = TRUE, rightclosed = TRUE, showcode = TRUE,
          showplot = TRUE, images = "plot"),
    model("outlierdetection", vars = c("hemoglobin_few_outliers", "glucose_many_outliers"),
          method_category = "composite", composite_threshold = 0.5, zscore_threshold = 3.29,
          iqr_multiplier = 1.7, confidence_level = 0.999, show_method_comparison = TRUE,
          show_outlier_table = TRUE)),
  treatmentResponse.omv = book(250, c("ResponseValue", "238", "12 missing", "IQR"),
    summary_model("ResponseValue", TRUE),
    model("checkdata", var = "ResponseValue", showOutliers = TRUE, showDistribution = TRUE,
          clinicalValidation = FALSE, outlierTransform = "none"))
)

# Each protobuf response has a tree of results and an optional nested list of options.
decode <- function(x) {
  if (x$has("c")) {
    values <- lapply(x$c$options, decode)
    if (x$c$hasNames) names(values) <- unlist(x$c$names)
    return(values)
  }
  for (kind in c("s", "d", "i")) if (x$has(kind)) return(x[[kind]])
  if (x$has("o")) return(switch(as.character(x$o), "0" = FALSE, "1" = TRUE))
  NULL
}
elements <- function(x) {
  children <- if (x$has("group")) x$group$elements else if (x$has("array")) {
    x$array$elements
  } else list()
  c(setNames(list(x), x$name), unlist(lapply(children, elements), recursive = FALSE))
}
complete <- function(x) {
  x$status == 3L && !nzchar(x$error$message) && !nzchar(x$error$cause)
}
read_member <- function(file, listing, member) {
  size <- listing$Length[listing$Name == member]
  check(length(size) == 1L && size > 0, paste("missing or duplicate", member))
  con <- unz(file, member, "rb")
  on.exit(close(con))
  readBin(con, "raw", size)
}
read_response <- function(file, listing, member) {
  x <- read(P("jamovi.coms.AnalysisResponse"), read_member(file, listing, member))
  check(complete(x), paste(member, "incomplete or failed", x$error$message))
  items <- elements(x$results)
  # The saved examples set 'stale' even on completed nodes. Check each
  # status, error and saved value directly. Desktop reopening is a separate check.
  check(all(vapply(items, complete, logical(1))), paste(member, "incomplete or failed results"))
  check(!any(vapply(items, function(e) e$has("notice") && e$notice$type == 0L, logical(1))),
        paste(member, "error notice"))
  options <- setNames(lapply(x$options$options, decode), unlist(x$options$names))
  list(ns = x$ns, name = x$name, options = options, items = items, id = x$analysisId,
       prefix = dirname(member))
}
check_images <- function(file, listing, response, expected) {
  images <- Filter(function(x) x$has("image") && nzchar(x$image$path), response$items)
  equal(sort(as.character(names(images))), sort(expected), "cached plot names")
  paths <- vapply(images, function(x) x$image$path, character(1))
  if (anyDuplicated(paths)) stop(context, " reuses a plot resource")
  for (image in images) {
    path <- image$image$path
    check(startsWith(path, paste0(response$prefix, "/resources/")) && endsWith(path, ".png"),
          paste("incorrect resource path", path))
    bytes <- read_member(file, listing, path)
    bitmap <- png::readPNG(bytes, native = TRUE)
    check(identical(tail(bytes, 8)[1:4], charToRaw("IEND")) &&
            all(dim(bitmap) > 1) && any(bitmap != bitmap[1]),
          paste("incomplete or empty PNG", path))
  }
  length(images)
}
column <- function(items, id, field, text = FALSE) {
  cols <- Filter(function(x) x$name == field, items[[id]]$table$columns)
  if (length(cols) != 1L) stop(context, " missing column ", id, "/", field)
  values <- vapply(cols[[1]]$cells, function(cell) {
    for (type in c("s", "d", "i")) if (cell$has(type)) return(as.character(cell[[type]]))
    NA_character_
  }, character(1))
  if (text) values else as.numeric(values)
}
plain <- function(item) gsub("[[:space:]]+", " ", gsub("<[^>]+>", " ", item$html$content))

# Independent arithmetic uses the rows inside the workbook, never module code.
check_chisq <- function(d, items) {
  observed <- table(d$Grade_Level, d$Group)
  overall <- chisq.test(observed, correct = FALSE)
  equal(sum(observed), 248, "complete grade and group records")
  equal(observed["high", "Control"], 56, "high grade controls")
  equal(column(items, "chisqTable", "value"), as.numeric(overall$statistic), "Pearson statistic")
  equal(column(items, "chisqTable", "p"), overall$p.value, "Pearson p")
  equal(column(items, "chisqTable", "cramersV"),
        sqrt(as.numeric(overall$statistic) / sum(observed)), "Cramér's V")
  # In the native grid, each column category has separate observed and expected cells.
  rows <- rownames(observed)
  equal(column(items, "contingencyTable", "rowLevel", TRUE), c(rows, "Total"), "grade labels")
  equal(column(items, "residualCells", "rowLevel", TRUE), rows, "residual labels")
  for (j in seq_len(ncol(observed))) {
    field <- paste0(j, "[observed]")
    cols <- items$contingencyTable$table$columns
    label <- Filter(function(x) x$name == field, cols)[[1L]]$title
    equal(label, colnames(observed)[j], "group heading")
    equal(column(items, "contingencyTable", field),
          c(observed[, j], sum(observed[, j])), "cell counts")
    equal(column(items, "contingencyTable", paste0(j, "[expected]")),
          c(overall$expected[, j], sum(observed[, j])), "expected counts")
    equal(column(items, "residualCells", paste0(j, "[residual]")),
          overall$stdres[, j], "adjusted residuals")
  }
  equal(column(items, "contingencyTable", "total[observed]"),
        c(rowSums(observed), sum(observed)), "row totals")
  pairs <- combn(rownames(observed), 2, simplify = FALSE)
  labels <- vapply(pairs, paste, character(1), collapse = " vs ")
  p <- vapply(pairs, function(i) chisq.test(observed[i, ], correct = FALSE)$p.value, numeric(1))
  saved <- column(items, "posthocTable", "comparison", TRUE)
  equal(sort(saved), sort(labels), "all comparisons")
  equal(column(items, "posthocTable", "p"), p[match(saved, labels)], "pairwise p")
  equal(column(items, "posthocTable", "padj"), p.adjust(p, "holm")[match(saved, labels)],
        "Holm adjusted p")
  equal(column(items, "pairwiseCells", "comparison", TRUE), rep(labels, each = 3),
        "pairwise table headings")
  for (j in seq_len(ncol(observed))) {
    shares <- lapply(pairs, function(pair) {
      x <- observed[pair, ]
      c(x[, j] / rowSums(x), sum(x[, j]) / sum(x))
    })
    equal(column(items, "pairwiseCells", paste0(j, "[rowPercent]")),
          unlist(shares, use.names = FALSE), "pairwise row shares")
  }
}

iqr_flags <- function(x, multiplier = 1.5) {
  q <- quantile(x, c(.25, .75), na.rm = TRUE)
  x < q[1] - multiplier * diff(q) | x > q[2] + multiplier * diff(q)
}
check_composite <- function(d, items) {
  m <- as.matrix(d)
  robust <- apply(m, 2, function(x) abs(x - median(x)) > 3.29 * mad(x))
  iqr <- apply(m, 2, iqr_flags, multiplier = 1.7)
  distance <- mahalanobis(m, colMeans(m), cov(m))
  votes <- cbind(Zscore_robust = rowSums(robust) > 0, IQR = rowSums(iqr) > 0,
                 Mahalanobis = distance > qchisq(.999, ncol(m)))
  equal(column(items, "method_comparison", "method", TRUE),
        c("Robust Z-score (MAD-based)", "IQR", "Mahalanobis distance"), "voting methods")
  equal(column(items, "method_comparison", "outliers"), colSums(votes), "method totals")
  equal(column(items, "method_comparison", "pct_flagged"), colMeans(votes), "flagged shares")
  rows <- column(items, "outlier_table", "Row")
  equal(length(rows), 32, "flagged row count")
  equal(sort(rows), which(rowSums(votes) >= 2), "two of three votes")
  equal(column(items, "outlier_table", "Proportion_Outlier"), rowMeans(votes)[rows], "vote share")
  for (method in colnames(votes)) {
    equal(column(items, "outlier_table", paste0("Outlier_", method)),
          as.numeric(votes[rows, method]), method)
  }
}

check_frequencies <- function(d, items) {
  field <- function(key, text = FALSE) column(items, "frequencies", key, text)
  variables <- field("variable", TRUE)
  levels <- field("level", TRUE)
  present <- names(d)[colSums(!is.na(d)) > 0]
  equal(unique(variables), present, "reported variables")
  rows <- field("rows")
  totals <- field("totalPercent")
  percentages <- field("validPercent")
  for (name in present) {
    x <- d[[name]]
    ii <- which(variables == name)
    observed <- table(ifelse(is.na(x), "Missing", as.character(x)))
    equal(sort(levels[ii]), sort(names(observed)), paste(name, "reported levels"))
    counts <- as.numeric(observed[levels[ii]])
    valid <- levels[ii] != "Missing"
    equal(rows[ii], counts, paste(name, "frequency"))
    equal(totals[ii], counts / nrow(d), paste(name, "total denominator"))
    equal(percentages[ii[valid]], counts[valid] / sum(!is.na(x)),
          paste(name, "valid denominator"))
  }
}

check_results <- function(response, d) {
  items <- response$items
  opt <- response$options
  vars <- unlist(opt$vars, use.names = FALSE)
  x <- if (!is.null(opt[["var"]])) d[[opt[["var"]]]]
  switch(response$name,
    chisqposttest = check_chisq(d, items),
    outlierdetection = check_composite(d[vars], items),
    categorize = {
      breaks <- quantile(x, 0:4 / 4, type = 7)
      counts <- as.numeric(table(cut(x, breaks, include.lowest = TRUE, right = TRUE)))
      equal(counts, c(54, 51, 55, 40), "tied quantile groups")
      equal(column(items, "breakpointsTable", "value"), breaks, "quantile breaks")
      equal(column(items, "freqTable", "n"), counts, "group frequencies")
      equal(column(items, "freqTable", "percent"), counts / length(x), "group shares")
    },
    dataquality = {
      equal(sort(vars), sort(names(d)), "all quality variables")
      complete_rows <- sum(complete.cases(d[vars]))
      equal(complete_rows, 21, "complete observations")
      reduced <- setdiff(vars, "genetic_test_very_high_missing")
      equal(sum(complete.cases(d[reduced])), 56, "complete rows after removing the genetic test")
      equal(sum(complete.cases(d[c("age_perfect", "tumor_size_low_missing", "psa_moderate_missing")])),
            167, "complete rows for three selected measurements")
      check(grepl("Test N = 205 of 205 rows", plain(items$text), fixed = TRUE),
            "Little's test must disclose the informative sample")
      check(grepl("complete cases: 21;", plain(items$summary), fixed = TRUE), "saved complete rows")
      equal(column(items, "qualitySummary", "variable", TRUE), vars, "quality table variables")
      equal(column(items, "qualitySummary", "missing"), colSums(is.na(d[vars])), "missing counts")
    },
    summarydata = {
      equal(column(items, "statistics", "variable", TRUE), vars, "continuous variables")
      values <- vapply(d[vars], function(y) {
        z <- y[!is.na(y)]
        c(n = length(z), missing = sum(is.na(y)), mean = mean(z), sd = sd(z),
          setNames(quantile(z, type = 7), c("minimum", "q1", "median", "q3", "maximum")))
      }, numeric(9))
      for (key in rownames(values)) equal(column(items, "statistics", key), values[key, ], key)
      if (isTRUE(opt$distr)) {
        shapiro <- lapply(d[vars], shapiro.test)
        equal(column(items, "distribution", "variable", TRUE), vars, "diagnostic variables")
        equal(column(items, "distribution", "w"), vapply(shapiro, function(x) x$statistic, 0),
              "Shapiro-Wilk statistic")
        equal(column(items, "distribution", "p"), vapply(shapiro, function(x) x$p.value, 0),
              "Shapiro-Wilk p")
      }
      if (isTRUE(opt$outliers)) for (name in vars) {
        count <- sum(iqr_flags(d[[name]]), na.rm = TRUE)
        fragment <- sprintf("%s: %d observations flagged", name, count)
        check(grepl(fragment, plain(items$outlierReport), fixed = TRUE), fragment)
      }
    },
    checkdata = {
      counts <- column(items, "missingVals", "value", TRUE)
      equal(as.numeric(sub(" .*", "", counts[1:3])),
            c(length(x), sum(is.na(x)), sum(!is.na(x))), "missing and complete records")
      if (is.numeric(x)) {
        z <- abs(as.numeric(scale(x))) > 3
        robust <- abs(x - median(x, na.rm = TRUE)) > 3.5 * mad(x, na.rm = TRUE)
        flags <- cbind(z, iqr_flags(x), robust)
        equal(column(items, "outlierMethodSummary", "outliers_detected"),
              colSums(flags, na.rm = TRUE), "Z, IQR and MAD counts")
        equal(sort(column(items, "outliers", "rowNumber")), which(rowSums(flags) >= 2),
              "flagged records")
      } else {
        counts <- as.numeric(sort(table(x), decreasing = TRUE))
        equal(column(items, "duplicates", "count"), counts, "site frequencies")
        equal(column(items, "duplicates", "percentage"), counts / sum(counts), "site shares")
      }
    },
    reportcat = {
      if (nrow(d) == 300L) {
        equal(vars, setdiff(names(d), "patient_id"), "categorical selection")
        equal(sum(!is.na(d$biomarker_optional)), 120, "recorded biomarkers")
        equal(sum(d$biomarker_optional == "High", na.rm = TRUE), 40, "high biomarkers")
        equal(sum(colSums(!is.na(d[vars])) == 0), 2, "empty variables")
      }
      check_frequencies(d[vars], items)
    },
    benford = {
      # Values in these two fixtures have finite decimal precision. Guard exact powers of ten.
      x <- x[is.finite(x) & x > 0]
      digits <- floor(x * 10^(opt$digits - 1 - floor(log10(x))) + 1e-8)
      equal(length(x), if (opt$digits == 1) 500 else 460, "positive values")
      equal(column(items, "summary", "value", TRUE)[1], as.character(length(x)), "saved N")
      bins <- column(items, "digitDistribution", "leadingDigits")
      equal(length(unique(bins)), if (opt$digits == 1) 9 else 10, "displayed bins")
      observed <- vapply(bins, function(bin) mean(digits == bin), numeric(1))
      equal(column(items, "digitDistribution", "observed"), observed, "leading digit shares")
      equal(column(items, "digitDistribution", "expected"), log10(1 + 1 / bins), "Benford shares")
    },
    agepyramid = {
      age <- d[[opt$age]]
      gender <- d[[opt$gender]]
      n <- sum(complete.cases(age, gender))
      equal(column(items, "dataInfo", "count")[2], n, "analyzed age rows")
      for (level in c("Female", "Male")) {
        lower <- as.numeric(sub("-.*", "", head(column(items, "pyramidTable", "Pop", TRUE), -1)))
        counts <- vapply(lower, function(b) sum(gender == level & age >= b & age < b + 5,
                                               na.rm = TRUE), numeric(1))
        equal(column(items, "pyramidTable", level), c(counts, sum(counts)), level)
        equal(sum(counts), sum(gender == level & !is.na(age), na.rm = TRUE), paste(level, "N"))
      }
    },
    venn = {
      selected <- d[c(opt$var1, opt$var2)]
      positives <- selected[complete.cases(selected), ] == "Present"
      equal(nrow(positives), 248, "Venn records")
      equal(column(items, "summary", "totalCount"), rep(nrow(positives), 2), "set denominators")
      equal(column(items, "summary", "trueCount"), colSums(positives), "set counts")
    },
    crosstable = {
      n <- sum(complete.cases(d[c(vars, opt$group)]))
      equal(n, 245, "Cross Tables denominator")
      legend <- "number of non-missing observations in that group for that variable"
      notes <- vapply(items$tangramTable$table$notes, function(x) x$note, character(1))
      check(any(grepl(legend, notes, fixed = TRUE)), "Cross Tables denominator legend")
      labels <- column(items, "tangramTable", "label", TRUE)
      equal(labels, c("N", vars), "Cross Tables row labels")
      equal(column(items, "tangramTable", "n")[-1], rep(n, length(vars)), "row denominators")
      check(grepl(legend, plain(items$tablestyle4), fixed = TRUE), "styled table legend")
      check(grepl(paste("Age", n), plain(items$tablestyle4), fixed = TRUE), "styled age N")
    },
    tableone = {
      n <- if (opt$excl) sum(complete.cases(d[vars])) else nrow(d)
      id <- switch(opt$sty, t1 = "standardTable", t2 = "publicationTable",
                   t3 = "comprehensiveTable", t4 = "frequencyTable")
      fields <- column(items, id, "variable", TRUE)
      if (opt$sty == "t4") {
        equal(unique(fields), vars, "frequency table variables")
        for (v in vars) {
          rows <- fields == v
          counts <- column(items, id, "n")[rows]
          total <- column(items, id, "level", TRUE)[rows] == "Total"
          equal(counts[total], n, paste(v, "table sample"))
          equal(sum(counts[!total]), n, paste(v, "contributing cases"))
          equal(column(items, id, "percent")[rows], counts / n, paste(v, "shares"))
        }
      } else {
        if (opt$sty == "t3" && nrow(d) == 150) equal(n, 123, "complete laboratory panel")
        equal(column(items, id, "overall", TRUE)[1], as.character(n), "table sample")
        equal(unique(fields[-1]), vars, "table variables")
        missing <- if (opt$excl) rep(0, length(vars)) else colSums(is.na(d[vars]))
        first <- match(vars, fields)
        equal(column(items, id, "missing")[first], missing, "missing observations")
        equal(column(items, id, "missingPercent")[first], missing / n, "missing shares")
      }
      if (isTRUE(opt$styledTable)) {
        styled <- items[[paste0("tablestyle", substring(opt$sty, 2))]]
        check(nzchar(trimws(plain(styled))), "styled table")
      }
      if (isTRUE(opt$showDataQuality)) {
        check(nzchar(trimws(plain(items$assumptions))), "data quality panel")
      }
    },
    vartree = {
      check(grepl("<svg ", items$text1$html$content, fixed = TRUE), "inline tree")
      equal(sum(complete.cases(d[vars])), 248, "tree denominator")
    },
    alluvial = equal(sum(complete.cases(d[vars])), 246, "plotted cases")
  )
}

catalog <- yaml::read_yaml(file.path(root, "jamovi/0000.yaml"))
source_entries <- yaml::read_yaml(file.path(root, "data-raw/gui-examples.yaml"))$datasets
check(identical(catalog$datasets, source_entries), "Data Library and gui-examples.yaml differ")
paths <- vapply(source_entries, function(x) x$path, character(1))
equal(sort(paths), sort(names(books)), "registered workbook paths")
titles <- setNames(vapply(catalog$analyses, function(x) x$title, character(1)),
                   vapply(catalog$analyses, function(x) x$name, character(1)))
seen <- character()
image_count <- 0L
for (path in paths) {
  context <- path
  spec <- books[[path]]
  file <- file.path(folder, path)
  check(file.exists(file), "missing workbook")
  listing <- unzip(file, list = TRUE)
  if (path %in% c("histopathologyDescriptives.omv", "dataquality_test.omv")) {
    html <- rawToChar(read_member(file, listing, "index.html"))
    phrase <- if (path == "dataquality_test.omv") "Test N = 205 of 205 rows" else
      "number of non-missing observations in that group for that variable"
    check(grepl(phrase, html, fixed = TRUE), "HTML preview must match the denominator explanation")
  }
  d <- jmvReadWrite::read_omv(file)
  metadata <- jsonlite::fromJSON(unz(file, "metadata.json"))$dataSet
  check(nrow(d) == spec$rows && metadata$rowCount == spec$rows, "row count")
  check(identical(names(d), metadata$fields$name), "dataset fields")
  if (path == "histopathologyDescriptives.omv") {
    check(!"Gender2" %in% names(d) && all(c("Death", "Death_duplicate", "Sex") %in% names(d)),
          "outcome duplicate must be clearly labeled")
    equal(as.character(d$Death_duplicate), as.character(d$Death), "duplicate outcome codes")
    description <- metadata$fields$description[metadata$fields$name == "Death_duplicate"]
    check(identical(description, paste("Duplicate of Death in this simulated dataset.",
                                       "Use Sex for the age pyramid.",
                                       "Exclude this duplicate from analyses.")),
          "outcome duplicate guidance")
  }
  streams <- grep("/analysis$", listing$Name, value = TRUE)
  responses <- lapply(streams, function(s) read_response(file, listing, s))
  ids <- vapply(responses, function(a) a$id, integer(1))
  check(anyDuplicated(ids) == 0L, "duplicate analysis ID")
  intro <- responses[[1]]
  check(intro$name == "empty" && intro$ns == "jmv", "missing introduction")
  note <- intro$options[["results//topText"]]$ops
  text <- paste0(vapply(note, function(x) x$insert, character(1)), collapse = "")
  check(all(vapply(spec$note, function(s) grepl(s, text, fixed = TRUE), logical(1))),
        "teaching note is missing expected content")
  models <- Filter(function(x) x$name != "empty", responses)
  equal(length(models), length(spec$models), "number of analyses")
  images <- 0L
  names_in_file <- vapply(models, function(x) x$name, character(1))
  entry <- source_entries[[match(path, paths)]]
  check(setequal(titles[names_in_file], entry$tags), "catalog tags and saved analyses differ")
  for (i in seq_along(models)) {
    response <- models[[i]]
    expected <- spec$models[[i]]
    context <- paste(path, i, expected$name)
    check(response$ns == "ClinicoPathDescriptives" && response$name == expected$name,
          "module, analysis or position")
    for (option in names(expected$options)) {
      check(option %in% names(response$options), paste("missing option", option))
      equal(unlist(response$options[[option]], use.names = FALSE), expected$options[[option]],
            paste("option", option))
    }
    images <- images + check_images(file, listing, response, expected$images)
    check_results(response, d)
    # Only export these simulated examples when a separate replay is requested.
    dest <- Sys.getenv("CPD_REPLAY_DIR")
    if (nzchar(dest) && response$name %in% c("dataquality", "crosstable")) {
      stopifnot(dir.exists(dest))
      panel <- if (response$name == "dataquality") "text" else "tablestyle4"
      snapshot <- list(data = d, options = response$options, panel = panel,
                       html = response$items[[panel]]$html$content)
      saveRDS(snapshot, file.path(dest, paste0(response$name, ".rds")))
    }
  }
  check(sum(endsWith(listing$Name, ".png")) == images, "orphan or reused PNG")
  seen <- c(seen, names_in_file)
  image_count <- image_count + images
  cat(sprintf("%s  %d rows, %d analyses, %d cached plots\n", path, nrow(d), length(models), images))
}
context <- "coverage"
check(setequal(names(titles), unique(seen)), "catalog analyses and workbook coverage differ")
cat(sprintf("PASS  %d checks, %d workbooks with notes, %d analyses, %d functions, %d PNGs\n",
            checks, length(books), length(seen), length(unique(seen)), image_count))
