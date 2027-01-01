# Summary of Categorical Variables Documentation

**Exploration > ClinicoPath Descriptives > Summary of Categorical Variables**

Select categorical variables for independent summaries. Labels containing only spaces, tabs or nonbreaking spaces count as missing, as do empty strings. Literal text labels such as `"NA"` and `"Missing"` remain categories. If you also use Table One's simple frequency tables, check the coding of blanks. That style includes recorded blank strings in its valid denominator.

Ordinal categories retain their defined order. Nominal categories appear in descending frequency order. The native frequency table lists at most 100 levels per variable, with a separate row for missing values when present. Check the note for each variable with omitted levels. The percentages use all eligible levels, including the ones left off the display.

`frequencies$asDF` stores proportions. `validPercent` divides by recorded cases and `totalPercent` by all cases, including missing values. A missing row has no valid percentage. For 40 High results among 120 recorded results in 300 cases, these are 33.3% and 13.3% respectively.

With dataset weights active, `rows` counts positive-weight records and `weight` sums their weights. Percentages use the corresponding weight totals. Fractional weights are retained and missing weights contribute zero. An unrecorded result on a zero-weight row is invisible to weighted missingness. Recheck completeness with weights off before quoting a draft summary about all records.

The frequency table is the default output. Each text panel and the styled table have a checkbox under **Additional Outputs**. Without it their results are empty in R. Warnings about the data appear above the results in any case.

[Worked examples in jamovi and R](03-reportcat.Rmd)

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | `NULL` | factor |
| `showSummaries` | Variable summaries | Bool | `FALSE` |  |
| `showInterpretation` | Clinical interpretation | Bool | `FALSE` |  |
| `showReportSentences` | Report sentences | Bool | `FALSE` |  |
| `showAssumptions` | Data quality and assumptions | Bool | `FALSE` |  |
| `showAbout` | About this analysis | Bool | `FALSE` |  |
| `styledTable` | Styled table | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | To Do | Html | No selection |
| `frequencies` | Category Frequencies | Table | After selection of variables |
| `text` | Variable Summaries | Html | `(length(vars) > 0 && showSummaries)` |
| `clinicalSummary` | Clinical Interpretation | Html | `(length(vars) > 0 && showInterpretation)` |
| `reportSentences` | Report Sentences | Html | `(length(vars) > 0 && showReportSentences)` |
| `assumptions` | Data Quality & Assumptions | Html | `(length(vars) > 0 && showAssumptions)` |
| `text1` | Styled Table | Html | `(length(vars) > 0 && styledTable)` |
| `aboutAnalysis` | About This Analysis | Html | `(showAbout)` |

The visibility rules refer to selected options. A visible table can have no rows when the data do not support the requested calculation. Read the notices and table notes before reporting results.
