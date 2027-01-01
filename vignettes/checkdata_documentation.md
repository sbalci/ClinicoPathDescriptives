# Single Variable Quality Check Documentation

This note summarizes **Single Variable Quality Check** (`checkdata`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `checkdata()` from R.

**Menu:** Exploration > ClinicoPath Data Quality > Single Variable Quality Check

## Feature Summary

Screens one variable for missingness, outliers, repeated values,
distributional features and possible clinical unit or range issues. The
screen needs four observed values for outlier detection. At ten or more
values, two usable rules must agree for a consensus flag. Fewer observations
or fewer than two usable rules yield informative flags only, with no outlier
penalty. A zero MAD disables modified Z. A sample Z-score cannot exceed
three in magnitude with ten or fewer observations. The letter grade uses
heuristic penalties. It has no established clinical calibration.

Dataset weights are not applied; each row counts once.

Open `checkdata_test.omv` to compare the expanded categorical screen
for `study_site` with the numeric screens for `age_perfect` and
`alt_high_outliers`. Enable **Data patterns** to inspect individual issues.
The MCAR option explains the limitation of a single variable. It performs
no formal MCAR test. Runs and final-quarter checks depend on row order.

Clinical rules use the variable name and sometimes the median. Verify
units before interpreting flags. Age in hours skips the years rule.
Grade A can coexist with a failed plausibility check. Review the component
penalties and flagged measurements. Disable the rules for unsupported units.

The creatinine screen uses the same **heuristic** in all four units. Its
inclusive range is 0.3–10 mg/dL, equivalent to 3–100 mg/L, 26.52–884 µmol/L
or 0.02652–0.884 mmol/L. The [National Kidney Foundation](https://www.kidney.org/recommendations-implementing-ckd-epi-2021-race-free-egfr-calculation-guidelines-clinical)
gives the conversion of 1 mg/dL to 88.4 µmol/L. The module uses these
limits to prompt a data review. Consult the laboratory's reference interval
for clinical interpretation. Results retain the original measurement units.

Messages about outlier screening are notes under the outlier table, or a
notice when the check does not apply. In R, `duplicates$asDF$percentage` is
an unrounded proportion, for example 0.2 for 20%.

Use the counts alongside percentages. For example, one missing observation
among 2,001 records appears as 0.050%. Extra decimals distinguish a small
nonzero rate from complete data.

See the [single-variable guide](01-comprehensive-data-quality.Rmd).

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `var` | Variable to Check | Variable | - |  |
| `showOutliers` | Outlier analysis | Bool | `TRUE` |  |
| `showDistribution` | Distribution analysis | Bool | `FALSE` |  |
| `showDuplicates` | Duplicate analysis | Bool | `FALSE` |  |
| `showPatterns` | Data patterns | Bool | `FALSE` |  |
| `rareCategoryThreshold` | Rare category threshold (%) | Number | `5` | 0.1 to 20 |
| `clinicalValidation` | Clinical plausibility checks | Bool | `TRUE` |  |
| `outlierTransform` | Outlier-detection transformation | List | `"none"` | `none` = None (use raw data); `log` = Log transform (for right-skewed); `sqrt` = Square root transform |
| `mcarTest` | MCAR testability explanation | Bool | `FALSE` |  |
| `cvMinMean` | Minimum mean for CV calculation | Number | `0.01` | 0 to 10 |
| `showSummary` | Natural-language summary | Bool | `FALSE` |  |
| `showAbout` | About this analysis | Bool | `FALSE` |  |
| `showCaveats` | Caveats & assumptions | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | Getting Started | Html | Always |
| `qualityText` | Quality Assessment Summary | Preformatted | Always |
| `missingVals` | Missing Data Analysis | Table | Always |
| `noOutliers` | Outlier Detection | Html | Never. Plain text for R scripts, the message is a note of `outliers` |
| `outliers` | Outlier Detection (Consensus: >=2 methods) | Table | `(showOutliers)` |
| `outlierMethodSummary` | Outlier Detection Method Summary (Heuristic) | Table | `(showOutliers)` |
| `distribution` | Distribution Analysis | Table | `(showDistribution)` |
| `duplicates` | Duplicate Values | Table | `(showDuplicates)` |
| `patterns` | Data Patterns | Table | `(showPatterns)` |
| `naturalSummary` | Natural-Language Summary | Html | `(showSummary)` |
| `aboutAnalysis` | About This Analysis | Html | `(showAbout)` |
| `caveatsAssumptions` | Caveats & Assumptions | Html | `(showCaveats)` |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.

## Changelog

The 1.2.0 guide clarifies units, grade A caveats and missingness checks.
