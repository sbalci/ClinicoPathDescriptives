# Outlier Detection Documentation

This note summarizes **Outlier Detection** (`outlierdetection`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `outlierdetection()` from R.

**Menu:** Exploration > ClinicoPath Data Quality > Outlier Detection

## Feature Summary

Screen continuous variables for univariate, multivariate, and composite outliers using standard and robust Z-scores (MAD), IQR fences, interval cut-offs (ETI and HDI), classical and robust Mahalanobis distance (OGK), minimum covariance determinant (MCD), invariant coordinate selection (ICS), OPTICS, and local outlier factor (LOF). Combines methods through composite voting and reports flagged observations, diagnostic plots, and row-aligned exclusion flags or scores.

Dataset weights are not applied; each row counts once.

The default composite combines robust Z, IQR and, with several variables,
classical Mahalanobis distance. At 0.5, two of three votes suffice. If just
two methods are active, one vote suffices. ICS is available only through
**All methods**, subject to package availability. The output uses spreadsheet
row numbers even when a measurement itself is named `Row`.

Screening uses finite complete rows across selected variables. A sample
of 5,000 is drawn by default above 10,000 complete rows. A sample can
produce either more or fewer flags than a full-data run because cutoffs
are re-estimated. To screen every complete row, raise `sampleThreshold`
or `sampleSize` sufficiently. Saved outputs are missing for unevaluated
rows. A flag prompts review and never establishes a reason for exclusion.

See the [outlier guide](11-outlierdetection.Rmd).

To check the **Standard Z-score** option, run the same measurements in
two units related by a positive scale factor. For example, multiply each
recorded length in centimetres by 10 to express it in millimetres. Keep
the same records and cutoff. The flagged row numbers should agree.
The calculation centers and scales the data before computing the standard
deviation. Rounding measurements during conversion can change a borderline
flag. Check the original values before excluding a record.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables for Analysis | Variables | - | permitted: numeric |
| `method_category` | Detection method category | List | `"composite"` | `univariate` = Univariate methods; `multivariate` = Multivariate methods; `composite` = Composite (multiple methods); `all` = All methods |
| `univariate_methods` | Univariate method | List | `"zscore_robust"` | `zscore_robust` = Robust Z-score (MAD-based); `zscore` = Standard Z-score; `iqr` = Interquartile range (IQR); `eti` = Equal-tailed interval; `hdi` = Highest density interval |
| `multivariate_methods` | Multivariate method | List | `"mahalanobis"` | `mahalanobis` = Mahalanobis distance; `mahalanobis_robust` = Robust Mahalanobis distance; `mcd` = Minimum covariance determinant (MCD); `optics` = OPTICS clustering; `lof` = Local outlier factor (LOF) |
| `composite_threshold` | Composite score threshold | Number | `0.5` | 0.1 to 1.0 |
| `zscore_threshold` | Z-score threshold | Number | `3.29` | 1.0 to 5.0 |
| `iqr_multiplier` | IQR multiplier | Number | `1.7` | 1.0 to 3.0 |
| `confidence_level` | Confidence level for intervals | Number | `0.999` | 0.9 to 0.999 |
| `show_outlier_table` | Outlier summary table | Bool | `TRUE` |  |
| `show_method_comparison` | Method comparison | Bool | `FALSE` |  |
| `show_exclusion_summary` | Exclusion recommendations | Bool | `FALSE` |  |
| `show_visualization` | Outlier visualization | Bool | `FALSE` |  |
| `show_interpretation` | Analysis interpretation | Bool | `FALSE` |  |
| `sampleThreshold` | Subsample above (rows) | Integer | `10000` | 1000 to 1000000 |
| `sampleSize` | Rows to analyze when subsampling | Integer | `5000` | 100 to 1000000 |
| `seed` | Random seed | Integer | `123` | 1 to 2147483647 |
| `save_outlier_flag` | Outlier flag | Output | - | adds a column to the dataset (jamovi only) |
| `save_outlier_score` | Outlier score | Output | - | adds a column to the dataset (jamovi only) |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | Instructions | Html | Always |
| `plot` | Outlier Detection Plot | Image | `(show_visualization)` |
| `outlier_summary` | Outlier Detection Summary | Html | `(show_outlier_table)` |
| `outlier_table` | Outlier Detection Results | Table | `(show_outlier_table)` |
| `method_comparison` | Method Comparison | Table | `(show_method_comparison)` |
| `exclusion_summary` | Exclusion Summary | Table | `(show_exclusion_summary)` |
| `exclusion_recommendations` | Exclusion Recommendations | Html | `(show_exclusion_summary)` |
| `interpretation` | Analysis Interpretation | Html | `(show_interpretation)` |
| `save_outlier_flag` | Outlier Flag | Output | Always |
| `save_outlier_score` | Outlier Score | Output | Always |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.

## Changelog

The 1.2.0 guide clarifies active method votes, complete cases and sampled counts.
