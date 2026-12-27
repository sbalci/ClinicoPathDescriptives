# Single Variable Quality Check

Screens a single variable for data-quality problems before it is used in
analysis: completeness and the shape of its missingness, consensus
outlier detection (requires at least 4 complete values; at n = 10 or
more a point is flagged only when at least 2 capable methods agree;
below n = 10, or when fewer than 2 capable methods remain because
Z-score \|z\| \> 3 is unreachable below n = 11 and MAD is zero,
single-method flags are shown, labeled informative-only and excluded
from the grade; the MAD-based method is unavailable when the MAD is
zero), distribution summaries, duplicate or repeated values, and
optional plausibility checks for common clinical measurements (age,
weight, height, hemoglobin, creatinine). Reports a heuristic letter
grade with a transparent component-by-component penalty breakdown. The
grade uses rule-of-thumb thresholds and is not an externally validated
quality metric; treat it as a screening aid, not a verdict.

## Usage

``` r
checkdata(
  data,
  var = NULL,
  showOutliers = TRUE,
  showDistribution = FALSE,
  showDuplicates = FALSE,
  showPatterns = FALSE,
  rareCategoryThreshold = 5,
  clinicalValidation = TRUE,
  outlierTransform = "none",
  mcarTest = FALSE,
  cvMinMean = 0.01,
  showSummary = FALSE,
  showAbout = FALSE,
  showCaveats = FALSE
)
```

## Arguments

- data:

  The data as a data frame.

- var:

  The single variable to assess. Any type is accepted; numeric variables
  additionally receive outlier detection and the numeric distribution
  summary, while factor and character variables receive the categorical
  summary instead. Empty and whitespace-only labels count as missing.
  The literal label "NA" remains an observed category.

- showOutliers:

  Detect potential outliers using three methods - z-score (\|z\| \> 3,
  reachable from n = 11 by Shiffler's bound), the IQR fence (1.5 x IQR),
  and the modified Z-score (\|M\| \> 3.5, MAD-based) - and report points
  flagged by at least two of them (requires n \>= 4). Below n = 10, or
  when fewer than 2 capable methods remain, single-method flags are
  shown and labeled informative-only.

- showDistribution:

  Display descriptive statistics and distribution characteristics.

- showDuplicates:

  For a numeric variable, list the values that occur more than once. For
  a factor or character variable, list the frequency of every category
  (the table is retitled "Value Frequencies" in that case, since
  categories occurring once are shown too).

- showPatterns:

  Analyze patterns in missing data and value distributions.

- rareCategoryThreshold:

  Percentage threshold for flagging rare categories (important for
  chi-squared assumptions and modeling).

- clinicalValidation:

  Screen age in years, weight in kilograms, height in cm or m,
  hemoglobin in g/L or g/dL, and creatinine in mg/L, mg/dL, umol/L or
  mmol/L. Names and unit labels determine which heuristic checks apply.
  Without labels, the checks assume years and kilograms and infer height
  and laboratory units from the median. Confirm units and relevance to
  the study population before acting on flags.

- outlierTransform:

  Apply transformation before outlier detection to handle skewed
  distributions (especially right-skewed lab values).

- mcarTest:

  Explain whether the missingness mechanism can be tested formally for
  this variable. Little's MCAR test is multivariate and cannot be
  computed from a single variable, so this analysis reports heuristics
  about where the missing values sit rather than a test of the
  mechanism; enable this to state that limitation explicitly in the
  Quality Assessment Summary (and, when Data patterns is also enabled,
  as a row of that table). No formal MCAR test is performed by this
  analysis. To request the test, open Multi-Variable Visual Quality,
  select at least two varying numeric variables and enable Missing value
  analysis. The report explains when the test cannot be run.

- cvMinMean:

  Suppress coefficient of variation when absolute mean is below this
  threshold (avoids instability).

- showSummary:

  Display a plain-language summary of data quality suitable for copying
  to reports.

- showAbout:

  Display information about data quality assessment methodology.

- showCaveats:

  Display important limitations and assumptions of the quality
  assessment.

## Value

A results object containing:

|  |  |  |  |  |  |
|----|----|----|----|----|----|
| `results$todo` |  |  |  |  | a html |
| `results$qualityText` |  |  |  |  | a preformatted |
| `results$missingVals` |  |  |  |  | a table |
| `results$noOutliers` |  |  |  |  | a html |
| `results$outliers` |  |  |  |  | Shows outliers detected by at least 2 of the capable methods that ran (requires at least 4 complete values): Z-score (\|z\|\>3, mathematically unreachable below n = 11 by Shiffler's bound), IQR (1.5x IQR rule), Modified Z-score (MAD-based \|M\|\>3.5, unavailable when MAD is zero). Points flagged by only 1 method are not shown, except below n = 10 or when fewer than 2 capable methods remain, where single-method flags are shown, labeled informative-only in the table title and excluded from the quality grade. |
| `results$outlierMethodSummary` |  |  |  |  | Summary of each outlier detection method. These are heuristic approaches; consider skewness and sample size when interpreting. |
| `results$distribution` |  |  |  |  | a table |
| `results$duplicates` |  |  |  |  | a table |
| `results$patterns` |  |  |  |  | a table |
| `results$naturalSummary` |  |  |  |  | a html |
| `results$aboutAnalysis` |  |  |  |  | a html |
| `results$caveatsAssumptions` |  |  |  |  | a html |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$missingVals$asDF`

`as.data.frame(results$missingVals)`

## Examples

``` r
if (FALSE) { # \dontrun{
# Quality check of a numeric variable
checkdata(
    data = histopathology,
    var = Age,
    showDistribution = TRUE)
} # }
```
