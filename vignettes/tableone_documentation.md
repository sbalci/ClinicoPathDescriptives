# Table One Documentation

This note summarizes **Table One** (`tableone`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `tableone()` from R.

**Menu:** Exploration > ClinicoPath Descriptives > Table One

## Feature Summary

Generate an overall-cohort descriptive Table One for clinicopathological research. Four output styles are available. This analysis does not stratify by group or compute p-values, confidence intervals or standardized mean differences. Each row is treated as one case; check for repeated records before interpreting counts as patients.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | - |  |
| `sty` | Table style | List | `"t1"` | `t1` = Standard medical format; `t2` = Publication-ready descriptives; `t3` = Comprehensive descriptive table; `t4` = Simple frequency tables |
| `excl` | Missing-value exclusion (NA) | Bool | `FALSE` |  |
| `showSummary` | Analysis summary (sample size, missing data report) | Bool | `FALSE` |  |
| `showAbout` | About this analysis (educational content) | Bool | `FALSE` |  |
| `showReportSentence` | Copy-ready report sentence (for manuscripts) | Bool | `FALSE` |  |
| `nonnormal` | Median (Q1, Q3) for continuous variables (standard medical format) | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | Instructions | Html | Always |
| `assumptions` | Data Quality & Assumptions | Html | `(vars)` |
| `tablestyle1` | Table One (Standard medical format) | Preformatted | `(length(vars) > 0 && sty:t1)` |
| `tablestyle2` | Summary Table (Publication-ready) | Html | `(length(vars) > 0 && sty:t2)` |
| `tablestyle3` | Descriptive Table (Comprehensive) | Html | `(length(vars) > 0 && sty:t3)` |
| `frequencyTable` | Frequency Tables | Table | `(length(vars) > 0 && sty:t4)` |
| `reportSentence` | Copy to Manuscript | Html | `(length(vars) > 0 && showReportSentence)` |
| `summary` | Summary | Html | `(length(vars) > 0 && showSummary)` |
| `about` | About This Analysis | Html | `(showAbout)` |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.
