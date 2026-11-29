# Benford Analysis

Compares the leading digits of a positive numeric variable against
Benford's Law, using a chi-square goodness-of-fit test, the Mantissa Arc
Test and Nigrini's MAD conformity classification. The MAD classification
is reported only when the sample is large enough for its cut-offs to
exceed sampling noise; otherwise the chi-square test carries the
finding. Benford's Law applies to data spanning at least two orders of
magnitude. The analysis reports whether a departure from the expected
leading-digit frequencies was detected; it does not identify a cause.

## Usage

``` r
benford(data, var = NULL, digits = 2)
```

## Arguments

- data:

  The data as a data frame.

- var:

  a string naming the variable from `data` that contains the continuous
  values used for the report

- digits:

  Number of first digits to analyze (default: 2). Limited to 1-3 digits;
  the benford.analysis package does not provide a MAD conformity
  classification beyond 3 digits.

## Value

A results object containing:

|                          |     |     |     |     |                |
|--------------------------|-----|-----|-----|-----|----------------|
| `results$welcome`        |     |     |     |     | a html         |
| `results$notices`        |     |     |     |     | a preformatted |
| `results$explanation`    |     |     |     |     | a html         |
| `results$dataWarning`    |     |     |     |     | a html         |
| `results$summary`        |     |     |     |     | a table        |
| `results$todo`           |     |     |     |     | a html         |
| `results$text`           |     |     |     |     | a preformatted |
| `results$text2`          |     |     |     |     | a preformatted |
| `results$reportSentence` |     |     |     |     | a html         |
| `results$plot`           |     |     |     |     | an image       |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$summary$asDF`

`as.data.frame(results$summary)`

## Examples

``` r
if (FALSE) { # \dontrun{
# Leading-digit screen on cardiac troponin: 400 patients,
# 0.005 to 8.96 ng/mL, spanning 3.3 orders of magnitude. At the
# default 2-digit setting Nigrini's MAD cut-off is not usable
# below n = 5204, so the chi-square goodness-of-fit test carries
# the finding here (p = 0.70; no departure detected).
# benford(
#     data = timeroc_cardiovascular_risk,
#     var = "troponin_level")
} # }
```
