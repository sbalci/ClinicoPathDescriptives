# Summary of Continuous Variables Documentation

**Exploration > ClinicoPath Descriptives > Summary of Continuous Variables**

Each measurement uses its own available observations. Dataset weights are ignored. `statistics$asDF` contains unrounded numeric summaries, including sample SD and type 7 quartiles. `decimal_places` changes reporting precision.

Use **Valid N** and **Missing** to check each denominator. The analysis displays extra precision for missing percentages close to 0% and 100%. For example, one missing result among 2,501 observations gives 0.040%. If a distant measurement would require more than 200 histogram bars, read the numeric summary and check for inconsistent units or missing-value codes.

`distr = TRUE` adds Shapiro–Wilk for 3 to 5,000 nonconstant observations, type 1 skewness from three observations and type 1 Pearson kurtosis from four (normal reference 3). Interpret these with plots and the measurement process. Strong rounding, many ties or large offsets relative to the spread warrant extra care. Retain the original units when centering measurements for precision.

`outliers = TRUE` flags observations strictly below Q1 − 1.5 × IQR or above Q3 + 1.5 × IQR. The screen is withheld below four recorded observations, when Q1 equals Q3 or when more than two thirds of values are identical. The tie notice counts the repeated observations. A skipped screen leaves the number of flags undetermined. Investigate flags before any exclusion. No values are removed by this screen.

[Worked examples in jamovi and R](03-summarydata.Rmd)

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | `NULL` | numeric |
| `distr` | Distribution diagnostics | Bool | `FALSE` |  |
| `decimal_places` | Decimal places | Integer | `2` | 0 to 5 |
| `outliers` | Outlier detection | Bool | `FALSE` |  |
| `report_sentences` | Draft report sentences | Bool | `FALSE` |  |
| `show_guidance` | Interpretation guidance and glossary | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | Data Information | Html | No selection |
| `text` | Measurement summaries (untitled) | Html | `(vars)` |
| `statistics` | Descriptive Statistics | Table | `(vars)` |
| `text1` | Continuous Data Plots | Html | `(vars)` |
| `clinicalInterpretation` | Clinical Interpretation | Html | `(length(vars) > 0 && show_guidance)` |
| `aboutAnalysis` | About This Analysis | Html | `(show_guidance)` |
| `outlierReport` | Outlier Detection Results | Html | `(length(vars) > 0 && outliers)` |
| `reportSentences` | Draft Statistical Summary | Html | `(length(vars) > 0 && report_sentences)` |
| `glossary` | Statistical Glossary | Html | `(show_guidance)` |

The visibility rules refer to selected options. A visible table can have no rows when the data do not support the requested calculation. Read the notices and table notes before reporting results.
