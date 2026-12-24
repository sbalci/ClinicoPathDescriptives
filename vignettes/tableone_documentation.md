# Table One Documentation

**Exploration > ClinicoPath Descriptives > Table One**

Describe the cohort as a whole. For group comparisons use Cross Tables. Table One computes no hypothesis tests, confidence intervals or standardized mean differences. Verify the reporting unit. Active dataset frequency weights may expand records, making the reported N a sum of frequencies. Repeated records and frequency totals cannot establish the number of unique patients.

- `t1` shows means and SDs by default, or medians with type 7 quartiles with `nonnormal = TRUE`. A binary row names the second factor level. The missing column shows a percentage.
- `t2` uses medians with type 2 quartiles. A numeric column with fewer than ten distinct values may be treated as categorical.
- `t3` includes mean, SD and range for measurements.
- `t4` accepts categorical, text and logical variables with up to 20 recorded categories. Recode numeric categories as factors. `frequencyTable$asDF` stores proportions, with `percent` based on all retained cases and `validPercent` based on recorded cases.

The first three styles use recorded values as category denominators. With `excl = FALSE`, three missing results among 150 records appear as 2.0% in the **Missing** column in `t1` and as a count of 3 in `t2`, `t3` and `t4`. A recorded blank counts as a category in `t4`. Check blanks against the codebook before comparing with **Summary of Categorical Variables**.

`excl = TRUE` uses one complete-case sample across included variables. Table One omits wholly missing and unsupported columns before exclusion. If no eligible column or row remains, check the style, selected variables and filters. If only some frequency tables can be calculated, review **Not tabulated** before using the remaining rows. The analysis withholds supplementary summaries and copy-ready text when a frequency calculation fails.

[Worked examples in jamovi and R](02-tableone.Rmd)

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | `NULL` |  |
| `sty` | Table style | List | `"t1"` | `t1` = Standard medical format, `t2` = Publication-ready descriptives, `t3` = Comprehensive descriptive table, `t4` = Simple frequency tables |
| `excl` | Missing-value exclusion (NA) | Bool | `FALSE` |  |
| `showSummary` | Analysis summary (sample size, missing data report) | Bool | `FALSE` |  |
| `showAbout` | About this analysis (educational content) | Bool | `FALSE` |  |
| `showReportSentence` | Copy-ready report sentence (for manuscripts) | Bool | `FALSE` |  |
| `nonnormal` | Median (Q1, Q3) for continuous variables (standard medical format) | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | Instructions | Html | No selection |
| `assumptions` | Data Quality | Html | `(vars)` |
| `tablestyle1` | Table One (Standard medical format) | Preformatted | `(length(vars) > 0 && sty:t1)` |
| `tablestyle2` | Summary Table (Publication-ready) | Html | `(length(vars) > 0 && sty:t2)` |
| `tablestyle3` | Descriptive Table (Comprehensive) | Html | `(length(vars) > 0 && sty:t3)` |
| `frequencyTable` | Frequency Tables | Table | `(length(vars) > 0 && sty:t4)` |
| `reportSentence` | Copy to Manuscript | Html | `(length(vars) > 0 && showReportSentence)` |
| `summary` | Summary | Html | `(length(vars) > 0 && showSummary)` |
| `about` | About This Analysis | Html | `(showAbout)` |

The visibility rules refer to selected options. A visible table can have no rows when the data do not support the requested calculation. Read the notices and table notes before reporting results.
