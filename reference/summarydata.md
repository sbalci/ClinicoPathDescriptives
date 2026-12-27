# Summary of Continuous Variables

Generate unweighted per-row descriptive statistics (mean, standard
deviation, median, interquartile range, and observed minimum/maximum)
and a visual summary table for continuous variables, with optional
Type-1 distribution diagnostics (Shapiro-Wilk test, skewness, kurtosis),
1.5 x IQR outlier screening, and draft statistical summary sentences.

## Usage

``` r
summarydata(
  data,
  vars = NULL,
  distr = FALSE,
  decimal_places = 2,
  outliers = FALSE,
  report_sentences = FALSE,
  show_guidance = FALSE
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

  If TRUE, additional distribution diagnostics (Shapiro-Wilk test,
  skewness, and kurtosis) will be computed and explained.

- decimal_places:

  Decimal places for measurements in the text and visual summary.
  Skewness and kurtosis retain at least two decimal places. The native
  statistics table stores unrounded values for copying and export.
  Default of 2 is a general-purpose starting value; adjust to match
  measurement precision (typically one decimal place beyond raw
  measurements). Governs the text summary, the skewness and kurtosis
  values, the visual summary table, the outlier report and the draft
  statistical summary. P-values are normally shown to 3 decimal places;
  additional digits are retained near 0.05 when needed to preserve the
  test decision.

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

## Value

A results object containing:

|                                  |     |     |     |     |         |
|----------------------------------|-----|-----|-----|-----|---------|
| `results$todo`                   |     |     |     |     | a html  |
| `results$text`                   |     |     |     |     | a html  |
| `results$statistics`             |     |     |     |     | a table |
| `results$text1`                  |     |     |     |     | a html  |
| `results$clinicalInterpretation` |     |     |     |     | a html  |
| `results$aboutAnalysis`          |     |     |     |     | a html  |
| `results$outlierReport`          |     |     |     |     | a html  |
| `results$reportSentences`        |     |     |     |     | a html  |
| `results$glossary`               |     |     |     |     | a html  |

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
