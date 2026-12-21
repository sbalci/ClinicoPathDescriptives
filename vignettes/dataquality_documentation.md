# Multi-Variable Visual Quality Documentation

This note summarizes **Multi-Variable Visual Quality** (`dataquality`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `dataquality()` from R.

**Menu:** Exploration > ClinicoPath Data Quality > Multi-Variable Visual Quality

## Feature Summary

This analysis provides multi-variable data quality assessment including missing value summaries and Little's MCAR test, row-level and value-level duplicate detection, constant-variable and outlier screening, complete-case completeness reporting, and visual data quality plots.

Dataset weights are not applied; each row counts once.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | - |  |
| `check_duplicates` | Duplicate values | Bool | `FALSE` |  |
| `check_missing` | Missing value analysis | Bool | `FALSE` |  |
| `row_level_duplicates` | Duplicate rows | Bool | `FALSE` |  |
| `plot_data_overview` | Data overview plot | Bool | `FALSE` |  |
| `plot_missing_patterns` | Missing patterns plot | Bool | `FALSE` |  |
| `plot_data_types` | Data types plot | Bool | `FALSE` |  |
| `missing_threshold_visual` | Missing-data flag threshold (percent) | Number | `10` | 0 to 100 |
| `showSummary` | Plain-language summary | Bool | `TRUE` |  |
| `showRecommendations` | Action recommendations | Bool | `TRUE` |  |
| `showExplanations` | Educational explanations | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` |  | Html | Always |
| `qualitySummary` | Variable Quality Summary | Table | `(vars)` |
| `visualOverview` | Visual Analysis Overview | Table | `(length(vars) > 0 && (plot_data_overview \|\| plot_missing_patterns \|\| plot_data_types))` |
| `text` | Data Quality Summary | Html | Always |
| `summary` | Plain-Language Summary | Html | `(length(vars) > 0 && showSummary)` |
| `recommendations` | Recommended Actions | Html | `(length(vars) > 0 && showRecommendations)` |
| `explanations` | Understanding Quality Metrics | Html | `(length(vars) > 0 && showExplanations)` |
| `plotDataOverview` | Data Overview | Image | `(length(vars) > 0 && plot_data_overview)` |
| `plotMissingPatterns` | Missing Patterns | Image | `(length(vars) > 0 && plot_missing_patterns)` |
| `plotDataTypes` | Data Types | Image | `(length(vars) > 0 && plot_data_types)` |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.
