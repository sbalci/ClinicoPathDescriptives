# Use Rscript --vanilla verify.R [isolated-library] [output.csv].
# No working-tree code is sourced. R package version and namespace are checked.
args <- commandArgs(TRUE)
lib <- if (length(args)) args[[1L]] else Sys.getenv("CPD_LIB")
stopifnot(nzchar(lib), dir.exists(lib))
lib <- normalizePath(lib)
.libPaths(c(lib, .libPaths()))
library(ClinicoPathDescriptives)
stopifnot(packageVersion("ClinicoPathDescriptives") == "1.2.0")
ns <- asNamespace("ClinicoPathDescriptives")
stopifnot(identical(normalizePath(getNamespaceInfo(ns, "path")),
                    normalizePath(file.path(lib, "ClinicoPathDescriptives"))))
cat(R.version.string, "\n", getNamespaceInfo(ns, "path"), "\n")
options(sass.cache = FALSE, width = 150)
pdf(NULL)
set.seed(232323)
registry <- list()
ok <- function(test, passed, observed = "") {
  kind <- if (isTRUE(passed)) "PASS" else "FAIL"
  entry <- data.frame(test, kind, observed = paste(observed, collapse = " | "))
  registry[[length(registry) + 1L]] <<- entry
  cat(kind, test, entry$observed, "\n")
}
eq <- function(test, observed, expected, tol = 1e-10) {
  match <- isTRUE(all.equal(as.numeric(observed), as.numeric(expected), tolerance = tol))
  ok(test, match, if (match) "" else sprintf("observed %s vs expected %s",
     paste(signif(observed, 8), collapse = ", "), paste(signif(expected, 8), collapse = ", ")))
}
has <- function(s, pattern) grepl(pattern, as.character(s), fixed = TRUE)
txt <- function(s) trimws(gsub("[[:space:]]+", " ", gsub("<[^>]+>", " ", as.character(s))))
api <- function(n) get(n, envir = ns, inherits = FALSE)
# Distinct missing data patterns and an ordinal factor.
ds <- data.frame(Arm = factor(rep(c("A", "B"), each = 20)), Age = c(30:49, 34:53),
                 Sex = factor(c(rep("M", 12), rep("F", 8), rep("M", 5), rep("F", 15))),
                 Stage = ordered(rep(c("I", "II", "III"), length.out = 40)))
ds$Age[c(2, 3, 5, 26, 27, 40)] <- NA
ds$Sex[c(4, 5, 6, 28, 29)] <- NA
m <- matrix(c(50, 18, 11, 10, 29, 12, 18, 16, 26), nrow = 3, byrow = TRUE,
            dimnames = list(Grade = c("I", "II", "III"), Site = c("X", "Y", "Z")))
freq <- as.data.frame(as.table(m))
raw <- freq[rep(seq_len(nrow(freq)), freq$Freq), 1:2]
chisq_ref <- function(tab) {
  n <- sum(tab)
  e <- outer(rowSums(tab), colSums(tab)) / n
  chisq <- sum((tab - e)^2 / e)
  df <- prod(dim(tab) - 1)
  z <- (tab - e) / sqrt(e * outer(1 - rowSums(tab) / n, 1 - colSums(tab) / n))
  list(e = e, z = z, test = chisq, p = pchisq(chisq, df, lower.tail = FALSE),
       v = sqrt(chisq / (n * (min(dim(tab)) - 1))))
}
ref <- chisq_ref(m)
parts <- c(combn(3, 2, function(i) m[i, ], simplify = FALSE),
           combn(3, 2, function(i) m[, i], simplify = FALSE))
pair_p <- vapply(parts, function(x) chisq_ref(x)$p, numeric(1))
pair_v <- vapply(parts, function(x) chisq_ref(x)$v, numeric(1))
ch <- chisqposttest(freq, "Grade", "Site", "Freq", posthoc = "holm", exp = TRUE,
                    plot = TRUE, showDetailedTables = TRUE, showResiduals = TRUE,
                    exportResults = TRUE, showClinicalSummary = TRUE)
eq("chisqposttest Pearson", ch$chisqTable$asDF$value, ref$test)
eq("chisqposttest omnibus p", ch$chisqTable$asDF$p, ref$p)
eq("chisqposttest expected", ch$contingencyTable$asDF$expected, t(ref$e))
eq("chisqposttest adjusted residuals", ch$residualCells$asDF$residual, t(ref$z))
eq("chisqposttest plot cutoff", ch$plot$state$critical, qnorm(1 - .05 / (2 * length(m))))
eq("chisqposttest plot residuals", ch$plot$state$stdres, ref$z)
eq("chisqposttest pairwise p", ch$posthocTable$asDF$p, pair_p)
eq("chisqposttest Holm family", ch$posthocTable$asDF$padj, p.adjust(pair_p, "holm"))
eq("chisqposttest V at 3 display places", round(ch$posthocTable$asDF$effect_size, 3), round(pair_v, 3))
ok("chisqposttest clinical V", has(ch$clinicalSummary$content, sprintf("%.3f", ref$v)))
eq("chisqposttest pairwise observed cells", ch$pairwiseCells$asDF$observed,
   unlist(lapply(parts, t)))
for (method in c("fdr", "bonferroni")) {
  unagg <- chisqposttest(raw, "Grade", "Site", posthoc = method)
  eq(paste("chisqposttest individual rows", method), unagg$posthocTable$asDF$padj,
     p.adjust(pair_p, method))
}
eq("chisqposttest posthoc disabled",
   chisqposttest(raw, "Grade", "Site", posthoc = "none")$posthocTable$rowCount, 0)
invalid_freq <- freq
invalid_freq$Freq[1] <- 0.5
bad <- tryCatch(chisqposttest(invalid_freq, "Grade", "Site", "Freq"), error = identity)
ok("chisqposttest fractional counts rejected", inherits(bad, "error"))
dual <- data.frame(Grade = factor(c("I", "II", "I", "II")), Site = factor(c("A", "A", "B", "B")),
                   Cases = c(32L, 18L, 23L, 27L))
p100 <- chisq_ref(matrix(dual$Cases, 2))$p
dc <- chisqposttest(dual, "Grade", "Site", "Cases")
eq("chisqposttest counts only", dc$chisqTable$asDF$p, p100)
df <- chisqposttest(dual, "Grade", "Site", "Cases", testSelection = "fisher")
eq("chisqposttest exact", df$chisqTable$asDF$p, fisher.test(matrix(dual$Cases, 2))$p.value)
attr(dual, "jmv-weights") <- dual$Cases
attr(dual, "jmv-weights-name") <- "Cases"
dw <- chisqposttest(dual, "Grade", "Site")
eq("chisqposttest integer weights only", dw$chisqTable$asDF$p, p100)
db <- tryCatch(chisqposttest(dual, "Grade", "Site", "Cases"), error = identity)
if (inherits(db, "error")) {
  ok("chisqposttest no double weighting", has(tolower(conditionMessage(db)), "weight"), conditionMessage(db))
} else {
  n <- sum(db$contingencyTable$asDF$observed)
  ok("chisqposttest no double weighting", n == 100, sprintf("N %i, p %.10g vs N 100, p %.10g",
     n, db$chisqTable$asDF$p, p100))
}
edge <- dual
attr(edge, "jmv-weights") <- NULL
attr(edge, "jmv-weights-name") <- NULL
edge$Cases <- c(61L, 142L, 30L, 40L)
ce <- chisqposttest(edge, "Grade", "Site", "Cases", exportResults = TRUE)
ee <- ce$exportTable$asDF[3, ]
ok("chisqposttest export p below 0.05", !identical(ee$value, "0.0500"),
   c(ce$chisqTable$asDF$p, ee$value, ee$interpretation))
# Same object with changed frequency column, compared with fresh state.
hom <- freq
hom$Freq <- c(20, 20, 10, 0, 0, 10, 0, 0, 10)
opt <- api("chisqposttestOptions")$new(rows = "Grade", cols = "Site", counts = "Freq")
a <- api("chisqposttestClass")$new(options = opt, data = hom)
a$init()
invisible(a$run())
ok("chisqposttest homogeneous explanation initially present",
   nzchar(a$results$posthocTable$notes$homogeneous$note))
hom$Freq[] <- 10
a$.__enclos_env__$private$.data <- hom
invisible(a$run())
fresh <- chisqposttest(hom, "Grade", "Site", "Freq")
ok("chisqposttest clears homogeneous note on null association",
   identical(a$results$posthocTable$notes$homogeneous, fresh$posthocTable$notes$homogeneous),
   names(a$results$posthocTable$notes))
eq("chisqposttest nonsignificant omnibus gate", a$results$posthocTable$rowCount, 0)
# Continuous summaries and denominator logic.
d <- data.frame(Age = ds$Age, Lab = c(NA, 2:39, 200), Single = c(3, rep(NA, 39)))
s <- summarydata(d, names(d), distr = TRUE, outliers = TRUE, report_sentences = TRUE,
                 show_guidance = TRUE)
st <- s$statistics$asDF
for (x in names(d)) {
  y <- na.omit(d[[x]])
  row <- st[st$variable == x, ]
  eq(paste("summarydata", x, "valid missing mean SD and quantiles"),
     unlist(row[, -1L]), c(length(y), 40 - length(y), mean(y), sd(y), quantile(y, type = 7)))
}
age <- na.omit(d$Age)
dev <- age - mean(age)
mom <- mean(dev^3) / mean(dev^2)^1.5
kurt <- mean(dev^4) / mean(dev^2)^2
ok("summarydata type 1 moments",
   has(s$text$content, sprintf("skewness = %.2f; kurtosis = %.2f", mom, kurt)))
ok("summarydata Shapiro p", has(s$text$content, sprintf("%.3f", shapiro.test(age)$p.value)))
ok("summarydata IQR extreme", has(s$outlierReport$content, "200"))
simple <- summarydata(d, "Age", decimal_places = 0)
eq("summarydata rounding leaves estimates unchanged", simple$statistics$asDF$mean, mean(age))
ok("summarydata diagnostics disabled", !has(simple$text$content, "Shapiro"))
shift <- data.frame(low = rep((0:4)*2, 3))
shift$high <- 1e16 + shift$low
stopifnot(all(shift$high - 1e16 == shift$low))
ss <- summarydata(shift, c("low","high"), distr = TRUE)
eq("summarydata translation invariance SD", ss$statistics$asDF$sd[2], sd(shift$low))
ok("summarydata translation invariance moments",
   length(gregexpr("skewness = 0.00; kurtosis = 1.70", ss$text$content, fixed = TRUE)[[1]]) == 2L,
   txt(ss$text$content))
ok("summarydata translation invariance Shapiro inference",
   !has(ss$text$content, "not consistent with a normal distribution"),
   sprintf("Shapiro reference after subtracting offset %.7g", shapiro.test(shift$low)$p.value))
# Frequency labels and fractional weights.
r <- data.frame(Variable = factor(c("NA", " ", "A", "B", NA, "A", "Missing", "B")))
attr(r, "jmv-weights") <- c(1, 2, 3, 0, 0.5, 1, 0.5, NA)
rc <- reportcat(r, "Variable")
ct <- rc$frequencies$asDF
ct <- ct[match(c("A", "B", "NA", "Missing", "Missing (NA)"), ct$level), ]
eq("reportcat number contributing", ct$rows, c(2, 0, 1, 1, 2))
eq("reportcat fractional totals", ct$weight, c(4, 0, 1, .5, 2.5))
eq("reportcat valid percentages", ct$validPercent, c(4, 0, 1, .5, NA)/5.5)
eq("reportcat all percentages", ct$totalPercent, c(4, 0, 1, .5, 2.5)/8)
attr(r, "jmv-weights") <- NULL
ct <- reportcat(r, "Variable")$frequencies$asDF
eq("reportcat ordinary totals", sum(ct$rows), 8)
eq("reportcat unweighted recorded missing label", ct$rows[ct$level == "Missing"], 1)
eq("reportcat blank plus actual NA", ct$rows[ct$level == "Missing (NA)"], 2)
r0 <- data.frame(group = factor(c("A", "B", "B", NA)))
attr(r0, "jmv-weights") <- c(1, 0, 0, 0)
rr <- reportcat(r0, "group")
ok("reportcat limits completeness claim to positive weights",
   !has(rr$clinicalSummary$content, "No missing values in any of the selected variables"),
   txt(rr$clinicalSummary$content))
# Table One styles and listwise vs available-case handling.
vars <- c("Age","Sex","Stage")
t1 <- tableone(ds, c("Age", "Sex", "Stage"), sty = "t1", nonnormal = TRUE, showSummary = TRUE)
qi <- quantile(age, c(.25, .5, .75), type = 7)
ok("tableone type 7 median and quartiles", has(t1$tablestyle1$content,
   sprintf("%.2f [%.2f, %.2f]", qi[2], qi[1], qi[3])))
ok("tableone available-case factor denominator", has(t1$tablestyle1$content, "14 (40.0)"))
cc <- sum(complete.cases(ds))
ok("tableone original complete count", has(txt(t1$summary$content), sprintf("%d (75.0%%)", cc)))
t2 <- tableone(ds, c("Age", "Sex", "Stage"), sty = "t2")
ok("tableone publication style missing", has(txt(t2$tablestyle2$content), "Unknown 6"))
t3 <- tableone(ds, c("Age", "Sex", "Stage"), sty = "t3")
ok("tableone comprehensive mean and SD", has(txt(t3$tablestyle3$content),
   sprintf("%.2f (%.2f)", mean(age), sd(age))))
t4 <- tableone(ds, c("Age", "Sex", "Stage"), sty = "t4")
ft <- t4$frequencyTable$asDF
row <- ft[ft$variable == "Sex" & ft$level == "M",]
eq("tableone total and valid percentages", c(row$n, row$percent, row$validPercent),
   c(14, 14/40, 14/35))
t4c <- tableone(ds, c("Age", "Sex", "Stage"), sty = "t4", excl = TRUE)
eq("tableone omission before listwise exclusion",
   t4c$frequencyTable$asDF$n[t4c$frequencyTable$asDF$level == "Total"], c(35,35))
t1c <- tableone(ds, c("Age", "Sex", "Stage"), sty = "t1", excl = TRUE, showSummary = TRUE)
ok("tableone listwise exclusion", has(t1c$summary$content, paste("Final N =", cc)))
tw <- tableone(dual, c("Grade", "Site"), showSummary = TRUE)
ok("tableone distinguishes original and expanded N", !has(txt(tw$summary$content),
   "Original dataset: 100 cases"), txt(tw$summary$content))
# Cross Tables use per-variable or common complete cases depending on excl.
xx <- crosstable(ds, c("Age", "Sex", "Stage"), "Arm", sty = "finalfit", showSMD = TRUE, showSummary = TRUE)
ff <- xx$finalfitTable$asDF
xg <- split(ds$Age, ds$Arm)
mx <- vapply(xg, mean, numeric(1), na.rm = TRUE)
vx <- vapply(xg, var, numeric(1), na.rm = TRUE)
eq("crosstable numerical SMD", xx$smdTable$asDF$smd[1], -diff(mx)/sqrt(mean(vx)))
p <- prop.table(table(ds$Sex, ds$Arm), 2)[1, ]
eq("crosstable binary SMD", xx$smdTable$asDF$absSMD[2], abs(diff(p))/sqrt(mean(p*(1-p))))
q <- prop.table(table(ds$Stage, ds$Arm), 2)
S <- (diag(q[,1]) - tcrossprod(q[,1]) + diag(q[,2]) - tcrossprod(q[,2]))/2
D <- q[,1] - q[,2]
eq("crosstable multinomial SMD via full constrained covariance", xx$smdTable$asDF$absSMD[3],
   sqrt(drop(crossprod(D, solve(S + 1, D)))))
eq("crosstable pooled t equivalence", ff$p[match("Age", ff$label)],
   t.test(Age ~ Arm, data = ds, var.equal = TRUE)$p.value)
eq("crosstable Yates correction", ff$p[match("Sex",ff$label)],
   chisq.test(table(ds$Sex, ds$Arm), correct = TRUE)$p.value)
xm <- crosstable(ds, c("Age", "Sex", "Stage"), "Arm", sty = "finalfit", cont = "median", pcat = "fisher", excl = TRUE)
fm <- xm$finalfitTable$asDF
dd <- na.omit(ds)
eq("crosstable complete cases rank test", fm$p[match("Age", fm$label)],
   kruskal.test(Age ~ Arm, data = dd)$p.value)
eq("crosstable complete cases exact", fm$p[match("Sex",fm$label)],
   fisher.test(table(dd$Sex, dd$Arm))$p.value)
pa <- chisq.test(table(ds$Sex, ds$Arm), correct = FALSE)$p.value
xa <- crosstable(ds, c("Age", "Sex", "Stage"), "Arm", sty = "arsenal")
ok("crosstable uncorrected Pearson", has(txt(xa$tablestyle1$content), sprintf("%.3f", pa)))
xg <- crosstable(ds, c("Age", "Sex", "Stage"), "Arm", sty = "gtsummary", p_adjust = "holm", showSummary = TRUE)
pvals <- c(wilcox.test(Age ~ Arm, data = ds)$p.value, pa,
           chisq.test(table(ds$Stage,ds$Arm))$p.value)
ok("crosstable Holm across variables",
   all(vapply(p.adjust(pvals, "holm"), function(p) has(txt(xg$tablestyle3$content),
     sprintf("%.3f", p)), logical(1))), txt(xg$tablestyle3$content))
for (style in c("nejm","lancet","hmisc")) {
  xx <- crosstable(ds, c("Age", "Sex", "Stage"), "Arm", sty = style, showSummary = TRUE)
  xx_txt <- txt(xx$tablestyle4$content)
  rank_p <- anova(lm(rank(Age, na.last = "keep") ~ Arm, data = ds))[["Pr(>F)"]][1]
  ok(paste("crosstable", style, "rank F and Pearson"),
     has(xx_txt, sprintf("%.2f", rank_p)) && has(xx_txt, sprintf("%.2f", pa)))
}
dd <- ds
dd$y <- factor(rep(c("B","(Missing)",NA,"(Missing)","A"),8))
xx <- crosstable(dd,"y","Arm",sty = "gtsummary")
xxtxt <- txt(xx$tablestyle3$content)
ok("crosstable distinguishes recorded (Missing) and NA",
   length(gregexpr("(Missing)", xxtxt, fixed = TRUE)[[1]]) == 1L, xxtxt)
# Syntax generation and configured class instantiation are separate from numerical checks.
for (n in c("crosstable","tableone","summarydata","reportcat","chisqposttest")) {
  opt <- switch(n, crosstable = list(vars = c("Age","Sex"),group = "Arm",sty = "finalfit",showSMD = TRUE),
        tableone = list(vars = c("Age","Sex"), sty = "t4"),
        summarydata = list(vars = "Age",decimal_places = 5L),reportcat = list(vars = "Sex"),
        chisqposttest = list(rows = "Sex",cols = "Arm",exp = TRUE))
  oo <- do.call(api(paste0(n,"Options"))$new, opt)
  bb <- api(paste0(n,"Class"))$new(options = oo, data = ds)
  bb$init()
  code <- bb$asSource()
  ok(paste(n,"syntax names module and selected arguments"),
     startsWith(code,paste0("ClinicoPathDescriptives::", n, "(")) &&
       all(names(opt) %in% names(as.list(parse(text = code)[[1]]))))
}
dev.off()
res <- do.call(rbind, registry)
write.csv(res, if (length(args)>1) args[[2]] else "results.csv", row.names = FALSE)
print(table(res$kind))
if (any(res$kind != "PASS")) quit(status = 1L)
