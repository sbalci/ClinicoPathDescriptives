# Age Pyramid Documentation

This note summarizes **Age Pyramid** (`agepyramid`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `agepyramid()` from R.

**Menu:** Exploration > ClinicoPath Descriptive Plots > Age Pyramid

## Feature Summary

Draws an age pyramid from an age variable and a gender variable, and tabulates the counts and percentages in each age band. Age bands can be set by width, by custom break points or from presets (WHO, pediatric, reproductive, geriatric, life course), and percentages can be taken within each gender or of the whole cohort. Dataset weights are applied when present.

Dataset weights set in jamovi are applied.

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

`Level` options cannot have a default, so they are required arguments in R; pass `NULL` for one that does not apply.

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

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.
