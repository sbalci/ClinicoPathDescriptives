# Table One

Generate an overall-cohort descriptive Table One for clinicopathological
research. Four output styles are available. This analysis does not
stratify by group or compute p-values, confidence intervals or
standardized mean differences. Each row is treated as one case; check
for repeated records before interpreting counts as patients.

## Usage

``` r
tableone(
  data,
  vars = NULL,
  sty = "t1",
  excl = FALSE,
  showSummary = FALSE,
  showAbout = FALSE,
  showReportSentence = FALSE,
  nonnormal = FALSE
)
```

## Arguments

- data:

  The input data as a data frame with scalar columns. Selected matrix,
  array and list columns are rejected before data selection. Frequency
  weights, when supplied by jamovi, represent replicated rows rather
  than unique patients or a complex survey design.

- vars:

  A set of variable names from `data` to include in the Table One.
  Supports numeric and integer measurements, factors (including ordered
  factors), character and logical variables. Date, date-time, duration
  and other custom storage classes are omitted with an explanation
  before missing-value exclusion. Convert these to explicitly defined
  numeric measurements or factors first. An empty selection displays
  instructions. Actual NA factor levels are normalized to missing values
  before exclusion and tabulation; literal text categories such as NA or
  Unknown remain unchanged.

- sty:

  Specify the descriptive table style using "t1", "t2", "t3", or "t4".
  "t1" (Standard medical format; tableone) reports mean (SD), or median
  (Q1, Q3) when nonnormal is TRUE, and categorical N (percent); only the
  second level of binary factors is displayed. "t2" (Publication-ready
  descriptives; gtsummary) reports median (Q1, Q3) for continuous
  variables and may treat numeric variables with fewer than 10 distinct
  values as categorical. "t3" (Comprehensive descriptive table; arsenal)
  reports mean (SD) and range. "t4" (Simple frequency tables; janitor)
  tabulates factors, characters and logicals with at most 20 recorded
  categories; numeric measurements are skipped. Convert numeric category
  codes with factor() before using "t4". Omitted variables do not enter
  listwise exclusion or supplementary summaries. Dichotomous "t2" rows
  explicitly name the counted level. "t4" does not display unused factor
  levels.

- excl:

  Exclude every case missing any variable included in the selected table
  style (listwise deletion). All retained variables then use the same
  complete-case denominator. All-missing and otherwise omitted variables
  do not cause case exclusion. No imputation is performed.

- showSummary:

  Show detailed summary including sample size, missing data patterns,
  and data quality metrics.

- showAbout:

  Show educational content explaining Table One, when to use it, and how
  to interpret results.

- showReportSentence:

  Generate a copy-ready sentence summarizing the table for manuscript
  reporting.

- nonnormal:

  Applies only to the 'tableone' style. When TRUE, continuous variables
  are summarized as median (Q1, Q3) instead of mean (SD), which is the
  appropriate summary for right-skewed measurements such as Ki-67 index,
  tumor size or marker concentrations. Categorical variables are
  unaffected.

## Value

A results object containing:

|                          |     |     |     |     |                |
|--------------------------|-----|-----|-----|-----|----------------|
| `results$todo`           |     |     |     |     | a html         |
| `results$assumptions`    |     |     |     |     | a html         |
| `results$tablestyle1`    |     |     |     |     | a preformatted |
| `results$tablestyle2`    |     |     |     |     | a html         |
| `results$tablestyle3`    |     |     |     |     | a html         |
| `results$frequencyTable` |     |     |     |     | a table        |
| `results$reportSentence` |     |     |     |     | a html         |
| `results$summary`        |     |     |     |     | a html         |
| `results$about`          |     |     |     |     | a html         |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$frequencyTable$asDF`

`as.data.frame(results$frequencyTable)`

## Examples

``` r
if (FALSE) { # \dontrun{
data(histopathology)

# Standard Table One: mean (SD) for the numeric Age,
# N (percent) for the categorical Sex and Grade_Level
tableone(
  data = histopathology,
  vars = vars(Sex, Grade_Level, Age),
  sty = "t1")

# Right-skewed measurements such as follow-up time are better
# summarised as median (Q1, Q3)
tableone(
  data = histopathology,
  vars = vars(Sex, Grade_Level, OverallTime),
  sty = "t1",
  nonnormal = TRUE)
} # }
```
