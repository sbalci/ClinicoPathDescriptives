# Outlier Detection in Clinicopathological Research

## Overview

[`outlierdetection()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/outlierdetection.md)
screens one or more continuous variables for extreme or atypical
observations using complementary univariate, multivariate, and composite
methods:

- **Univariate methods:** Standard Z-score, robust Z-score (MAD-based),
  interquartile range (IQR) Tukey fences, equal-tailed intervals (ETI),
  and highest density intervals (HDI).
- **Multivariate methods:** Classical Mahalanobis distance, robust
  Mahalanobis distance (base-R Orthogonalized Gnanadesikan-Kettenring,
  OGK), minimum covariance determinant (MCD), OPTICS clustering, and
  local outlier factor (LOF). Invariant coordinate selection (ICS) is
  available only through **All methods**, when its dependencies are
  available.
- **Composite and all-methods voting:** Flags observations marked by at
  least a chosen proportion of active methods (default 50%).

This analysis declares `weightsSupport: none` because repeating rows
under dataset weights would distort robust scales, covariances, and
k-nearest-neighbor distances.

## Loading the Example Data

``` r

library(ClinicoPathDescriptives)
data("histopathology", package = "ClinicoPathDescriptives")
```

## Which rows are screened?

The analysis uses rows with finite values on all selected variables. If
more than 10,000 rows qualify, it samples 5,000 by default
(`seed = 123`). Because cutoffs are estimated from the analyzed rows, a
sample can yield **more or fewer flags** than a full analysis. Report
the number screened alongside the number flagged. For individual review,
set `sampleThreshold` or `sampleSize` high enough to cover all complete
rows. In jamovi, incomplete or unsampled rows have missing saved scores
and flags. A missing flag gives no information about whether a record is
unusual.

## Composite Detection (Default)

Composite detection combines robust Z-score (MAD), IQR fences, and
classical Mahalanobis distance. At the default threshold an observation
is counted when at least 2 of the 3 methods flag it, provided all three
ran. With one variable, the two active methods each carry half the vote,
so one flag suffices at 0.5. Check the list of active methods when the
analysis omits a rule, for example because the median absolute deviation
is zero.

Mahalanobis distance is the only one of the three that looks at the
variables together, so an observation that is unusual only as a
combination of values can go uncounted. A warning reports how many such
observations there are and points to the multivariate category or a
lower composite threshold.

``` r

res_comp <- outlierdetection(
  data = histopathology,
  vars = c("Age", "OverallTime", "MeasurementA"),
  method_category = "composite",
  show_outlier_table = TRUE,
  show_method_comparison = TRUE,
  show_exclusion_summary = TRUE
)

res_comp$outlier_table
```

| Outlier Detection Results |  |  |  |  |  |  |  |  |
|:---|---:|---:|---:|---:|---:|---:|---:|:---|
| Row | Score for Robust Z-score (MAD-based) | Flagged by Robust Z-score (MAD-based) | Score for IQR | Flagged by IQR | Score for Mahalanobis distance | Flagged by Mahalanobis distance | Proportion flagged | Driven by |
| 238 | 6.903 | 1 | 1.556 | 1 | 12.370 | 0 | 0.6667 | OverallTime (58.2) |
| 247 | 6.831 | 1 | 1.538 | 1 | 10.903 | 0 | 0.6667 | OverallTime (57.7) |
| 245 | 6.616 | 1 | 1.483 | 1 | 11.418 | 0 | 0.6667 | OverallTime (56.2) |
| 243 | 6.372 | 1 | 1.422 | 1 | 10.437 | 0 | 0.6667 | OverallTime (54.5) |
| 246 | 6.357 | 1 | 1.418 | 1 | 9.991 | 0 | 0.6667 | OverallTime (54.4) |
| 228 | 6.013 | 1 | 1.331 | 1 | 10.876 | 0 | 0.6667 | OverallTime (52.0) |
| 236 | 6.300 | 1 | 1.404 | 1 | 8.646 | 0 | 0.6667 | OverallTime (54.0) |
| 229 | 6.228 | 1 | 1.386 | 1 | 9.182 | 0 | 0.6667 | OverallTime (53.5) |
| 232 | 6.070 | 1 | 1.346 | 1 | 9.412 | 0 | 0.6667 | OverallTime (52.4) |
| *Note.* Method: Composite (Multiple Methods). Complete Cases: 247. Outliers Detected: 9 (3.64% of observations). Flagged Observations (all 9). Row numbers refer to the original dataset. Verify each flagged value against source records before excluding it. |  |  |  |  |  |  |  |  |
| *Note.* Score columns are on each method's own scale: the largest absolute Z across the selected variables for the Z-scores, the squared distance compared with a chi-square cut-off for Mahalanobis distance and MCD, and the value each other method compares with its own cut-off. |  |  |  |  |  |  |  |  |

## Univariate Screening

For a single skewed laboratory or biomarker measurement, robust Z-score
(MAD) or IQR fences can reduce the influence of extreme observations on
the cutoff. The defaults use 3.29 for the absolute Z-score and 1.7 for
the IQR multiplier. Neither gives a clinical reference interval.

With several selected variables, a single univariate method can flag a
row because of any one measurement. ETI and HDI use empirical intervals.
Even ordinary samples can have observations outside those intervals,
especially the minimum and maximum for ETI. A measurement named `Row` is
distinct from the spreadsheet row numbers used to locate flagged
observations.

``` r

res_uni <- outlierdetection(
  data = histopathology,
  vars = "MeasurementA",
  method_category = "univariate",
  univariate_methods = "zscore_robust",
  show_outlier_table = TRUE
)

res_uni$outlier_table
```

| Outlier Detection Results |  |  |  |  |
|:---|:---|:---|:---|:---|
| Row | Score for Robust Z-score (MAD-based) | Flagged by Robust Z-score (MAD-based) | Proportion flagged | Driven by |
| *Note.* Method: Robust Z-Score (MAD-based). Complete Cases: 250. Outliers Detected: 0 (0% of observations). No observation reached the outlier threshold, so there is nothing to list here. |  |  |  |  |

To check the **Standard Z-score** option, run the same measurements in
two units related by a positive scale factor. For example, multiply each
recorded length in centimetres by 10 to express it in millimetres. Keep
the same records and cutoff. The flagged row numbers should agree. The
calculation centers and scales the data before computing the standard
deviation. Rounding measurements during conversion can change a
borderline flag. Check the original values before excluding a record.

## Multivariate Screening with Robust OGK

When screening multiple correlated measurements simultaneously,
multivariate methods detect observations that lie within each individual
variable’s range yet are unusual in combination.

- **Robust Mahalanobis (OGK):** Computed directly in base R following
  Maronna & Zamar (2002).
- **Linearly dependent variables:** A variable that can be computed
  exactly from the others (a duplicated column, a unit conversion, a
  total of its parts) stops the distance-based methods with a message
  naming the redundant variable.
- **OPTICS:** Requires more than `2 * p` complete cases
  (`minPts = 2 * p`). When `n <= 2 * p`, multivariate mode stops with an
  actionable message and all-methods mode omits OPTICS with a notice.

``` r

res_ogk <- outlierdetection(
  data = histopathology,
  vars = c("Age", "OverallTime", "MeasurementA"),
  method_category = "multivariate",
  multivariate_methods = "mahalanobis_robust",
  show_outlier_table = TRUE,
  show_exclusion_summary = TRUE
)

res_ogk$exclusion_summary
```

| Exclusion Summary     |       |         |                 |
|:----------------------|------:|---------|-----------------|
| Metric                | Count | Percent | Details         |
| Complete Cases        |   247 |         |                 |
| Outliers Detected     |    14 | 5.67 %  | of observations |
| Observations Retained |   233 | 94.33 % | of observations |

## Clinical Interpretation Guidance

Use flags to prioritize **source record review**. Check the measurement
unit, transcription and clinical context. Keep genuine extreme values
and document the handling of errors. A label from the exclusion panel
alone cannot justify removing a record from a clinical analysis.
