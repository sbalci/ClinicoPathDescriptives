# Summary of Categorical Variables Documentation

**Exploration > ClinicoPath Descriptives > Summary of Categorical Variables**

Select categorical variables for independent summaries. Labels containing only spaces, tabs or nonbreaking spaces count as missing, as do empty strings. Literal text labels such as `"NA"` and `"Missing"` remain categories. If you also use Table One's simple frequency tables, check the coding of blanks. That style includes recorded blank strings in its valid denominator.

Ordinal categories retain their defined order. Nominal categories appear in descending frequency order. The native frequency table lists at most 100 levels per variable, with a separate row for missing values when present. Check the note for each variable with omitted levels. The percentages use all eligible levels, including the ones left off the display.

`frequencies$asDF` stores proportions. `validPercent` divides by recorded cases and `totalPercent` by all cases, including missing values. A missing row has no valid percentage. For 40 High results among 120 recorded results in 300 cases, these are 33.3% and 13.3% respectively.

With dataset weights active, `rows` counts positive-weight records and `weight` sums their weights. Percentages use the corresponding weight totals. Fractional weights are retained and missing weights contribute zero. An unrecorded result on a zero-weight row is invisible to weighted missingness. Recheck completeness with weights off before quoting a draft summary about all records.

[Worked examples in jamovi and R](03-reportcat.Rmd)

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | `NULL` | factor |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | To Do | Html | No selection |
| `clinicalSummary` | Clinical Interpretation | Html | After successful analysis |
| `aboutAnalysis` | About This Analysis | Html | Always |
| `assumptions` | Data Quality & Assumptions | Html | After successful analysis |
| `text` | Variable Summaries | Html | After successful analysis |
| `frequencies` | Category Frequencies | Table | After successful analysis |
| `text1` | Summary Table | Html | After successful analysis |
| `reportSentences` | Copy-Ready Clinical Summary | Html | After successful analysis |

The visibility rules refer to selected options. A visible table can have no rows when the data do not support the requested calculation. Read the notices and table notes before reporting results.
