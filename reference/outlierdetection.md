# Outlier Detection

Screen continuous variables for univariate, multivariate, and composite
outliers using standard and robust Z-scores (MAD), IQR fences, interval
cut-offs (ETI and HDI), classical and robust Mahalanobis distance (OGK),
minimum covariance determinant (MCD), invariant coordinate selection
(ICS), OPTICS, and local outlier factor (LOF). Combines methods through
composite voting and reports flagged observations, diagnostic plots, and
row-aligned exclusion flags or scores.

## Usage

``` r
outlierdetection(
  data,
  vars = NULL,
  method_category = "composite",
  univariate_methods = "zscore_robust",
  multivariate_methods = "mahalanobis",
  composite_threshold = 0.5,
  zscore_threshold = 3.29,
  iqr_multiplier = 1.7,
  confidence_level = 0.999,
  show_outlier_table = TRUE,
  show_method_comparison = FALSE,
  show_exclusion_summary = FALSE,
  show_visualization = FALSE,
  show_interpretation = FALSE,
  sampleThreshold = 10000,
  sampleSize = 5000,
  seed = 123
)
```

## Arguments

- data:

  The data as a data frame.

- vars:

  Continuous variables to analyze for outliers. The module will detect
  outliers based on the selected variables using the chosen detection
  methods.

- method_category:

  Univariate methods screen each variable separately. Multivariate
  methods screen combinations of measurements. Composite and all-methods
  screening use the proportion of available methods that flag each row.
  Review flagged values against source records and the study protocol
  before exclusion.

- univariate_methods:

  Specific univariate method for outlier detection when univariate
  category is selected.

- multivariate_methods:

  Specific multivariate method for outlier detection when multivariate
  category is selected. NOTE: "mahalanobis_robust" computes
  Orthogonalized Gnanadesikan-Kettenring (OGK) distances (Maronna &
  Zamar, 2002) on standardized singular vectors in base R (not MCD).
  "mcd" gives a robust multivariate distance through MASS::cov.mcd (a
  recommended package that ships with R) using a 75 percent central
  subset, resisting masking up to roughly a quarter of the sample.

- composite_threshold:

  Threshold for composite outlier score (0.1-1.0). Default 0.5 means
  observations classified as outliers by at least half of the methods
  are considered outliers. Applies to the composite and all-methods
  categories.

- zscore_threshold:

  Absolute Z-score screening threshold. For a standard normal variable,
  about 0.1 percent of values lie beyond 3.29 in either direction
  combined. Observed flag rates depend on sample size, distribution and
  number of variables. The default has no diagnostic or clinical
  decision meaning. Applies to the univariate Z-score methods and to the
  Z-score component of the composite and all-methods categories.

- iqr_multiplier:

  Extends the lower and upper quartiles by this multiple of the IQR. The
  default 1.7 gives wider fences than Tukey's 1.5. Skewed distributions
  may place many valid observations beyond either fence. Applies to the
  univariate IQR method and to the IQR component of the composite and
  all-methods categories.

- confidence_level:

  Target share of observed values covered by the interval (ETI, HDI).
  This controls screening of individual observations. It does not define
  a confidence interval for the mean. The highest density interval needs
  at least 2 / (1 - level) observations to place any observation outside
  its bounds (below that, the interval covers the entire observed range
  and can flag zero observations regardless of extreme values), so the
  0.999 default requires at least 2000 complete cases; below that, lower
  the level or use the equal-tailed interval. Does not apply to the
  composite category, which uses no interval method.

- show_outlier_table:

  Display up to 100 flagged observations, strongest first, with
  available scores, distances and method flags.

- show_method_comparison:

  Compare results across different detection methods when using
  composite approach.

- show_exclusion_summary:

  Summarize flags and remaining observations. Verify each flagged value
  before deciding whether to exclude a row.

- show_visualization:

  Generate plots showing outlier detection results and distribution of
  outlier scores.

- show_interpretation:

  Display detailed interpretation of outlier detection results and
  methodological notes.

- sampleThreshold:

  Number of complete cases above which random subsampling may start. All
  complete cases are analyzed when this threshold or the requested
  sample size covers them.

- sampleSize:

  Number of complete cases retained when subsampling. Counts and rates
  apply only to sampled rows. Fitting the rules on all complete cases
  can change the limits and flag more or fewer observations.

- seed:

  Random seed for the random subsample drawn when the dataset exceeds
  the subsampling threshold, and for the randomized detection methods
  (MCD draws random subsets; ICS simulates its cutoff). The outlier
  table names the seed whenever it affected the result. Change it to
  draw a different sample; the default of 123 reproduces the previous
  fixed behavior.

## Value

A results object containing:

|                                     |     |     |     |     |           |
|-------------------------------------|-----|-----|-----|-----|-----------|
| `results$todo`                      |     |     |     |     | a html    |
| `results$plot`                      |     |     |     |     | an image  |
| `results$outlier_summary`           |     |     |     |     | a html    |
| `results$outlier_table`             |     |     |     |     | a table   |
| `results$method_comparison`         |     |     |     |     | a table   |
| `results$exclusion_summary`         |     |     |     |     | a table   |
| `results$exclusion_recommendations` |     |     |     |     | a html    |
| `results$interpretation`            |     |     |     |     | a html    |
| `results$save_outlier_flag`         |     |     |     |     | an output |
| `results$save_outlier_score`        |     |     |     |     | an output |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$outlier_table$asDF`

`as.data.frame(results$outlier_table)`

## Examples

``` r
if (FALSE) { # \dontrun{
data(histopathology, package = "ClinicoPathDescriptives")

# Composite detection (the default): robust Z-score, IQR and Mahalanobis
# distance combined; an observation is an outlier when at least half of
# the methods flag it.
outlierdetection(
    data = histopathology,
    vars = c("Age", "OverallTime", "MeasurementA"),
    method_category = "composite",
    show_outlier_table = TRUE,
    show_exclusion_summary = TRUE)
} # }
```
