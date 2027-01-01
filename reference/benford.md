# Benford Analysis

Compares the leading digits of a positive numeric variable against
Benford's Law, using a chi-square goodness-of-fit test, the Mantissa Arc
Test and Nigrini's MAD conformity classification. The assessment
requires a span of at least two orders of magnitude, at least 100
observations and an expected count of at least one in every digit bin.
With sparse bins the approximate chi-square p-value is descriptive only.
MAD labels inform the assessment only when their cut-offs exceed
sampling noise. A departure does not identify a cause.

## Usage

``` r
benford(
  data,
  var = NULL,
  digits = 2,
  showReport = FALSE,
  showDetails = FALSE,
  showAbout = FALSE,
  showGuidelines = FALSE
)
```

## Arguments

- data:

  The data as a data frame.

- var:

  a string naming the variable from `data` that contains the continuous
  values used for the report

- digits:

  Number of first digits to analyze (default: 2). Limited to 1-3 digits;
  Nigrini (2012, Table 7.1) defines MAD conformity cut-offs for 1, 2,
  and 3 leading digits.

- showReport:

  If TRUE, write the result in one sentence, with what to consider next.

- showDetails:

  If TRUE, also show the results as plain text. It repeats the values of
  the tables.

- showAbout:

  If TRUE, explain Benford's Law, the tests and the wording of the
  assessment.

- showGuidelines:

  If TRUE, list what the data should fulfil and how to choose the number
  of digits.

## Value

A results object containing:

|                             |     |     |     |     |                |
|-----------------------------|-----|-----|-----|-----|----------------|
| `results$welcome`           |     |     |     |     | a html         |
| `results$summary`           |     |     |     |     | a table        |
| `results$digitDistribution` |     |     |     |     | a table        |
| `results$binMembership`     |     |     |     |     | a table        |
| `results$plot`              |     |     |     |     | an image       |
| `results$reportSentence`    |     |     |     |     | a html         |
| `results$text`              |     |     |     |     | a preformatted |
| `results$text2`             |     |     |     |     | a preformatted |
| `results$explanation`       |     |     |     |     | a html         |
| `results$todo`              |     |     |     |     | a html         |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$summary$asDF`

`as.data.frame(results$summary)`

## Examples

``` r
if (FALSE) { # \dontrun{
# Example screen on 300 positive survival times in months.
# Follow-up limits and rounding can influence the leading digits.
data("sarcoma_ihc_data", package = "ClinicoPathDescriptives")
benford(data = sarcoma_ihc_data, var = "Overall_Survival_Months")
} # }
```
