# Single Variable Quality Check Documentation

This note summarizes **Single Variable Quality Check** (`checkdata`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `checkdata()` from R.

**Menu:** Exploration > ClinicoPath Data Quality > Single Variable Quality Check

## Feature Summary

Screens a single variable for data-quality problems before it is used in analysis: completeness and the shape of its missingness, consensus outlier detection (requires at least 4 complete values; at n = 10 or more a point is flagged only when at least 2 capable methods agree; below n = 10, or when fewer than 2 capable methods remain because Z-score |z| > 3 is unreachable below n = 11 and MAD is zero, single-method flags are shown, labeled informative-only and excluded from the grade; the MAD-based method is unavailable when the MAD is zero), distribution summaries, duplicate or repeated values, and optional plausibility checks for common clinical measurements (age, weight, height, hemoglobin, creatinine). Reports a heuristic letter grade with a transparent component-by-component penalty breakdown. The grade uses rule-of-thumb thresholds and is not an externally validated quality metric; treat it as a screening aid, not a verdict.

Dataset weights are not applied; each row counts once.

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
| `noOutliers` | Outlier Detection (Consensus: >=2 methods) | Html | `(showOutliers)` |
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
