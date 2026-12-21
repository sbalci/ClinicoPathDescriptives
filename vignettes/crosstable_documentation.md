# Cross Tables Documentation

This note summarizes **Cross Tables** (`crosstable`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `crosstable()` from R.

**Menu:** Exploration > ClinicoPath Comparisons > Cross Tables

## Feature Summary

Generate publication-ready cross tables comparing continuous and categorical variables across groups in six styles (Comprehensive comparison, Clinical summary, Publication-ready, NEJM, Lancet, and hmisc) with style-appropriate hypothesis tests (chi-square, Fisher's exact, ANOVA, Kruskal-Wallis, Wilcoxon rank-sum, and rank-based F), optional multiple-testing correction in Publication-ready style (Bonferroni, Holm, Benjamini-Hochberg, Benjamini-Yekutieli), unweighted two-group standardized mean differences, plain-language summaries, and data-quality warnings. Runs unweighted per row assuming independent observations (dataset weights are not applied; clustered multi-core or repeated-measure data require patient-level aggregation or mixed-effects models).

Dataset weights are not applied; each row counts once.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Dependent Variables | Variables | - |  |
| `group` | Grouping Variable | Variable | - | permitted: factor |
| `sty` | Table style | List | `"gtsummary"` | `arsenal` = Comprehensive comparison; `finalfit` = Clinical summary; `gtsummary` = Publication-ready; `nejm` = NEJM; `lancet` = Lancet; `hmisc` = hmisc |
| `excl` | Missing-value exclusion (NA) | Bool | `FALSE` |  |
| `cont` | Mean vs median | List | `"mean"` | `mean` = mean; `median` = median |
| `pcat` | Chi-square vs Fisher's exact test | List | `"chisq"` | `chisq` = chisq; `fisher` = fisher |
| `p_adjust` | P-value adjustment method | List | `"none"` | `none` = None; `bonferroni` = Bonferroni; `holm` = Holm; `BH` = Benjamini-Hochberg (FDR); `BY` = Benjamini-Yekutieli |
| `showSMD` | Standardized mean differences (balance) | Bool | `FALSE` |  |
| `showSummary` | Plain-language summary | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `subtitle` | Cross Table - *group* | Preformatted | Always |
| `todo` | To Do | Html | Always |
| `todo2` | Method Note (Clinical summary) | Html | `(sty:finalfit)` |
| `tablestyle1` | Cross Table - *group* | Html | `(sty:arsenal)` |
| `finalfitTable` | Cross Table - *group* | Table | `(sty:finalfit)` |
| `tablestyle3` | Cross Table - *group* | Html | `(sty:gtsummary)` |
| `tablestyle4` | Cross Table - *group* | Html | `(sty:nejm \|\| sty:lancet \|\| sty:hmisc)` |
| `summary` | Summary | Html | `(showSummary)` |
| `qvalueExplanation` | Multiple Testing Adjustment Explanation | Html | Set by the analysis at run time |
| `testInformation` | Multiple Testing Adjustment Guide | Html | Set by the analysis at run time |
| `smdTable` | Standardized Mean Differences (Balance) | Table | `(showSMD)` |
| `notes` | Notes | Preformatted | Set by the analysis at run time |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.
