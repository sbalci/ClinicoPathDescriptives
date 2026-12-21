# Summary of Categorical Variables Documentation

This note summarizes **Summary of Categorical Variables** (`reportcat`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `reportcat()` from R.

**Menu:** Exploration > ClinicoPath Descriptives > Summary of Categorical Variables

## Feature Summary

Summarizes categorical variables with counts, percentages of valid and of all cases, and missing-value information. Results are given as plain-language sentences for each variable, a category frequency table and a compact summary table. Dataset weights are applied when present.

Dataset weights set in jamovi are applied.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | - | permitted: factor |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | To Do | Html | Set by the analysis at run time |
| `clinicalSummary` | Clinical Interpretation | Html | Set by the analysis at run time |
| `aboutAnalysis` | About This Analysis | Html | Always |
| `assumptions` | Data Quality & Assumptions | Html | Set by the analysis at run time |
| `text` | Variable Summaries | Html | Set by the analysis at run time |
| `frequencies` | Category Frequencies | Table | Set by the analysis at run time |
| `text1` | Summary Table | Html | Set by the analysis at run time |
| `reportSentences` | Copy-Ready Clinical Summary | Html | Set by the analysis at run time |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.
