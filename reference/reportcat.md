# Summary of Categorical Variables

Summarizes categorical variables with counts, percentages of valid and
of all cases, and missing-value information. Results are given as
plain-language sentences for each variable, a category frequency table
and a compact summary table. Dataset weights are applied when present.

## Usage

``` r
reportcat(data, vars = NULL)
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

## Value

A results object containing:

|                           |     |     |     |     |         |
|---------------------------|-----|-----|-----|-----|---------|
| `results$todo`            |     |     |     |     | a html  |
| `results$clinicalSummary` |     |     |     |     | a html  |
| `results$aboutAnalysis`   |     |     |     |     | a html  |
| `results$assumptions`     |     |     |     |     | a html  |
| `results$text`            |     |     |     |     | a html  |
| `results$frequencies`     |     |     |     |     | a table |
| `results$text1`           |     |     |     |     | a html  |
| `results$reportSentences` |     |     |     |     | a html  |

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
