# Variable Tree Documentation

Open **Exploration > ClinicoPath Descriptive Plots > Variable Tree**.
The tables below pair jamovi controls with arguments and results in `vartree()`.

## Feature Summary

A tree displays subgroup counts and optional percentages or summaries.
In `histopathologyDescriptives.omv`, try `Race` followed by `Sex`, then
reverse the order. A first split answers a different question from a
split within a subgroup. Sequence arrows follow the order supplied.
Turn off dataset weighting to count source records. Empty labels form a
separate category shown as `(Blank)` with a suffix if needed. Recode them
as missing if that is what they mean. The report distinguishes visible
combinations from the total observed before pruning.

- In ordinary trees, `vp = TRUE` excludes missing values for the current
  split from the parent denominator. The first split of a multi-variable
  pattern tree and its table use the analyzed sample size.
- With percentages active, `percvarLevel` reports the fraction of known
  `percvar` values matching that level in the subgroup. When `excl = TRUE`,
  missing active reference or summary values can remove a row from the tree.
- In a pattern table with three records and no pruning, two records sharing
  a pattern give 66.7%. The column follows the number format of jamovi, and
  **Percentage decimals** applies to the tree. In R, `text2$asDF$pct` is an
  unrounded proportion, 0.667 here.
- A node with one usable measurement has a mean but no sample SD. Report
  the measurement units for both values when an SD is available.
- Small-node pruning hides counts strictly below `prunesmaller`. It leaves
  the denominator unchanged. Check the rendered nodes before quoting the
  report sentence, especially after pruning or if a summary variable lacks
  usable values.

See [Hierarchical variable trees](13-vartree.Rmd) for the pattern table
and reference denominator example.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | - | permitted: factor |
| `percvar` | Variable for percentage | Variable | - | permitted: factor |
| `percvarLevel` | Reference level | Level | - | a level of `percvar` |
| `summaryvar` | Continuous variable for summaries | Variable | - | permitted: numeric |
| `summarystat` | Summary statistic | List | `"meansd"` | `meansd` = Mean and SD; `medianiqr` = Median and IQR |
| `cdigits` | Summary decimal places | List | `"auto"` | `auto` = Auto (scale-aware); `0` = 0; `1` = 1; `2` = 2; `3` = 3; `4` = 4 |
| `summarylocation` | Summary location | List | `"leafonly"` | `allnodes` = All nodes; `leafonly` = Leaf nodes only |
| `style` | Visual style | List | `"default"` | `default` = Default; `clean` = Clean; `minimal` = Minimal |
| `palette` | Color palette | List | `"default"` | `default` = Default; `colorblind` = Color-blind safe |
| `prunebelow` | Prune below | Variable | - | permitted: factor |
| `pruneLevel1` | Level 1 | Level | - | a level of `prunebelow` |
| `pruneLevel2` | Level 2 | Level | - | a level of `prunebelow` |
| `follow` | Follow below | Variable | - | permitted: factor |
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

Pass every `Level` argument when calling the analysis from R. Use `NULL` for unused levels.

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | To Do | Html | Always |
| `text1` | Variable Tree | Html | Always |
| `text2` | Pattern Table | Table | `(pattern && ptable)` |
| `reportSentence` | Copy-Ready Report Sentence | Preformatted | `(showInterpretation)` |
| `interpretation` | Clinical Interpretation | Html | `(showInterpretation)` |

The last column indicates which option enables a result. A condition such as
`option:value` requires that specific selection. Read any notices above the
results before interpreting the output.

## Changelog

The 1.2.0 guide clarifies the workbook settings, handling of incomplete
records and interpretation of counts and percentages.
