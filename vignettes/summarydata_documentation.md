# Summary of Continuous Variables Documentation

This note summarizes **Summary of Continuous Variables** (`summarydata`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `summarydata()` from R.

**Menu:** Exploration > ClinicoPath Descriptives > Summary of Continuous Variables

## Feature Summary

Generate unweighted per-row descriptive statistics (mean, standard deviation, median, interquartile range, and observed minimum/maximum) and a visual summary table for continuous variables, with optional Type-1 distribution diagnostics (Shapiro-Wilk test, skewness, kurtosis), 1.5 x IQR outlier screening, and draft statistical summary sentences.

Dataset weights are not applied; each row counts once.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | - | permitted: numeric |
| `distr` | Distribution diagnostics | Bool | `FALSE` |  |
| `decimal_places` | Decimal places | Integer | `2` | 0 to 5 |
| `outliers` | Outlier detection | Bool | `FALSE` |  |
| `report_sentences` | Draft report sentences | Bool | `FALSE` |  |
| `show_guidance` | Interpretation guidance and glossary | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | Data Information | Html | Always |
| `text` |  | Html | `(vars)` |
| `statistics` | Descriptive Statistics | Table | `(vars)` |
| `text1` | Continuous Data Plots | Html | `(vars)` |
| `clinicalInterpretation` | Clinical Interpretation | Html | `(length(vars) > 0 && show_guidance)` |
| `aboutAnalysis` | About This Analysis | Html | `(show_guidance)` |
| `outlierReport` | Outlier Detection Results | Html | `(length(vars) > 0 && outliers)` |
| `reportSentences` | Draft Statistical Summary | Html | `(length(vars) > 0 && report_sentences)` |
| `glossary` | Statistical Glossary | Html | `(show_guidance)` |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.
