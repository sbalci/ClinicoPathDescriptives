# Summarizing Clinicopathological Data

This vignette focuses on the functions that generate tables and textual
summaries.

``` r

library(ClinicoPathDescriptives)
data(histopathology)
```

## Continuous Variables

[`summarydata()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/summarydata.md)
provides descriptive statistics (mean, median, quartiles) for numeric
variables. Beyond `vars` it accepts `distr`, `outliers`,
`report_sentences`, `show_guidance`, `distribution_plots` (on by
default), `summary_text` and `styledTable`.

``` r

summarydata(
  data = histopathology,
  vars = c("Age", "OverallTime"),  # `vars` is restricted to numeric variables
  distr = TRUE
)
```

## Categorical Variables

[`reportcat()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/reportcat.md)
summarizes categorical variables with counts and percentages. Its `vars`
argument only accepts categorical variables, so use `Grade_Level`
(character) rather than `Grade` (numeric). The frequency table is the
default output. Text summaries, report sentences and a styled table are
added with options such as `showSummaries`, `showReportSentences` and
`styledTable`.

``` r

reportcat(
  data = histopathology,
  vars = c("Sex", "Grade_Level")
)
```

## Cross Tables

Use
[`crosstable()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/crosstable.md)
to create cross tabulations with statistical tests. The `group` argument
defines the column variable and must be categorical. Styles (`sty`) are
`arsenal`, `finalfit`, `gtsummary` (default), `nejm`, `lancet` and
`hmisc`. In `arsenal` and `finalfit`, `cont` selects a summary and test.
In `gtsummary`, it changes the display while the continuous test remains
rank-based. A requested chi-square test can switch to Fisher’s exact
test in `gtsummary` when expected counts are sparse. The three journal
layouts apply their own tests. See [Cross
Tables](https://www.serdarbalci.com/ClinicoPathDescriptives/articles/09-crosstable.md)
for details.

``` r

crosstable(
  data = histopathology,
  vars = c("Sex", "Age"),
  group = "PreinvasiveComponent",
  sty = "arsenal",
  excl = TRUE,
  cont = "mean",   # mean (ANOVA) | median (Kruskal-Wallis)
  pcat = "chisq"   # chisq | fisher
)
```

## Table One for Publications

[`tableone()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/tableone.md)
creates publication-ready tables of baseline characteristics for the
whole cohort (no grouping, no p-values). `sty` selects the layout: `t1`
= Standard medical format (default), `t2` = Publication-ready
descriptives, `t3` = Comprehensive descriptive table, `t4` = Simple
frequency tables.

``` r

tableone(
  data = histopathology,
  vars = c("Sex", "PreinvasiveComponent", "LVI", "PNI", "Grade_Level", "Age"),
  sty = "t3",
  excl = TRUE
)
```

These functions return results objects. Native tables can be converted
to data frames with `$asDF` (for example
`summarydata(...)$statistics$asDF`). The styled tables are HTML and are
read with `$content`. They are filled only with `styledTable = TRUE`.
