# Outlier Detection with easystats

Advanced outlier detection using multiple statistical methods from the
easystats performance package. This function screens data using
univariate methods (Z-scores, IQR, empirical intervals), multivariate
methods (Mahalanobis distance, MCD, ICS, OPTICS, LOF), and composite
scoring across multiple algorithms. Use flags to guide review of source
records and the study context before any exclusion.

## Value

A jamovi analysis object containing outlier detection results with
tables, plots, and interpretation based on selected options

## Details

The outlier detection module supports four main categories of methods:

**Univariate Methods:**

- **Robust Z-Score (MAD-based):** Uses median absolute deviation for
  robust standardization

- **Standard Z-Score:** Classical z-score based on mean and standard
  deviation

- **Interquartile Range (IQR):** Tukey's method using quartiles and IQR
  multiplier

- **Equal-Tailed Interval (ETI):** Empirical quantiles with equal tail
  probabilities

- **Highest Density Interval (HDI):** Short interval covering the
  requested share of the data

**Multivariate Methods:**

- **Mahalanobis Distance:** Classical multivariate distance accounting
  for covariance

- **Robust Mahalanobis Distance:** Orthogonalized
  Gnanadesikan-Kettenring (OGK) robust distance (Maronna & Zamar, 2002)

- **Minimum Covariance Determinant (MCD):** Robust covariance estimation
  via MASS::cov.mcd (75 percent central subset; resists up to ~25
  percent contamination)

- **OPTICS Clustering:** Density-based clustering approach

- **Local Outlier Factor (LOF):** Local density deviation method

**Composite Methods:** Combine multiple algorithms for robust detection
with adjustable thresholds

**All Methods:** Comprehensive analysis using all available techniques

## Method Selection Guidelines

- **Univariate:** When analyzing variables independently, simple
  interpretation needed

- **Multivariate:** When variable relationships matter, detecting
  complex outlier patterns

- **Composite:** When robust detection across different data patterns is
  needed

- **All:** For comprehensive analysis and method comparison

## Default screening settings

- **Z-Score:** 3.29 (about 0.1 percent in both tails combined for a
  standard normal variable)

- **IQR Multiplier:** 1.7 (more conservative than Tukey's 1.5)

- **Interval Level:** 0.999 (target coverage of 99.9 percent for
  interval methods)

- **Composite Threshold:** 0.5 (outliers detected by 50 percent or more
  of methods)

## Clinical Applications

- **Laboratory Data:** CBC, chemistry panels, liver function tests

- **Anthropometric Data:** Height, weight, BMI measurements

- **Physiological Data:** Blood pressure, heart rate, temperature

- **Biomarker Data:** Protein levels, genetic markers, metabolites

- **Quality Control:** Data entry errors, instrument malfunctions

## Output Components

- **Outlier Table:** Detailed results with outlier scores and
  classifications

- **Method Comparison:** Performance across different detection
  algorithms

- **Exclusion Summary:** Recommendations for data cleaning procedures

- **Visualization:** Plots showing outlier patterns and distributions

- **Interpretation:** Detailed guidance on results and methodology

## Statistical Considerations

- **Sample Size:** Small samples can limit or prevent detection.

- **Distribution:** Skewness and ties can change the rate of flags even
  for robust methods.

- **Missing Data:** Complete cases analysis performed automatically

- **Correlations:** Multivariate methods account for variable
  relationships

- **Sampling:** Fitting the rules on all complete cases may flag more or
  fewer rows than a subsample.

## References

- Ludecke, D., Ben-Shachar, M., Patil, I., Waggoner, P., & Makowski, D.
  (2021). performance: An R Package for Assessment, Comparison and
  Testing of Statistical Models. Journal of Open Source Software,
  6(60), 3139. https://doi.org/10.21105/joss.03139

- Rousseeuw, P. J., & Hubert, M. (2018). Anomaly detection by robust
  statistics. Wiley Interdisciplinary Reviews: Data Mining and Knowledge
  Discovery, 8(2), e1236.

- Breunig, M. M., Kriegel, H. P., Ng, R. T., & Sander, J. (2000). LOF:
  identifying density-based local outliers. ACM sigmod record, 29(2),
  93-104.

- Maronna, R. A., & Zamar, R. H. (2002). Robust estimates of location
  and dispersion for high-dimensional datasets. Technometrics, 44(4),
  307-317.

- Rousseeuw, P. J., & Van Zomeren, B. C. (1990). Unmasking multivariate
  outliers and leverage points. Journal of the American Statistical
  Association, 85(411), 633-639.

## See also

[`check_outliers`](https://easystats.github.io/performance/reference/check_outliers.html)
for the underlying outlier detection functions

## Super classes

[`jmvcore::Analysis`](https://rdrr.io/pkg/jmvcore/man/Analysis.html) -\>
`outlierdetectionBase` -\> `outlierdetectionClass`

## Methods

### Public methods

- [`outlierdetectionClass$init()`](#method-outlierdetectionClass-init)

- [`outlierdetectionClass$clone()`](#method-outlierdetectionClass-clone)

Inherited methods

- [`jmvcore::Analysis$.createImage()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.createImage)
- [`jmvcore::Analysis$.createImages()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.createImages)
- [`jmvcore::Analysis$.createPlotObject()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.createPlotObject)
- [`jmvcore::Analysis$.getSessionTemp()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.getSessionTemp)
- [`jmvcore::Analysis$.load()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.load)
- [`jmvcore::Analysis$.render()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.render)
- [`jmvcore::Analysis$.save()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.save)
- [`jmvcore::Analysis$.savePart()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.savePart)
- [`jmvcore::Analysis$.setCheckpoint()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setCheckpoint)
- [`jmvcore::Analysis$.setParent()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setParent)
- [`jmvcore::Analysis$.setReadDatasetHeaderSource()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setReadDatasetHeaderSource)
- [`jmvcore::Analysis$.setReadDatasetSource()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setReadDatasetSource)
- [`jmvcore::Analysis$.setResourcesPathSource()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setResourcesPathSource)
- [`jmvcore::Analysis$.setStatePathSource()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setStatePathSource)
- [`jmvcore::Analysis$addAddon()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-addAddon)
- [`jmvcore::Analysis$asProtoBuf()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-asProtoBuf)
- [`jmvcore::Analysis$asSource()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-asSource)
- [`jmvcore::Analysis$check()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-check)
- [`jmvcore::Analysis$optionsChangedHandler()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-optionsChangedHandler)
- [`jmvcore::Analysis$postInit()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-postInit)
- [`jmvcore::Analysis$print()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-print)
- [`jmvcore::Analysis$readDataset()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-readDataset)
- [`jmvcore::Analysis$run()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-run)
- [`jmvcore::Analysis$serialize()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-serialize)
- [`jmvcore::Analysis$setError()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-setError)
- [`jmvcore::Analysis$setStatus()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-setStatus)
- [`jmvcore::Analysis$translate()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-translate)
- `outlierdetectionBase$initialize()`

------------------------------------------------------------------------

### `outlierdetectionClass$init()`

Validate the R selection before loading columns.

#### Usage

    outlierdetectionClass$init(noThrow = FALSE)

#### Arguments

- `noThrow`:

  Whether initialization errors are stored in the results.

------------------------------------------------------------------------

### `outlierdetectionClass$clone()`

The objects of this class are cloneable with this method.

#### Usage

    outlierdetectionClass$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.

## Examples

``` r
if (FALSE) { # \dontrun{
# All examples use the 250-row `histopathology` dataset bundled with the module.
data(histopathology)

# Example 1: univariate outlier detection on a single lab-style measurement
outlierdetection(
  data = histopathology,
  vars = c("Age", "MeasurementA", "MeasurementB"),
  method_category = "univariate",
  univariate_methods = "zscore_robust",
  zscore_threshold = 3.29,
  show_outlier_table = TRUE
)

# Example 2: multivariate detection across correlated measurements.
# NOTE: multivariate_methods = "mahalanobis_robust" computes Orthogonalized
# Gnanadesikan-Kettenring (OGK) robust distances (Maronna & Zamar, 2002) in
# base R. "mcd" is routed through MASS::cov.mcd (a recommended package).
outlierdetection(
  data = histopathology,
  vars = c("MeasurementA", "MeasurementB", "OverallTime"),
  method_category = "multivariate",
  multivariate_methods = "mahalanobis",
  show_method_comparison = TRUE,
  show_exclusion_summary = TRUE
)

# Example 3: composite detection (the default category).
# In this category the Z-score threshold and IQR multiplier below are passed
# through to the individual methods.
outlierdetection(
  data = histopathology,
  vars = c("Age", "OverallTime", "MeasurementA"),
  method_category = "composite",
  composite_threshold = 0.6,
  zscore_threshold = 3.0,
  iqr_multiplier = 1.5,
  show_outlier_table = TRUE,
  show_interpretation = TRUE
)

# Example 4: every method that is available in this installation.
# Techniques whose optional packages are absent are reported in Analysis
# Messages and left out of the composite rather than failing the run.
outlierdetection(
  data = histopathology,
  vars = c("Age", "MeasurementA", "MeasurementB"),
  method_category = "all",
  show_method_comparison = TRUE,
  show_exclusion_summary = TRUE
)
} # }
```
