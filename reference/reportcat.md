# Summary of Categorical Variables

Summarizes categorical variables with counts, percentages of valid and
of all cases, and missing-value information in a category frequency
table. Sentences for each variable, a clinical interpretation, report
sentences, guidance and a styled table are optional. Dataset weights are
applied when present.

## Usage

``` r
reportcat(
  data,
  vars = NULL,
  showSummaries = FALSE,
  showInterpretation = FALSE,
  showReportSentences = FALSE,
  showAssumptions = FALSE,
  showAbout = FALSE,
  styledTable = FALSE
)
```

## Arguments

- data:

  The data as a data frame.

- vars:

  Select the variables from your data frame that you wish to summarize.
  Only categorical variables (nominal, ordinal, or factors) are allowed.
  Note: from R, the generated wrapper coerces non-factor columns with
  as.factor(); pass factor or character columns rather than continuous
  numeric measurements. Passing vars = NULL displays the welcome panel.

- showSummaries:

  If TRUE, describe each variable in sentences. They repeat the values
  of the frequency table.

- showInterpretation:

  If TRUE, summarize how complete the selected variables are and how the
  results can be used.

- showReportSentences:

  If TRUE, write one sentence per variable, with its most frequent
  category, for a report or manuscript.

- showAssumptions:

  If TRUE, list what the data should fulfil and which rules of thumb are
  used. Problems found in the data are reported as warnings in any case.

- showAbout:

  If TRUE, explain what the analysis does and when to use it.

- styledTable:

  If TRUE, also show a formatted summary table with a small bar for each
  variable, below the standard table.

## Value

A results object containing:

|                           |     |     |     |     |         |
|---------------------------|-----|-----|-----|-----|---------|
| `results$todo`            |     |     |     |     | a html  |
| `results$frequencies`     |     |     |     |     | a table |
| `results$text`            |     |     |     |     | a html  |
| `results$clinicalSummary` |     |     |     |     | a html  |
| `results$reportSentences` |     |     |     |     | a html  |
| `results$assumptions`     |     |     |     |     | a html  |
| `results$text1`           |     |     |     |     | a html  |
| `results$aboutAnalysis`   |     |     |     |     | a html  |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$frequencies$asDF`

`as.data.frame(results$frequencies)`

## Examples

``` r
if (FALSE) { # \dontrun{
# Example usage:
data(reportcat_test)
reportcat(
  data = reportcat_test,
  vars = c("sex", "stage", "grade")
)
} # }
```
