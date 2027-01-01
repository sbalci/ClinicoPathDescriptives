# Chi-Square Post-Hoc Tests Documentation

**Exploration > ClinicoPath Comparisons > Chi-Square Post-Hoc Tests**

Use two categorical variables and independent observations. **Switch off dataset weights before selecting Counts.** Leave Counts empty for one row per case. For aggregated records supply actual nonnegative integer frequencies and check the analyzed total against their sum after exclusions. Matching dataset weights and Counts contribute once. Conflicting sources stop the calculation. Rows with missing categories or required counts are always excluded.

Automatic selection uses uncorrected Pearson for the overall test, including sparse tables. For individual pairs it switches to Fisher when any expected count is below 5. Inspect expected counts and select `testSelection = "fisher"` for an exact overall test when indicated. Check the reported method for simulated results or a fallback to Pearson.

Pairwise testing requires overall p below `sig` and a dimension with at least three observed levels. Both dimensions share one adjustment family. Use `padj` for decisions and the original proportions for direction. `posthoc = "none"` disables comparisons. More than 500 comparisons disables pairwise testing. The cell tables show at most 250 cells and 25 categories of the column variable. Totals and tests use every category. Use numeric `chisqTable$asDF` and `posthocTable$asDF` near decision thresholds. `chisqTable` also gives Cramér's V.

The contingency, residual and pairwise tables have one column per category of the column variable. In R the columns are numbered by category, for example `1[observed]`, `1[expected]`, `1[residual]` and `total[observed]`. The label of category 1 is `contingencyTable$columns[["1[observed]"]]$title`.

The residual cutoff is separate from pairwise adjustment. The Bonferroni rule uses the number of cells, or one contrast in a 2 × 2 table. Fixed cutoffs are exploratory. In jamovi an asterisk marks the cells beyond the cutoff. Pairwise bootstrap intervals are pointwise. Record the seed when using simulation or bootstrap intervals.

[Worked examples in jamovi and R](12-chisqposttest.Rmd)

The overall decision uses the unrounded p-value. For example, the
two columns of a 2 × 2 table contain counts (5, 22) and (21, 19).
Uncorrected Pearson gives p ≈ 0.005115. At a prespecified significance
level of 0.0051 the result is above the threshold. Reporting only
0.005 would suggest the opposite decision. Inspect the numeric p-value
in the test table when drafting a report.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `rows` | Rows | Variable | `NULL` | permitted: factor |
| `cols` | Columns | Variable | `NULL` | permitted: factor |
| `counts` | Counts (optional) | Variable | `NULL` | permitted: numeric |
| `posthoc` | Post-hoc method | List | `"bonferroni"` | `bonferroni` = Bonferroni; `holm` = Holm; `fdr` = FDR; `none` = None (disable post-hoc) |
| `sig` | Significance level | Number | `0.05` | 0.001 to 0.1 |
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
| `showClinicalSummary` | Clinical summary | Bool | `FALSE` |  |
| `copyReadySentences` | Report sentences | Bool | `FALSE` |  |
| `showAssumptionsCheck` | Assumptions check | Bool | `FALSE` |  |
| `showGlossary` | Statistical glossary | Bool | `FALSE` |  |

`excl` and `exportResults` are still accepted in R and do nothing. They are not in the panel.

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | To Do | Html | Incomplete selection |
| `chisqTable` | Overall Test Results | Table | Valid input |
| `assumptionsCheck` | Assumptions Validation | Html | `(showAssumptionsCheck)` |
| `clinicalSummary` | Clinical Summary | Html | `(showClinicalSummary)` |
| `educationalOverview` | Analysis Guide | Html | `(showEducational)` |
| `weightedDataInfo` | Aggregated Frequency Counts Information | Html | `(length(counts) > 0 && showEducational)` |
| `contingencyTable` | Contingency Table | Table | `(length(rows) > 0 && length(cols) > 0)` |
| `residualsGuidance` | Residuals Interpretation Guidance | Html | `(showResiduals)` |
| `residualsAnalysis` | About Adjusted Standardized Residuals | Html | `(showResiduals)` |
| `residualCells` | Cell Residuals | Table | `(length(rows) > 0 && length(cols) > 0 && showResiduals)` |
| `multipleTestingInfo` | Multiple Testing Information | Html | `(showEducational && (posthoc:bonferroni \|\| posthoc:holm \|\| posthoc:fdr))` |
| `posthocTable` | Pairwise Comparison Results | Table | `(posthoc:bonferroni \|\| posthoc:holm \|\| posthoc:fdr)` |
| `detailedComparisons` | Test Used for Each Comparison | Html | `(showDetailedTables && (posthoc:bonferroni \|\| posthoc:holm \|\| posthoc:fdr))` |
| `pairwiseCells` | Pairwise Contingency Tables | Table | `(length(rows) > 0 && length(cols) > 0 && showDetailedTables && (posthoc:bonferroni \|\| posthoc:holm \|\| posthoc:fdr))` |
| `reportSentences` | Report-Ready Sentences | Html | `(copyReadySentences)` |
| `glossaryPanel` | Statistical Glossary | Html | `(showGlossary)` |
| `plot` | Adjusted Standardized Residuals | Image | `(plot)` |

The visibility rules refer to selected options. A visible table can have no rows when the data do not support the requested calculation. Read the notices and table notes before reporting results.
