# Cross Tables Documentation

**Exploration > ClinicoPath Comparisons > Cross Tables**

Use one independent observation per row. This analysis ignores dataset weights. It excludes missing group membership, then uses each variable's available records by default. `excl = TRUE` uses complete cases across retained variables. Specify numeric category codes as factors. If the recorded categories include `(Missing)`, Publication-ready uses a distinct label for actual missing observations.

- **Publication-ready** uses Wilcoxon rank-sum for two groups and Kruskal–Wallis for more, even when showing means. `pcat = "chisq"` uses uncorrected Pearson or Fisher if any expected count falls below 5. Only this style supports `p_adjust`.
- **Comprehensive comparison** and **Clinical summary** use pooled one-way ANOVA for means and Kruskal–Wallis for medians. The latter style applies Yates correction to 2 × 2 chi-square tests. All three styles accept `pcat = "fisher"`.
- **NEJM, Lancet and Hmisc** show quartiles, use an F test on ranks and uncorrected Pearson, and ignore `cont` and `pcat`.
- `showSMD` requires two groups. Continuous SMDs use the first mean minus the second, divided by the square root of the average sample variance. Categorical results give only the magnitude. Numeric codes are treated as continuous for SMDs even when a style displays categories.

## Read the group columns

Keep the grouping variable separate from the dependent variables. Check that at least two populated groups remain after filtering and missing-value exclusion. If a group is named *Overall* or *Total*, its column describes that group. Any pooled column has a distinct heading.

In **NEJM**, **Lancet** and **Hmisc**, a fraction of 2/10 means two observations in that category among ten recorded results for the variable in that group. The group can contain additional records with missing results. **Comprehensive comparison** uses a separate missing-count label if the recorded categories include *N-Miss*.

For ordinary ANOVA, all groups can have different means while each has zero standard deviation. In that case **Comprehensive comparison** and **Clinical summary** show the descriptive results and explain why the ANOVA p-value is unavailable.

[Worked examples in jamovi and R](09-crosstable.Rmd)

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Dependent Variables | Variables | `NULL` |  |
| `group` | Grouping Variable | Variable | `NULL` | factor |
| `sty` | Table style | List | `"gtsummary"` | `arsenal` = Comprehensive comparison, `finalfit` = Clinical summary, `gtsummary` = Publication-ready, `nejm` = NEJM, `lancet` = Lancet, `hmisc` = Hmisc |
| `excl` | Missing-value exclusion (NA) | Bool | `FALSE` |  |
| `cont` | Mean vs median | List | `"mean"` | `mean` = Mean (SD), `median` = Median (Q1, Q3) |
| `pcat` | Chi-square vs Fisher's exact test | List | `"chisq"` | `chisq` = Chi-square test, `fisher` = Fisher's exact test |
| `p_adjust` | P-value adjustment method | List | `"none"` | `none` = None, `bonferroni` = Bonferroni, `holm` = Holm, `BH` = Benjamini-Hochberg (FDR), `BY` = Benjamini-Yekutieli |
| `showSMD` | Standardized mean differences (balance) | Bool | `FALSE` |  |
| `showSummary` | Plain-language summary | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | To Do | Html | Incomplete selection |
| `todo2` | Method Note (Clinical summary) | Html | `(sty:finalfit)` |
| `tablestyle1` | Cross Table - *group* | Html | `(sty:arsenal)` |
| `finalfitTable` | Cross Table - *group* | Table | `(sty:finalfit)` |
| `tablestyle3` | Cross Table - *group* | Html | `(sty:gtsummary)` |
| `tablestyle4` | Cross Table - *group* | Html | `(sty:nejm \|\| sty:lancet \|\| sty:hmisc)` |
| `summary` | Summary | Html | `(showSummary)` |
| `qvalueExplanation` | Multiple Testing Adjustment Explanation | Html | Publication-ready with adjustment |
| `smdTable` | Standardized Mean Differences (Balance) | Table | `(showSMD)` |
| `notes` | Notes | Preformatted | Set by the analysis at run time |

The visibility rules refer to selected options. A visible table can have no rows when the data do not support the requested calculation. Read the notices and table notes before reporting results.
