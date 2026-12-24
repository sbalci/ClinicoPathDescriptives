# Run in the validation folder with Rscript --vanilla validate.R.
# CPD_LIB contains a local R CMD INSTALL of the candidate package.
lib <- Sys.getenv("CPD_LIB")
stopifnot(nzchar(lib), dir.exists(lib))
lib <- normalizePath(lib)
.libPaths(c(lib, .libPaths()))
library(ClinicoPathDescriptives)
stopifnot(startsWith(find.package("ClinicoPathDescriptives"), lib))
source("mcar_oracle.R")
cat("Target", find.package("ClinicoPathDescriptives"), "\n")
for (pkg in c("ClinicoPathDescriptives", "jmvcore", "performance", "norm", "naniar", "classInt")) {
  cat(pkg, as.character(packageVersion(pkg)), "\n")
}
rows <- list()
check <- function(id, ok, details = "") {
  status <- if (isTRUE(ok)) "PASS" else "FAIL"
  cat(status, id, details, "\n")
  rows[[id]] <<- data.frame(id, status, details)
}
eq <- function(actual, expected, tolerance = 1e-10) {
  isTRUE(all.equal(as.numeric(actual), as.numeric(expected), tolerance = tolerance,
                   check.attributes = FALSE))
}
# Little's statistic and handling of missing / duplicated data.
read_mcar <- function(d) {
  r <- do.call(dataquality, list(data = d, vars = names(d), check_missing = TRUE))
  report <- r$text$content
  hit <- regmatches(report, regexec("chi-square = ([0-9.]+), df = ([0-9]+), p = ([0-9.]+)", report))
  if (!length(hit[[1]])) return(rep(NA_real_, 3))
  as.numeric(hit[[1]][2:4])
}
mcar_comparison <- function(d, label) {
  ans <- read_mcar(d)
  ref <- little_base(d)
  check(paste0("dataquality.", label), all(abs(ans - ref) < c(0.006, 1e-10, .00006)),
        sprintf("observed %.2f/%d/%.4f, oracle %.6f/%d/%.6f", ans[1], ans[2], ans[3],
                ref[1], ref[2], ref[3]))
}
d <- data.frame(x = 1:20, y = c((1:15) %% 3, rep(NA, 5)))
mcar_comparison(d, "mcar_small")
d <- make_wide()
mcar_comparison(d, "mcar_33_late")
mcar_comparison(d[c(32:33, 1:31)], "mcar_33_early")
d <- data.frame(x = c(1:12, 1, 1, NA, NA),
                g = addNA(factor(c(rep("NA", 12), "NA", NA, "B", "B"))))
r <- dataquality(d, vars = c("x", "g"), check_missing = TRUE,
                 check_duplicates = TRUE, row_level_duplicates = TRUE)
s <- r$qualitySummary$asDF
check("dataquality.missing_denominators", eq(s$missing_pct, c(2/16, 1/16)))
check("dataquality.duplicate_denominators", eq(s$dup_pct, c(2/14, 13/15)))
check("dataquality.factor_NA", eq(s$unique, c(12, 2)))
check("dataquality.row_repeats", grepl("Duplicate rows: 2 ", r$text$content, fixed = TRUE))
check("dataquality.complete_rows", grepl("Complete cases: 13/16", r$text$content, fixed = TRUE))
check("dataquality.no_univariate_mcar", grepl("at least two numeric", r$text$content, fixed = TRUE))
r <- dataquality(d, vars = c("x", "g"), check_duplicates = TRUE, row_level_duplicates = FALSE)
check("dataquality.value_repeats", grepl("Duplicates: 13 ", r$text$content, fixed = TRUE))
# Outlier scores and row mappings, including non-contiguous rows.
set.seed(562)
d <- data.frame(x = c(rnorm(120), NA, 21, 0, 2, 3), y = c(rnorm(120), 900, 0, 17, 0, 1))
rownames(d) <- (seq_len(nrow(d)) + 17) * 2
z <- d[complete.cases(d), ]
rob <- apply(z, 2, function(x) abs(x - median(x)) > 3.29 * mad(x))
iq <- apply(z, 2, function(x) {
  q <- quantile(x, c(.25, .75))
  x < q[1] - 1.7 * diff(q) | x > q[2] + 1.7 * diff(q)
})
mah <- rowSums((scale(z, scale = FALSE) %*% solve(cov(z))) *
               scale(z, scale = FALSE)) > qchisq(.999, 2)
votes <- cbind(apply(rob, 1, any), apply(iq, 1, any), mah)
r <- outlierdetection(d, vars = c("x", "y"), show_visualization = TRUE)
check("outlierdetection.composite", eq(r$plot$state$score, rowMeans(votes)))
check("outlierdetection.indices", eq(r$plot$state$row_id, rownames(z)))
check("outlierdetection.table_rows", eq(sort(r$outlier_table$asDF$Row),
                                        sort(as.integer(rownames(z)[rowMeans(votes) >= .5]))))
r <- outlierdetection(d, vars = c("x", "y"), method_category = "multivariate",
                      multivariate_methods = "mahalanobis", show_visualization = TRUE)
check("outlierdetection.mahalanobis", eq(r$plot$state$score, mah))
for (m in c("eti", "hdi")) {
  for (name in c("marker", "Row")) {
    d <- setNames(data.frame(x = 1:100, y = c(50:100, 1:49)), c(name, "y"))
    r <- do.call(outlierdetection, list(data = d, vars = names(d),
                 method_category = "univariate", univariate_methods = m,
                 confidence_level = .95, show_visualization = TRUE))
    hit <- which(r$plot$state$score >= .5)
    # HDI on a uniform, evenly spaced grid has ties, compare renaming.
    if (m == "eti") {
      want <- which(apply(d, 1, function(x) any(x < 3.475 | x > 97.525)))
    } else if (name == "marker") {
      hdi_control <- hit
      want <- hdi_control
      next
    } else want <- hdi_control
    check(paste("outlierdetection", m, name, sep = "."), eq(hit, want),
          paste(length(hit), "flags vs", length(want)))
  }
}
set.seed(123)
ix <- sample(1050, 100)
x <- seq(-5, 5, length.out = 1050)
x[ix] <- c(3.4, seq(-1, 1, length.out = 99))
for (k in c(100, 1050)) {
  r <- outlierdetection(data.frame(x = x), vars = "x", method_category = "univariate",
                        univariate_methods = "zscore", sampleThreshold = 1000, sampleSize = k,
                        seed = 123, show_visualization = TRUE)
  actual <- r$plot$state$score
  expect <- as.numeric(abs(scale(x[if (k == 100) ix else seq_along(x)])) > 3.29)
  check(paste0("outlierdetection.sample_", k), eq(actual, expect),
        paste(sum(actual), "of", k))
  if (k == 100) {
    check("outlierdetection.no_lower_bound_claim", !grepl("lower bound", r$outlier_summary$content),
          "Full dataset has zero flags, sample has one.")
  }
}
# Checkdata, independent missingness patterns and unit-equivalent examples.
x <- c(1:24, NA, 100, rep(NA, 6))
r <- checkdata(data.frame(x), var = "x", showDistribution = TRUE, showPatterns = TRUE)
v <- na.omit(x)
check("checkdata.outlier_indices", eq(r$outliers$asDF$rowNumber, 26))
check("checkdata.mean_median", eq(r$distribution$asDF$value[1:2], c(mean(v), median(v))))
check("checkdata.sd_mad", all(abs(r$distribution$asDF$value[3:4] - c(sd(v), mad(v))) < .00006))
g1 <- mean((v - mean(v))^3) / mean((v - mean(v))^2)^1.5
check("checkdata.skew", abs(r$distribution$asDF$value[6] - g1) < .0006)
v <- c(1:5, NA, NA, 6:9, NA, NA, NA)
r <- checkdata(data.frame(x = v), var = "x", showPatterns = TRUE)
runs <- combn(length(v), 5, function(m) length(rle(seq_along(v) %in% m)$lengths))
expected <- mean(runs)
p <- mean(abs(runs - expected) >= abs(length(rle(is.na(v))$lengths) - expected) - 1e-10)
check("checkdata.runs_exact", any(grepl(sprintf("p=%.3f", p), r$patterns$asDF$description,
                                            fixed = TRUE)), sprintf("exact p %.6f", p))
assess <- function(name, values) {
  d <- setNames(data.frame(v = values), name)
  r <- do.call(checkdata, list(data = d, var = name, showPatterns = TRUE, showSummary = TRUE))
  list(penalty = grepl("1 plausibility check failed", r$qualityText$content, fixed = TRUE),
       issues = grep("Plausibility check|Creatinine falls", r$patterns$asDF$description, value = TRUE),
       text = r$naturalSummary$content)
}
x <- seq(125, 160, length.out = 30)
a <- assess("Age (hours)", x)
check("checkdata.hours_age", !a$penalty, paste(a$issues, collapse = " "))
a <- assess("Age", 121:150)
check("checkdata.grade_A_report", !(a$penalty && grepl("No issue was found", a$text)),
      "An age range violation and a clean bill of health are inconsistent.")
check("checkdata.explicit_height_units", assess("Height (m)", x)$penalty ==
        assess("Height (meters)", x)$penalty)
for (x in list(11:15, 125:160)) {
  mgL <- assess("Creatinine (mg/L)", x)
  mgdL <- assess("Creatinine (mg/dL)", x / 10)
  check(paste0("checkdata.creatinine_mgL_", min(x)), mgL$penalty == mgdL$penalty,
        paste("mg/L flagged", mgL$penalty, "vs mg/dL flagged", mgdL$penalty))
}
check("checkdata.creatinine_umol", !assess("Creatinine (µmol/L)", 75:120)$penalty)
check("checkdata.gestational_age", !assess("Gestational age (days)", 125:160)$penalty)
# Categorize, independently tally membership, endpoint ties, denominators and Fisher-Jenks.
x <- c(NA, -1, 0, 0, 1, 1, 1, 2, 3, 4)
for (right in c(TRUE, FALSE)) for (include in c(TRUE, FALSE)) for (exclude in c(TRUE, FALSE)) {
  r <- categorize(data.frame(x), var = "x", method = "manual", breaks = "0, 1, 3",
                  excludeoutofrange = TRUE, rightclosed = right, includelowest = include,
                  excl = exclude, showsummary = TRUE)
  m <- if (right) c(3 + 2 * include, 2) else c(2, 4 + include)
  n <- c(m, 1, 9 - sum(m))
  prop <- if (exclude) c(m / sum(m), NA, NA) else n / 10
  tab <- r$freqTable$asDF
  key <- paste("categorize.manual", right, include, exclude, sep = ".")
  check(key, eq(tab$n, n) && eq(tab$percent, prop) && eq(tab$cumPercent[1:2], cumsum(prop[1:2])))
}
x <- c(-2, 0, 1, 1, 2, 4, 6, 10, 12, 12, 30)
for (method in c("equal", "quantile", "meansd", "median", "jenks")) {
  r <- categorize(data.frame(x), var = "x", method = method, nbins = 3L)
  br <- r$breakpointsTable$asDF$value
  if (method == "jenks") {
    sse <- function(k) sum(vapply(split(x, k), function(g) sum((g - mean(g))^2), numeric(1)))
    optimum <- min(combn(sort(unique(x))[-length(unique(x))], 2,
                         function(cut) sse((x > cut[1]) + (x > cut[2]))))
    check("categorize.jenks_sse", eq(sse((x > br[2]) + (x > br[3])), optimum))
  } else {
    raw <- switch(method, equal = seq(min(x), max(x), length.out = 4),
                  quantile = quantile(x, seq(0, 1, length.out = 4), type = 7),
                  meansd = c(range(x), mean(x) + (-1:1) * sd(x)),
                  median = c(range(x), median(x)))
    target <- sort(unique(raw[raw >= min(x) & raw <= max(x)]))
    check(paste0("categorize.", method), eq(br, target))
  }
}
# Benford. Prefixes come from strings representing whole-number measurements.
set.seed(147)
x <- round(10^runif(3100, min = 3.2, max = 7))
for (k in 1:3) {
  r <- benford(data.frame(x), var = "x", digits = k)
  bins <- seq.int(10^(k - 1L), 10^k - 1L)
  obs <- table(factor(substr(as.character(x), 1, k), levels = bins))
  null <- diff(log10(c(bins, max(bins) + 1L)))
  chi <- chisq.test(obs, p = null)
  arc <- 2 * length(x) * Mod(mean(exp(2i * pi * log10(x))))^2
  tab <- r$digitDistribution$asDF
  key <- paste0("benford.", k, ".")
  idx <- if (k == 1) seq_along(obs) else head(order(abs(obs / length(x) - null), decreasing = TRUE), 10L)
  check(paste0(key, "table_selection"), eq(tab$leadingDigits, bins[idx]))
  check(paste0(key, "observed"), eq(tab$observed, obs[idx] / length(x)))
  check(paste0(key, "full_counts"), eq(r$plot$state$bfd$data.dist.freq, obs))
  check(paste0(key, "expected"), eq(tab$expected, null[idx]))
  check(paste0(key, "chisq"), eq(r$plot$state$stats$chisq$statistic, chi$statistic))
  check(paste0(key, "mantissa"), eq(r$plot$state$stats$mantissa.arc.test$p.value,
                                    pchisq(arc, 2, lower.tail = FALSE)))
  check(paste0(key, "mad"), eq(r$plot$state$MAD, mean(abs(obs / length(x) - null))))
}
r <- benford(data.frame(x = 1:40), var = "x", digits = 1L)
check("benford.insufficient_range", r$summary$asDF$value[6] == "Not assessable")
r <- benford(data.frame(x = x[1:130]), var = "x", digits = 2L)
check("benford.sparse", r$summary$asDF$value[6] == "Limited evidence")
for (k in c(1, 6, 100)) {
  y <- k * 10^seq(0, 2, length.out = 500)
  r <- benford(data.frame(y), var = "y", digits = 1)
  check(paste0("benford.ratio_100_min_", k), !grepl("Not assessable", r$summary$asDF$value[6]),
        paste("Exact ratio", max(y) / min(y), "verdict", r$summary$asDF$value[6]))
}
d <- data.frame(x = factor(c("Positive", " ", "", NA, "NA", "Negative")), y = 1:6)
s1 <- checkdata(d, var = "x")$missingVals$asDF$value[2]
s2 <- dataquality(d, vars = c("x", "y"))$qualitySummary$asDF$missing[1]
cat("OBSERVATION blank labels in single vs multi-variable missing counts", s1, s2, "\n")
ans <- do.call(rbind, rows)
write.csv(ans, "checks.csv", row.names = FALSE)
print(table(sub("\\..*$", "", ans$id), ans$status))
if (any(ans$status != "PASS")) quit(status = 1L)
