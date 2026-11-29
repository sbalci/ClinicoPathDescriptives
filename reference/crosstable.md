# Cross Tables

Function for making Cross Tables with multiple table styles.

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
  showSummary = FALSE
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
  statistic options below; "nejm", "lancet" and "hmisc" are tangram
  layouts that apply their own built-in tests. P-value adjustment is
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
  variables. Only available with gtsummary table style.

- showSMD:

  Add a standardized mean difference (SMD) column comparing the groups
  for each variable - the standard balance diagnostic for matched,
  weighted, or propensity cohorts. Requires exactly two groups. \|SMD\|
  \< 0.1 conventionally indicates negligible imbalance.

- showSummary:

  Add a copy-ready paragraph below the table naming the sample size, the
  groups, the tests the chosen style applied and the variables that
  differed at p \< 0.05 (q \< 0.05 when a p-value adjustment is applied
  in the gtsummary style).

## Value

A results object containing:

|                             |     |     |     |     |                |
|-----------------------------|-----|-----|-----|-----|----------------|
| `results$notices`           |     |     |     |     | a preformatted |
| `results$errorNotice`       |     |     |     |     | a html         |
| `results$dataQualityNotice` |     |     |     |     | a html         |
| `results$subtitle`          |     |     |     |     | a preformatted |
| `results$todo`              |     |     |     |     | a html         |
| `results$todo2`             |     |     |     |     | a html         |
| `results$tablestyle1`       |     |     |     |     | a html         |
| `results$tablestyle2`       |     |     |     |     | a html         |
| `results$tablestyle3`       |     |     |     |     | a html         |
| `results$tablestyle4`       |     |     |     |     | a html         |
| `results$summary`           |     |     |     |     | a html         |
| `results$qvalueExplanation` |     |     |     |     | a html         |
| `results$testInformation`   |     |     |     |     | a html         |
| `results$smdTable`          |     |     |     |     | a table        |
| `results$notes`             |     |     |     |     | a preformatted |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$smdTable$asDF`

`as.data.frame(results$smdTable)`

## Details

Currently implemented features:

- Multiple table styles (arsenal, finalfit, gtsummary, NEJM, Lancet,
  hmisc)

- Test selection (chi-square, Fisher's exact, ANOVA, Kruskal-Wallis;
  which one applies depends on the table style and on whether means or
  medians are shown)

- Multiple testing correction (Bonferroni, Holm, Benjamini-Hochberg,
  Benjamini-Yekutieli)

- Variable name safety (special characters, spaces)

- Data quality validation warnings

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
