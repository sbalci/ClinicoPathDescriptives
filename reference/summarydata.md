# Summary of Continuous Variables

This module generates descriptive statistics for continuous variables.
It provides both a textual summary and a visually appealing summary
table. Optionally, you can enable distribution diagnostics to examine
normality, skewness, and kurtosis.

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
  summarize. Until at least one variable is selected, the analysis shows
  a welcome panel with instructions instead of results.

- distr:

  If TRUE, additional distribution diagnostics (Shapiro-Wilk test,
  skewness, and kurtosis) will be computed and explained.

- decimal_places:

  Number of decimal places to display for statistical measures. Default
  of 2 aligns with standard laboratory reporting. Governs the text
  summary, the skewness and kurtosis values, the visual summary table,
  the outlier report and the draft statistical summary. P-values are
  normally shown to 3 decimal places; additional digits are retained
  near 0.05 when needed to preserve the test decision.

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

|                                  |     |     |     |     |                |
|----------------------------------|-----|-----|-----|-----|----------------|
| `results$notices`                |     |     |     |     | a preformatted |
| `results$todo`                   |     |     |     |     | a html         |
| `results$text`                   |     |     |     |     | a html         |
| `results$text1`                  |     |     |     |     | a html         |
| `results$clinicalInterpretation` |     |     |     |     | a html         |
| `results$aboutAnalysis`          |     |     |     |     | a html         |
| `results$outlierReport`          |     |     |     |     | a html         |
| `results$reportSentences`        |     |     |     |     | a html         |
| `results$glossary`               |     |     |     |     | a html         |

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
