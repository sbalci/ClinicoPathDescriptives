# Variable Tree Documentation

This note summarizes **Variable Tree** (`vartree`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `vartree()` from R.

**Menu:** Exploration > ClinicoPath Descriptive Plots > Variable Tree

## Feature Summary

Generates hierarchical variable trees summarizing counts, percentages, optional continuous variable summaries (mean/SD or median/IQR), and ordered pattern or sequence tables across categorical variables. Supports pruning small subgroups, following or pruning below specific levels, reference-level percentages, and plain-language interpretation.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables for Tree Analysis | Variables | - | permitted: factor |
| `percvar` | Reference Variable for Percentages | Variable | - | permitted: factor |
| `percvarLevel` | Reference level | Level | - | a level of `percvar` |
| `summaryvar` | Continuous Variable (for summary statistics) | Variable | - | permitted: numeric |
| `summarystat` | Summary statistic | List | `"meansd"` | `meansd` = Mean and SD; `medianiqr` = Median and IQR |
| `cdigits` | Summary decimal places | List | `"auto"` | `auto` = Auto (scale-aware); `0` = 0; `1` = 1; `2` = 2; `3` = 3; `4` = 4 |
| `summarylocation` | Summary location | List | `"leafonly"` | `allnodes` = All nodes; `leafonly` = Leaf nodes only |
| `style` | Visual style | List | `"default"` | `default` = Default; `clean` = Clean; `minimal` = Minimal |
| `palette` | Color palette | List | `"default"` | `default` = Default; `colorblind` = Color-blind safe |
| `prunebelow` | Prune Below | Variable | - | permitted: factor |
| `pruneLevel1` | Level 1 | Level | - | a level of `prunebelow` |
| `pruneLevel2` | Level 2 | Level | - | a level of `prunebelow` |
| `follow` | Follow Below | Variable | - | permitted: factor |
| `followLevel1` | Level 1 | Level | - | a level of `follow` |
| `followLevel2` | Level 2 | Level | - | a level of `follow` |
| `excl` | Missing-value exclusion (NA) | Bool | `FALSE` |  |
| `vp` | Valid percentages | Bool | `TRUE` |  |
| `horizontal` | Horizontal layout | Bool | `FALSE` |  |
| `sline` | Same-line labels | Bool | `TRUE` |  |
| `varnames` | Variable names | Bool | `FALSE` |  |
| `nodelabel` | Node labels | Bool | `TRUE` |  |
| `pct` | Percentages (reference affects exclusions) | Bool | `FALSE` |  |
| `pctdigits` | Percentage decimals | Integer | `0` | 0 to 2 |
| `showcount` | Counts | Bool | `TRUE` |  |
| `legend` | Legend | Bool | `FALSE` |  |
| `pattern` | Pattern tree | Bool | `FALSE` |  |
| `sequence` | Sequence tree | Bool | `FALSE` |  |
| `ptable` | Pattern table | Bool | `FALSE` |  |
| `mytitle` | Root title | String | `""` |  |
| `useprunesmaller` | Small-node pruning | Bool | `FALSE` |  |
| `prunesmaller` | Prune counts < | Integer | `5` | at least 2 |
| `showInterpretation` | Interpretation | Bool | `FALSE` |  |
| `maxwidth` | Maximum width | Integer | `600` | at least 100 |

`Level` options cannot have a default, so they are required arguments in R; pass `NULL` for one that does not apply.

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | To Do | Html | Always |
| `text1` | Variable Tree | Html | Always |
| `text2` | Pattern Table | Table | `(pattern && ptable)` |
| `reportSentence` | Copy-Ready Report Sentence | Preformatted | `(showInterpretation)` |
| `interpretation` | Clinical Interpretation | Html | `(showInterpretation)` |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.
