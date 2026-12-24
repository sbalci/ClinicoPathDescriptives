# Age Pyramid Documentation

Open **Exploration > ClinicoPath Descriptive Plots > Age Pyramid**.
The tables below pair jamovi controls with arguments and results in `agepyramid()`.

## Feature Summary

Draws age bands for the selected levels of a sex or gender variable. Use age in years and select each level explicitly. If only one
level is observed, specify that side and supply `NULL` for the other one
in R. Review the excluded rows in `dataInfo`.

The `agepyramid_test.omv` exercise uses `age` and `gender`. With the
five-year preset, 485 records have usable ages. The 13 female observations
below 5 years represent 5.1% of the 257 female observations, or 2.7% of the
485 analyzed observations. `pct_base` determines the denominator and
`plot_values` determines whether the bars show counts or percentages.

- Presets use left-closed bands. The geriatric preset retains a group below 65.
  The five-year preset combines all ages 85 and above. These groupings do
  not standardize rates.
- In custom mode, valid `custom_breaks` override `bin_width`. Ages below the
  first break are excluded. The last band is open-ended.
- When dataset weights are active, the table and bars use sums of positive
  weights, retaining fractional weights. Missing or zero weights are excluded.
  Report the analyzed row count separately. Two of four rows can account
  for 60% of the total weight. The natural-language summary identifies
  the weight denominator, including when only one observation contributes.
- Space custom breaks far enough apart to give the bands distinct labels.
  If the total weight is too large, divide every weight by the same
  positive factor and report the units used for the new totals.

See [Creating an age pyramid](06-agepyramid.Rmd) for the comparison.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `age` | Age | Variable | - | permitted: numeric, factor |
| `gender` | Gender | Variable | - | permitted: factor |
| `female` | Female level | Level | - | a level of `gender` |
| `male` | Male level | Level | - | a level of `gender` |
| `age_groups` | Age group preset | List | `"custom"` | `custom` = Custom (use bin width); `who` = WHO/UN standard (0-4, 5-9, ... 85+); `who_infant` = WHO abridged (<1, 1-4, 5-9, ... 85+); `pediatric` = Pediatric (<18); `reproductive` = Reproductive (15-49); `geriatric` = Geriatric (65+); `lifecourse` = Life course |
| `age_interval` | Age band boundaries | List | `"left"` | `left` = Left-closed [0,5) - age 5 starts the next band (WHO/UN standard); `right` = Right-closed (0,5] - age 5 closes the band |
| `bin_width` | Bin width (years) | Number | `5` | at least 0.01 |
| `custom_breaks` | Custom age breaks | String | `""` |  |
| `show_empty_bands` | Empty intermediate age bands | Bool | `FALSE` |  |
| `pct_base` | Percentage base | List | `"within_gender"` | `within_gender` = Within each gender (each column sums to 100%); `total` = Of all observations (both columns together sum to 100%) |
| `plot_values` | Bar values | List | `"count"` | `count` = Counts; `percent` = Percentages (using the percentage base) |
| `plot_title` | Plot title | String | `"Age Pyramid"` |  |
| `color_palette` | Color palette | List | `"standard"` | `standard` = Standard (pink/blue); `jamovi` = jamovi (follow global); `colorblind` = Colorblind-friendly; `grayscale` = Grayscale; `custom` = Custom colors |
| `female_color` | Female color | String | `"#E91E63"` |  |
| `male_color` | Male color | String | `"#2196F3"` |  |
| `originaltheme` | Original custom theme | Bool | `FALSE` |  |
| `enableGGCharts` | Split-panel pyramid | Bool | `FALSE` |  |
| `ggcharts_sort` | Bar order | List | `"no"` | `no` = No sorting; `ascending` = Ascending; `descending` = Descending |
| `ggcharts_colors` | Bar colors | List | `"default"` | `default` = Default (blue/orange); `jamovi` = jamovi (follow global); `standard` = Standard (pink/blue); `colorblind` = Colorblind-friendly; `grayscale` = Grayscale; `custom` = Custom colors |
| `ggcharts_color1` | First group color | String | `"#1F77B4"` |  |
| `ggcharts_color2` | Second group color | String | `"#FF7F0E"` |  |
| `ggcharts_title` | Split-panel plot title | String | `"Age Pyramid (Split-Panel)"` |  |
| `ggcharts_xlab` | X-axis label | String | `"Population"` |  |
| `showSummary` | Natural-language summary | Bool | `FALSE` |  |
| `showExplanations` | Method notes and caveats | Bool | `FALSE` |  |

Pass every `Level` argument when calling the analysis from R. Use `NULL` for unused levels.

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `welcome` | Getting Started | Html | Set by the analysis at run time |
| `dataInfo` | Data Summary | Table | Always |
| `pyramidTable` | Population Data | Table | Always |
| `plot` | Age Pyramid | Image | Always |
| `plotGGCharts` | Age Pyramid (Split-Panel) | Image | `(enableGGCharts)` |
| `summary` | Summary | Html | `(showSummary)` |
| `explanations` | Method Notes & Caveats | Html | `(showExplanations)` |

The last column indicates which option enables a result. A condition such as
`option:value` requires that specific selection. Read any notices above the
results before interpreting the output.

## Changelog

The 1.2.0 guide clarifies the workbook settings, handling of incomplete
records and interpretation of counts and percentages.
