# Run with Rscript --vanilla release-displays.R <isolated R library>
# Uses only the installed sibling and deterministic synthetic data.
args <- commandArgs(trailingOnly = TRUE)
lib <- if (length(args)) args[1] else Sys.getenv("CPD_LIB")
stopifnot(nzchar(lib), dir.exists(lib))
lib <- normalizePath(lib)
.libPaths(c(lib, .libPaths()))
library(ClinicoPathDescriptives, lib.loc = lib)
pkg <- asNamespace("ClinicoPathDescriptives")
stopifnot(identical(normalizePath(dirname(getNamespaceInfo(pkg, "path"))), normalizePath(lib)))
cat("Installation", getNamespaceInfo(pkg, "path"), as.character(packageVersion("ClinicoPathDescriptives")), "\n")
cat(R.version.string, "jmvcore", as.character(packageVersion("jmvcore")), "\n")
options(device = function(...) grDevices::pdf(NULL))
set.seed(1223)
options(width = 125)
checks <- data.frame()
check <- function(name, actual, expected, category = "oracle") {
  diff <- all.equal(actual, expected, tolerance = 1e-10, check.attributes = FALSE)
  ok <- isTRUE(diff)
  checks <<- rbind(checks, data.frame(
    analysis, category, name, ok,
    reference = if (ok) "" else paste(expected, collapse = ","),
    observed = if (ok) "" else paste(actual, collapse = ",")
  ))
  cat(if (ok) "PASS" else "FAIL", analysis, category, name, "\n")
  if (!ok) {
    cat("  expected", paste(expected, collapse = ","), "\n")
    cat("  observed", paste(actual, collapse = ","), "\n")
  }
}
notes <- function(z) paste(unlist(lapply(z$items, function(i) if (inherits(i, "Notice")) i$content)), collapse = " ")
obj <- function(name, data, ...) {
  opt <- get(paste0(name, "Options"), pkg, inherits = FALSE)$new(...)
  a <- get(paste0(name, "Class"), pkg, inherits = FALSE)$new(data = data, options = opt)
  a$run()
  a
}
tree <- function(data, ...) {
  args <- list(...)
  for (k in c("percvarLevel","pruneLevel1","pruneLevel2","followLevel1","followLevel2")) {
    if (!k %in% names(args)) args[k] <- list(NULL)
  }
  do.call(vartree, c(list(data = data, vars = c("A","B"), showInterpretation = TRUE), args))
}
vcall <- function(data, ...) {
  args <- list(...)
  for (k in paste0("var", 3:7, "true")) {
    if (!k %in% names(args)) args[k] <- list(NULL)
  }
  do.call(venn, c(list(data = data, var1 = "A", var1true = "Y", var2 = "B", var2true = "Y"), args))
}
x <- data.frame(
  age = c(0, 4.999, 5, 5.1, 64.99, 65, 85, 90, NA, 0, 10, 80),
  sex = factor(rep(c("F","M"), 6)),
  A = factor(c("Y","Y","Y","Y","N","N","N","N","N","N",NA,"Y")),
  B = factor(c("Y","Y","N","N","Y","N","Y","Y",NA,"N",NA,"Y")),
  C = factor(c("Y","Y","N","N","Y","N","Y","Y","N","N","Y",NA)),
  w = c(1, 2, 3, 4, .5, 1.5, .25, NA, 4, 5, 1, 0)
)
weighted <- function(x) {
  attr(x, "jmv-weights") <- x$w
  attr(x, "jmv-weights-name") <- "w"
  x
}
analysis <- "agepyramid"
a <- agepyramid(weighted(x), "age", "sex", "F", "M", age_groups = "who", showSummary = TRUE,
                plot_values = "percent", enableGGCharts = TRUE)
pyr <- a$pyramidTable$asDF
# Direct tabulation using the six populated bands, listed highest first.
f <- c(.25, 0, .5, 1, 3, 1)
m <- c(0, 1.5, 0, 0, 4, 7)
check("WHO left boundaries", pyr$Pop, c("85+","65-69","60-64","10-14","5-9","0-4","Total"))
check("weighted female", pyr$Female, c(f, sum(f)))
check("weighted male", pyr$Male, c(m, sum(m)))
check("female denominator", pyr$Female_Pct, c(f / sum(f), 1))
check("male denominator", pyr$Male_Pct, c(m / sum(m), 1))
check("weighted median and quartiles", grepl("weighted median 5 years, IQR 0-5.1", a$summary$content, fixed = TRUE), TRUE)
check("main and split panel use same data", a$plot$state, a$plotGGCharts$state, "property")
aa <- agepyramid(weighted(x), "age","sex","F","M", age_groups = "who", show_empty_bands = TRUE,
                 pct_base = "total", plot_values = "percent")
check("whole cohort denominator", sum(aa$plot$state$pct), 100)
check("zero bands", nrow(aa$pyramidTable$asDF), 19L)
aa <- agepyramid(x, "age","sex","F","M", custom_breaks = "0,5,65", age_interval = "right")
check("right-closed boundaries", aa$pyramidTable$asDF$Female, c(1,2,2,5))
check("right-closed male", aa$pyramidTable$asDF$Male, c(2,2,2,6))
ar <- obj("agepyramid", x, age = "age", gender = "sex", female = "F", male = "M",
          enableGGCharts = TRUE, showSummary = TRUE, showExplanations = TRUE)
opt <- ar$options$option("custom_breaks")
opt$value <- "120,130"
invalid <- tryCatch({ar$run(); "accepted"}, error = conditionMessage)
check("out-of-range rejected", grepl("No observations",invalid), TRUE, "lifecycle")
r <- ar$results
remaining <- c(nrow(r$pyramidTable$asDF), nrow(r$dataInfo$asDF), !is.null(r$plot$state),
               !is.null(r$plotGGCharts$state), nzchar(trimws(r$summary$content)),
               nzchar(trimws(r$explanations$content)))
check("rows, images and prose clear after rejection", remaining, rep(0,6), "lifecycle")
opt$value <- "0,60"
ar$run()
fresh <- agepyramid(x, "age", "sex", "F", "M", custom_breaks = "0,60")
check("recovery agrees with fresh", r$pyramidTable$asDF, fresh$pyramidTable$asDF, "lifecycle")
analysis <- "alluvial"
al <- alluvial(x,c("A","B"), weight = "w", fillGgalluvial = "C", condensationvar = "A",
               engine = "ggalluvial", showFlowTable = TRUE)
fl <- al$flowTable$asDF
w <- c(7, 6.5, 4, 3, 1, .75)
rows <- c(2, 2, 1, 2, 1, 2)
check("weighted path widths", fl$w, w)
check("weighted percentage", fl$wpct, w / sum(w))
check("positive-weight path sizes", fl$n, rows)
check("percentage of rows", fl$pct, rows / sum(rows))
check("plotted weight sum", sum(al$plot$state$data$w), sum(w))
check("distinct paths and per 100 rows", al$plot2$state$cond_data$value, c(6, 50))
al2 <- alluvial(x, c("A","B"), weight = "w", fillGgalluvial = "C", excl = TRUE,
                engine = "ggalluvial", showFlowTable = TRUE)
keep <- with(x, complete.cases(A,B,C,w) & w > 0)
check("complete rows with positive weights", sum(al2$flowTable$asDF$n), sum(keep))
check("complete weight sum", sum(al2$flowTable$asDF$w), sum(x$w[keep]))
al3 <- alluvial(x, c("A","B"), weight = "w", engine = "easyalluvial", showFlowTable = TRUE)
check("Easy Alluvial ignores explicit weight", sum(al3$flowTable$asDF$n), nrow(x))
check("Easy Alluvial notice", grepl("Weight Variable Ignored", notes(al3)), TRUE, "property")
d <- data.frame(A = factor(c("Low","High","High")), B = factor(c("I","I","II")), w = 1:3)
run_flow <- function(data) alluvial(data, vars = c("A","B"), engine = "ggalluvial", weight = "w",
                                   condensationvar = "A", showFlowTable = TRUE)
single <- run_flow(d)
dual <- run_flow(weighted(d))
check("single weight", single$flowTable$asDF$w, c(3,2,1))
check("same dataset and explicit weight counted once", dual$flowTable$asDF$w, c(3,2,1))
check("unweighted condensation per 100", dual$plot2$state$cond_data$value[2], 100)
cat(notes(dual),"\n")
analysis <- "vartree"
tr <- tree(x, pattern = TRUE, ptable = TRUE, pct = TRUE, pctdigits = 2,
           percvar = "C", percvarLevel = "Y", summaryvar = "age", summarystat = "medianiqr")
tab <- tr$text2$asDF
check("all observed patterns", nrow(tab), nrow(unique(x[c("A","B")])))
check("total pattern counts", sum(tab$n), nrow(x))
check("pattern denominator", tab$pct, round(100 * tab$n / nrow(x), 2))
y <- tab[tab$A == "Y" & tab$B == "Y", ]
check("reference denominator excludes missing", y$C.Y, "2 (100.00%) mv=1")
cat("Median and quartiles for A=Y, B=Y", y$age, "\n")
med <- quantile(x$age[which(x$A == "Y" & x$B == "Y")], c(.5,.25,.75), names = FALSE)
check("finite-value median and quartiles", y$age, sprintf("median=%.1f, IQR=%.1f, %.1f", med[1],med[2],med[3]))
t_on <- tree(x, pattern = TRUE, ptable = TRUE, excl = TRUE, pct = TRUE, percvar = "C", percvarLevel = "Y")
t_off <- tree(x, pattern = TRUE, ptable = TRUE, excl = TRUE, pct = FALSE, percvar = "C", percvarLevel = "Y")
check("active reference case exclusion", sum(t_on$text2$asDF$n), sum(complete.cases(x[c("A","B","C")])))
check("inactive reference case retention", sum(t_off$text2$asDF$n), sum(complete.cases(x[c("A","B")])))
tr2 <- tree(x, pattern = TRUE, ptable = TRUE, pct = TRUE, useprunesmaller = TRUE, prunesmaller = 3)
check("threshold retains 2 of 6", tr2$text2$asDF$n, c(3,3))
check("retained patterns divide by original N", tr2$text2$asDF$pct, c(25,25))
tr3 <- tree(x, pattern = TRUE, ptable = TRUE, pct = TRUE, useprunesmaller = TRUE, prunesmaller = 6)
check("all patterns hidden", nrow(tr3$text2$asDF), 0L)
check("pruned report does not say every combination displayed",
      grepl("displayed each unique",tr3$reportSentence$content), FALSE, "text")
cat(tr3$reportSentence$content, "\n")
blank <- data.frame(A = factor(c("","", "Pos")), B = factor(c("Y","N","Y")))
blank_outcome <- tryCatch({tree(blank); "handled"}, error = conditionMessage)
check("hierarchical blank-string category", blank_outcome, "handled", "edge")
all_na <- x
all_na$age <- NA_real_
tn <- tree(all_na, pattern = TRUE, ptable = TRUE, summaryvar = "age")
check("unavailable summaries not claimed in report", grepl("were displayed at pattern",tn$reportSentence$content),
      FALSE, "text")
cat(tn$reportSentence$content, "\n")
analysis <- "venn"
cases <- x[c("A","B","C")]
cc <- complete.cases(cases)
three <- vcall(x, var3 = "C", var3true = "Y", showMembershipTable = TRUE,
               showSetCalculations = TRUE, calculateOverlap = TRUE, calculateDiscern = TRUE,
               calculateUnite = TRUE, reportSentences = TRUE)
flags <- as.matrix(cases[cc, ]) == "Y"
check("complete-case positive counts", three$summary$asDF$trueCount, unname(colSums(flags)))
check("complete-case denominator", three$summary$asDF$totalCount, rep(sum(cc),3))
check("complete-case percentage", three$summary$asDF$truePercentage, unname(colMeans(flags)))
check("membership retains row IDs", three$membershipTable$asDF$Row, which(cc))
check("membership flags", as.matrix(three$membershipTable$asDF[c("A","B","C")]) == "Yes", flags)
check("unselected missing C retained", vcall(x)$summary$asDF$totalCount, rep(sum(complete.cases(cases[1:2])), 2))
check("inclusive B and C = five cases", grepl("B &amp; C:</strong> 5 cases (55.6%)", three$setCalculations$content, fixed = TRUE), TRUE)
check("any set = seven cases", grepl("at least one selected set:</strong> 7 cases (77.8%)", three$setCalculations$content, fixed = TRUE), TRUE)
check("exclusive A = two cases", grepl("2 cases (22.2%) met only A (Y)", three$reportSentences$content, fixed = TRUE), TRUE)
vo <- obj("venn", x, var1 = "A", var2 = "B", var3 = "C", var1true = "Y", var2true = "Y",
          var3true = "Y", regionLabels = "both", show_upsetR = TRUE, show_complexUpset = TRUE,
          show_ggVennDiagram = TRUE, showAnnotations = TRUE)
pv <- vo$.__enclos_env__$private
st <- vo$results$plotGgVennDiagram$state
gp <- pv$.plotGgVennDiagramHelper(pv$.membershipRows(st), st$names, list(), list(), st$labels)
regions <- Filter(function(ly) is.data.frame(ly$data) && "percent" %in% names(ly$data), gp$layers)[[1]]$data
check("exclusive region B and C without A", regions$count[regions$id == "2/3"], 3)
check("advanced region denominator includes all-negative", regions$percent[regions$id == "2/3"], "33.3%")
for (nm in c("plotGgvenn","plotGgVennDiagram","plotUpsetR","plotComplexUpset")) {
  drawn <- pv[[paste0(".",nm)]](vo$results[[nm]], ggtheme = list(), theme = list())
  check(nm, drawn, TRUE, "callback")
}
nan_df <- data.frame(A = factor(c("Y","N","N","Y","NaN",NA)), B = factor(c("N","N","Y","Y","Y","N")))
for (sel in c("Y","NaN")) {
  v <- venn(nan_df, "A", sel, "B", "Y", var3true = NULL, var4true = NULL, var5true = NULL,
            var6true = NULL, var7true = NULL)
  check(paste("literal factor label NaN, positive level",sel), v$summary$asDF$totalCount[1], sum(complete.cases(nan_df)), "edge")
}
num_df <- data.frame(A = c(1, 0, 1, NaN), B = c("Y","N","Y","Y"))
for (sel in c("1","NaN")) {
  v <- tryCatch(venn(num_df, "A", sel, "B", "Y", var3true = NULL, var4true = NULL, var5true = NULL,
                      var6true = NULL, var7true = NULL, showMembershipTable = TRUE),
                error = function(e) e)
  if (inherits(v, "error")) {
    cat(conditionMessage(v), "\n")
    check("numeric NaN absent level rejected", sel, "NaN", "edge")
  } else {
    print(v$summary$asDF)
    print(v$membershipTable$asDF)
    check(paste("numeric NaN excluded, positive level",sel), v$membershipTable$asDF$Row,
          which(complete.cases(num_df)), "edge")
  }
}
cat("SUMMARY\n")
print(with(checks, table(analysis, ok)))
print(with(checks, table(category, ok)))
cat("Total", nrow(checks), "passes", sum(checks$ok), "discrepancies", sum(!checks$ok), "\n")
write.csv(checks, "display-checks.csv", row.names = FALSE)
if (any(!checks$ok)) quit(status = 1L)
