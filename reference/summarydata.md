# Summary of Continuous Variables

Generate unweighted per-row descriptive statistics (mean, standard
deviation, median, interquartile range, and observed minimum/maximum)
and distribution plots for continuous variables, with optional Type-1
distribution diagnostics (Shapiro-Wilk test, skewness, kurtosis), 1.5 x
IQR outlier screening, and draft statistical summary sentences.

## Usage

``` r
summarydata(
  data,
  vars = NULL,
  distr = FALSE,
  decimal_places = 2,
  outliers = FALSE,
  report_sentences = FALSE,
  show_guidance = FALSE,
  distribution_plots = TRUE,
  summary_text = FALSE,
  styledTable = FALSE
)
```

## Arguments

- data:

  The data as a data frame.

- vars:

  A character vector naming the numeric variables from `data` to
  summarize. At least one selected numeric variable must contain an
  observed value. With no variables selected (`vars = NULL`, the
  default) the welcome instructions are shown.

- distr:

  If TRUE, a table with the Shapiro-Wilk test, skewness and kurtosis of
  each variable is added. The summary sentences then include them too.

- decimal_places:

  Has no effect; kept so that existing scripts and saved analyses load.
  The tables follow jamovi's number format, and the sentences choose
  their decimals from the data.

- outliers:

  If TRUE, flag observations outside the 1.5 x IQR fences as potential
  outliers. Helpful for quality control and identifying possible data
  entry errors or genuine extreme values that need contextual review.

- report_sentences:

  If TRUE, generate draft statistical sentences that include sample size
  and missingness. Add measurement units, the study population, the time
  point, and missing-data handling before using the text in a manuscript
  or clinical document.

- show_guidance:

  If TRUE, show the clinical interpretation guide, methodological
  explanation, and statistical glossary. These panels provide general
  educational guidance and do not establish clinical reference
  intervals.

- distribution_plots:

  If TRUE (the default), draw a small histogram of each variable, with a
  dashed line at its median.

- summary_text:

  If TRUE, describe each variable in one sentence. The sentences repeat
  the values of the tables.

- styledTable:

  If TRUE, also show a formatted summary table with a small plot of each
  variable, below the standard table.

## Value

A results object containing:

|                                  |     |     |     |     |          |
|----------------------------------|-----|-----|-----|-----|----------|
| `results$todo`                   |     |     |     |     | a html   |
| `results$statistics`             |     |     |     |     | a table  |
| `results$distribution`           |     |     |     |     | a table  |
| `results$distributionPlots`      |     |     |     |     | an image |
| `results$text`                   |     |     |     |     | a html   |
| `results$text1`                  |     |     |     |     | a html   |
| `results$clinicalInterpretation` |     |     |     |     | a html   |
| `results$aboutAnalysis`          |     |     |     |     | a html   |
| `results$outlierReport`          |     |     |     |     | a html   |
| `results$reportSentences`        |     |     |     |     | a html   |
| `results$glossary`               |     |     |     |     | a html   |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$statistics$asDF`

`as.data.frame(results$statistics)`

## Examples

``` r
if (FALSE) { # \dontrun{
data(histopathology)

# Descriptive statistics for two continuous variables
summarydata(data = histopathology, vars = c("Age", "OverallTime"))

# Add Shapiro-Wilk, skewness and kurtosis diagnostics
summarydata(data = histopathology, vars = "Age", distr = TRUE)
} # }
```
