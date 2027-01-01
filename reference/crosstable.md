# Cross Tables

Generate publication-ready cross tables comparing continuous and
categorical variables across groups in six styles (Comprehensive
comparison, Clinical summary, Publication-ready, NEJM, Lancet, and
Quartile summary) with style-appropriate hypothesis tests (chi-square,
Fisher's exact, ANOVA, Kruskal-Wallis, Wilcoxon rank-sum, and rank-based
F), optional multiple-testing correction in Publication-ready style
(Bonferroni, Holm, Benjamini-Hochberg, Benjamini-Yekutieli), unweighted
two-group standardized mean differences, plain-language summaries, and
data-quality warnings. The result is a jamovi table; a styled version of
the same table can be added below it. Runs unweighted per row assuming
independent observations (dataset weights are not applied; clustered
multi-core or repeated-measure data require patient-level aggregation or
mixed-effects models).

## Usage

``` r
crosstable(
  data,
  vars = NULL,
  group = NULL,
  sty = "gtsummary",
  excl = FALSE,
  cont = "mean",
  pcat = "chisq",
  p_adjust = "none",
  showSMD = FALSE,
  showSummary = FALSE,
  styledTable = FALSE
)
```

## Arguments

- data:

  The data as a data frame.

- vars:

  The variable(s) that will appear as rows in the cross table.

- group:

  The variable that will appear as columns (groups) in the table.

- sty:

  Table style. "arsenal", "finalfit" and "gtsummary" honour the test and
  statistic options below. "nejm", "lancet" and "hmisc" apply their own
  built-in tests and hold the same values: the lower quartile, median
  and upper quartile of continuous variables, the proportion and count
  of categorical ones, and the test statistic. They differ in the look
  of the styled table only (see styledTable). P-value adjustment is
  available in "gtsummary" only.

- excl:

  Exclude rows with missing values.

- cont:

  Summary shown for continuous variables. In the arsenal and finalfit
  styles this also selects the test (ANOVA for "mean", Kruskal-Wallis
  for "median"). In the gtsummary style it changes the displayed
  statistic only, because gtsummary always tests continuous variables
  with a rank-based test.

- pcat:

  Test used for categorical variables. Applied by the arsenal, finalfit
  and gtsummary styles; the nejm, lancet and hmisc styles use their own
  built-in tests. With "chisq" the gtsummary style still switches to
  Fisher's exact test automatically when an expected cell count falls
  below 5. On 2x2 tables "chisq" means Yates' continuity-corrected
  chi-square in the finalfit style and the uncorrected Pearson
  chi-square in the arsenal and gtsummary styles, so those p-values
  differ between styles.

- p_adjust:

  Method for adjusting p-values for multiple comparisons across
  variables. Only available with the Publication-ready table style,
  which then shows the adjusted values in a column of their own.

- showSMD:

  Add an unweighted standardized mean difference (SMD) table comparing
  the two groups for each variable - a standard balance diagnostic for
  matched or randomized cohorts. Requires exactly two groups; dataset
  weights are not applied. \|SMD\| \< 0.1 conventionally indicates
  negligible imbalance (Austin, 2009).

- showSummary:

  Add a copy-ready paragraph below the table naming the sample size, the
  groups, the tests the chosen style applied and the variables that
  differed at p \< 0.05 (adjusted p \< 0.05 for Bonferroni/Holm or q \<
  0.05 for BH/BY when a p-value adjustment is applied in the gtsummary
  style).

- styledTable:

  Add the styled version of the table below the jamovi table, in the
  layout of the chosen style. It holds the same values with a fixed
  number format.

## Value

A results object containing:

|                             |     |     |     |     |                |
|-----------------------------|-----|-----|-----|-----|----------------|
| `results$todo`              |     |     |     |     | a html         |
| `results$todo2`             |     |     |     |     | a html         |
| `results$arsenalTable`      |     |     |     |     | a table        |
| `results$tablestyle1`       |     |     |     |     | a html         |
| `results$finalfitTable`     |     |     |     |     | a table        |
| `results$tablestyle2`       |     |     |     |     | a html         |
| `results$gtsummaryTable`    |     |     |     |     | a table        |
| `results$tablestyle3`       |     |     |     |     | a html         |
| `results$tangramTable`      |     |     |     |     | a table        |
| `results$tablestyle4`       |     |     |     |     | a html         |
| `results$summary`           |     |     |     |     | a html         |
| `results$qvalueExplanation` |     |     |     |     | a html         |
| `results$smdTable`          |     |     |     |     | a table        |
| `results$notes`             |     |     |     |     | a preformatted |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$arsenalTable$asDF`

`as.data.frame(results$arsenalTable)`

## Examples

``` r
if (FALSE) { # \dontrun{
# Age and Sex compared across treatment groups
crosstable(
    data = histopathology,
    vars = vars(Age, Sex),
    group = "Group",
    sty = "gtsummary")
} # }
```
