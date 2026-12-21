# Alluvial Diagrams Documentation

This note summarizes **Alluvial Diagrams** (`alluvial`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `alluvial()` from R.

**Menu:** Exploration > ClinicoPath Descriptive Plots > Alluvial Diagrams

## Feature Summary

Draws an alluvial diagram: a flow picture of how cases move between the categories of several categorical variables. Ribbon width is the number of cases taking that path; with the GG Alluvial engine and a weight variable it is the total of that weight over those cases, while the Easy Alluvial engine always counts cases. Every axis variable is drawn with its own recorded values as the strata.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | - |  |
| `condensationvar` | Condensation Variable | Variable | - |  |
| `excl` | Missing-value exclusion (NA) | Bool | `FALSE` |  |
| `marg` | Marginal plots | Bool | `FALSE` |  |
| `fill` | Fill by | List | `"first_variable"` | `first_variable` = First variable; `last_variable` = Last variable; `all_flows` = All flows; `values` = Values |
| `fillGgalluvial` | Fill Variable (GG Alluvial) | Variable | - |  |
| `orient` | Plot orientation | List | `"vert"` | `horr` = Horizontal; `vert` = Vertical |
| `usetitle` | Custom title | Bool | `FALSE` |  |
| `mytitle` | Title | String | `"Alluvial Plot"` |  |
| `maxvars` | Maximum variables | Integer | `8` | 2 to 20 |
| `showFlowTable` | Flow table | Bool | `FALSE` |  |
| `colorPalette` | Color palette | List | `"default"` | `default` = Default; `jamovi` = jamovi (follow global); `viridis` = Viridis; `plasma` = Plasma; `set3` = Set3; `pastel1` = Pastel1; `dark2` = Dark2 |
| `showCounts` | Counts on nodes | Bool | `FALSE` |  |
| `themeStyle` | Theme style | List | `"jamovi"` | `jamovi` = jamovi (follow global); `default` = Default; `minimal` = Minimal; `classic` = Classic; `grey` = Gray; `bw` = Black & White |
| `enhancedGradients` | Translucent flow shading | Bool | `FALSE` |  |
| `plotSubtitle` | Plot subtitle | String | `""` |  |
| `weight` | Weight Variable (Optional) | Variable | - | permitted: numeric |
| `sankeyStyle` | Sankey styling | Bool | `FALSE` |  |
| `curveType` | Curve type | List | `"cubic"` | `cubic` = Cubic (smooth); `linear` = Linear; `quintic` = Quintic (very smooth); `sine` = Sine; `arctangent` = Arctangent; `sigmoid` = Sigmoid (S-shaped) |
| `flowDirection` | Flow direction | List | `"left_right"` | `left_right` = Left to Right; `top_bottom` = Top to Bottom; `right_left` = Right to Left; `bottom_top` = Bottom to Top |
| `engine` | Plot engine | List | `"easyalluvial"` | `easyalluvial` = Easy Alluvial (automatic); `ggalluvial` = GG Alluvial (manual control) |
| `labelNodes` | Node labels | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | To Do | Html | Always |
| `flowTable` | Flow Table | Table | `(showFlowTable)` |
| `plot` | Alluvial Diagrams | Image | Always |
| `plot2` | Condensation Plot *condensationvar* | Image | `(condensationvar)` |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.
