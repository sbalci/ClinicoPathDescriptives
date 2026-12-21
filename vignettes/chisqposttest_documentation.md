# Chi-Square Post-Hoc Tests Documentation

This note summarizes **Chi-Square Post-Hoc Tests** (`chisqposttest`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `chisqposttest()` from R.

**Menu:** Exploration > ClinicoPath Comparisons > Chi-Square Post-Hoc Tests

## Feature Summary

Tests the association between two categorical variables with a chi-square or Fisher's exact test, then locates it with adjusted standardized residuals and pairwise comparisons corrected for multiple testing (Bonferroni, Holm or FDR). Pairwise comparisons are run only when the overall test is significant, and unadjusted pairwise p-values are not offered, because either would invite selective reporting. Choosing no post-hoc method turns pairwise testing off. The chi-square statistic, the pairwise p-values and their adjustment are checked against base R (chisq.test, fisher.test, p.adjust) in the package tests. Read the pairwise results together with the effect sizes and the residuals, not from the p-values alone.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `rows` | Rows | Variable | - | permitted: factor |
| `cols` | Columns | Variable | - | permitted: factor |
| `counts` | Counts (optional) | Variable | - | permitted: numeric |
| `posthoc` | Post-hoc method | List | `"bonferroni"` | `bonferroni` = Bonferroni; `holm` = Holm; `fdr` = FDR; `none` = None (disable post-hoc) |
| `sig` | Significance level | Number | `0.05` | 0.001 to 0.1 |
| `excl` | Missing-value exclusion (always applied) | Bool | `TRUE` |  |
| `exp` | Expected values | Bool | `FALSE` |  |
| `plot` | Residual plot | Bool | `FALSE` |  |
| `showResiduals` | Residuals analysis | Bool | `FALSE` |  |
| `showEducational` | Educational panels | Bool | `FALSE` |  |
| `showDetailedTables` | Detailed comparison tables | Bool | `FALSE` |  |
| `residualsCriterion` | Residual significance criterion | List | `"bonferroni"` | `bonferroni` = Bonferroni-corrected z (recommended); `fixed` = Fixed cutoff |
| `residualsCutoff` | Residual significance cutoff | Number | `2.0` | 1.5 to 4.0 |
| `phiCI` | Bootstrap confidence intervals for the pairwise effect size (Phi/V) | Bool | `FALSE` |  |
| `seed` | Random seed | Integer | `42` | 1 to 2147483647 |
| `testSelection` | Statistical test selection | List | `"auto"` | `auto` = Automatic (Pearson overall; Fisher pairwise if expected < 5); `chisquare` = Always chi-square; `fisher` = Always Fisher's exact |
| `exportResults` | Detailed results export | Bool | `FALSE` |  |
| `showClinicalSummary` | Clinical summary | Bool | `FALSE` |  |
| `copyReadySentences` | Report sentences | Bool | `FALSE` |  |
| `showAssumptionsCheck` | Assumptions check | Bool | `FALSE` |  |
| `showGlossary` | Statistical glossary | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | To Do | Html | Always |
| `chisqTable` | Chi-Square Test Results | Table | Always |
| `assumptionsCheck` | Assumptions Validation | Html | `(showAssumptionsCheck)` |
| `clinicalSummary` | Clinical Summary | Html | `(showClinicalSummary)` |
| `educationalOverview` | Analysis Guide | Html | `(showEducational)` |
| `weightedDataInfo` | Aggregated Frequency Counts Information | Html | `(counts)` |
| `contingencyTable` | Contingency Table | Table | `(length(rows) > 0 && length(cols) > 0)` |
| `residualsGuidance` | Residuals Interpretation Guidance | Html | `(showResiduals)` |
| `residualsAnalysis` | Adjusted Standardized Residuals | Html | `(showResiduals)` |
| `residualCells` | Cell Residuals | Table | `(length(rows) > 0 && length(cols) > 0 && showResiduals)` |
| `multipleTestingInfo` | Multiple Testing Information | Html | Always |
| `posthocTable` | Pairwise Comparison Results | Table | `(posthoc:bonferroni \|\| posthoc:holm \|\| posthoc:fdr)` |
| `detailedComparisons` | Detailed Pairwise Comparison Tables | Html | `(showDetailedTables && (posthoc:bonferroni \|\| posthoc:holm \|\| posthoc:fdr))` |
| `pairwiseCells` | Pairwise Contingency Tables | Table | `(length(rows) > 0 && length(cols) > 0 && showDetailedTables && (posthoc:bonferroni \|\| posthoc:holm \|\| posthoc:fdr))` |
| `exportTable` | Exported Results | Table | `(exportResults)` |
| `reportSentences` | Report-Ready Sentences | Html | `(copyReadySentences)` |
| `glossaryPanel` | Statistical Glossary | Html | `(showGlossary)` |
| `plot` | Adjusted Standardized Residuals | Image | `(plot)` |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.
