# Summary of Continuous Variables Documentation

**Exploration > ClinicoPath Descriptives > Summary of Continuous Variables**

Each measurement uses its own available observations. Dataset weights are ignored. `statistics$asDF` contains unrounded numeric summaries, including sample SD and type 7 quartiles. The tables follow the number format of jamovi. Sentences and the styled table follow the precision of the data, with one more decimal for the mean and the SD. `decimal_places` is still accepted in R and ignored.

Use **Valid N** and **Missing** to check each denominator. The interpretation guidance shows extra precision for missing percentages close to 0% and 100%. For example, one missing result among 2,501 observations gives 0.040%. If a histogram would need more than 200 bars, a warning says that the variable has values far from the rest. Check for inconsistent units or missing-value codes.

`distribution_plots` draws one small histogram per variable and is on by default. In R, `text` is empty unless `summary_text = TRUE`, and `text1` is empty unless `styledTable = TRUE`.

`distr = TRUE` adds the **Distribution Diagnostics** table with Shapiro–Wilk for 3 to 5,000 nonconstant observations, type 1 skewness from three observations and type 1 Pearson kurtosis from four (normal reference 3). Interpret these with plots and the measurement process. Strong rounding, many ties or large offsets relative to the spread warrant extra care. Retain the original units when centering measurements for precision.

`outliers = TRUE` flags observations strictly below Q1 − 1.5 × IQR or above Q3 + 1.5 × IQR. The screen is withheld below four recorded observations, when Q1 equals Q3 or when more than two thirds of values are identical. The tie notice counts the repeated observations. A skipped screen leaves the number of flags undetermined. Investigate flags before any exclusion. No values are removed by this screen.

[Worked examples in jamovi and R](03-summarydata.Rmd)

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | `NULL` | numeric |
| `distr` | Distribution diagnostics | Bool | `FALSE` |  |
| `outliers` | Outlier detection | Bool | `FALSE` |  |
| `report_sentences` | Draft report sentences | Bool | `FALSE` |  |
| `show_guidance` | Interpretation guidance and glossary | Bool | `FALSE` |  |
| `distribution_plots` | Distribution plots | Bool | `TRUE` |  |
| `summary_text` | Summary sentences | Bool | `FALSE` |  |
| `styledTable` | Styled table | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | Data Information | Html | No selection |
| `statistics` | Descriptive Statistics | Table | `(vars)` |
| `distribution` | Distribution Diagnostics | Table | `(length(vars) > 0 && distr)` |
| `distributionPlots` | Distribution Plots | Image | `(length(vars) > 0 && distribution_plots)` |
| `text` | Summary Sentences | Html | `(length(vars) > 0 && summary_text)` |
| `text1` | Styled Table | Html | `(length(vars) > 0 && styledTable)` |
| `clinicalInterpretation` | Clinical Interpretation | Html | `(length(vars) > 0 && show_guidance)` |
| `aboutAnalysis` | About This Analysis | Html | `(show_guidance)` |
| `outlierReport` | Outlier Detection Results | Html | `(length(vars) > 0 && outliers)` |
| `reportSentences` | Draft Statistical Summary | Html | `(length(vars) > 0 && report_sentences)` |
| `glossary` | Statistical Glossary | Html | `(show_guidance)` |

The visibility rules refer to selected options. A visible table can have no rows when the data do not support the requested calculation. Read the notices and table notes before reporting results.
