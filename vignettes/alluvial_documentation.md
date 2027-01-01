# Alluvial Diagrams Documentation

Open **Exploration > ClinicoPath Descriptive Plots > Alluvial Diagrams**.
The tables below pair jamovi controls with arguments and results in `alluvial()`.

## Feature Summary

Each ribbon represents records with a particular combination of categories.
The order of the axes is chosen by the analyst. Interpret it as a time
sequence only for measurements recorded in that order.

In `histopathologyDescriptives.omv` select `TStage`, `LVI`, `PNI` and
`Mortality5yr`. With missing-value exclusion and the flow table enabled,
the corresponding R dataset has 246 complete records across those four
columns. The most frequent path has 23 records (9.35%).

- **Layout** sets how the diagram is drawn. The automatic layout counts rows.
  The custom layout can use a numeric `weight`. If the active dataset weight
  matches the explicit weight, it counts once. Conflicting weights stop the analysis. Check the total
  against the source. A weight sum can differ from the number of people.
- Missing or zero explicit weights do not contribute to weighted ribbons.
  With `excl = TRUE`, missing values in an active **Fill variable** of the
  custom layout also exclude records. With `excl = FALSE`, missing categories remain visible.
- The condensation plot counts paths per 100 rows. Starting with
  `condensationvar` it adds the axis producing the fewest paths at each step.
  With an explicit weight in the custom layout, the panel counts each source
  row once. Otherwise active dataset frequencies expand rows first. Three
  distinct source rows with frequencies 1, 2 and 3 give 100 or 50 paths
  per 100 rows respectively. The panel can also use a different subset
  from the main diagram. Review the sample notice.
- **Flow direction** replaces the earlier **Plot orientation**. In R,
  `orient = "horr"` still draws from top to bottom and adds a notice that
  names `flowDirection = "top_bottom"`.
- Invalid axes and conflicting weights stop the analysis. If only the
  condensation variable is unsuitable, the main diagram remains available.

See [Alluvial diagrams](05-alluvial.Rmd) for a frequency example.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `vars` | Variables | Variables | - |  |
| `condensationvar` | Condensation variable | Variable | - |  |
| `excl` | Missing-value exclusion (NA) | Bool | `FALSE` |  |
| `marg` | Marginal plots | Bool | `FALSE` |  |
| `fill` | Fill by | List | `"first_variable"` | `first_variable` = First variable; `last_variable` = Last variable; `all_flows` = All flows; `values` = Values |
| `fillGgalluvial` | Fill variable | Variable | - |  |
| `orient` | (not in the panel, use `flowDirection`) | List | `"vert"` | `horr` = Horizontal; `vert` = Vertical |
| `usetitle` | Custom title | Bool | `FALSE` |  |
| `mytitle` | Title | String | `"Alluvial Plot"` |  |
| `maxvars` | Maximum variables | Integer | `8` | 2 to 20 |
| `showFlowTable` | Flow table | Bool | `FALSE` |  |
| `colorPalette` | Color palette | List | `"default"` | `default` = Default; `jamovi` = jamovi (follow global); `viridis` = Viridis; `plasma` = Plasma; `set3` = Set3; `pastel1` = Pastel1; `dark2` = Dark2 |
| `showCounts` | Counts on nodes | Bool | `FALSE` |  |
| `themeStyle` | Theme style | List | `"jamovi"` | `jamovi` = jamovi (follow global); `default` = Default; `minimal` = Minimal; `classic` = Classic; `grey` = Gray; `bw` = Black & White |
| `enhancedGradients` | Translucent flow shading | Bool | `FALSE` |  |
| `plotSubtitle` | Plot subtitle | String | `""` |  |
| `weight` | Weight variable | Variable | - | permitted: numeric |
| `sankeyStyle` | Sankey styling | Bool | `FALSE` |  |
| `curveType` | Curve type | List | `"cubic"` | `cubic` = Cubic (smooth); `linear` = Linear; `quintic` = Quintic (very smooth); `sine` = Sine; `arctangent` = Arctangent; `sigmoid` = Sigmoid (S-shaped) |
| `flowDirection` | Flow direction | List | `"left_right"` | `left_right` = Left to Right; `top_bottom` = Top to Bottom; `right_left` = Right to Left; `bottom_top` = Bottom to Top |
| `engine` | Layout | List | `"easyalluvial"` | `easyalluvial` = Automatic layout; `ggalluvial` = Custom layout (weights, curves, node labels) |
| `labelNodes` | Node labels | Bool | `FALSE` |  |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `todo` | To Do | Html | No selection |
| `flowTable` | Flow Table | Table | `(showFlowTable)` |
| `plot` | Alluvial Diagrams | Image | Always |
| `plot2` | Condensation Plot *condensationvar* | Image | `(condensationvar)` |

The last column indicates which option enables a result. A condition such as
`option:value` requires that specific selection. Read any notices above the
results before interpreting the output.

## Changelog

The 1.2.0 guide clarifies the workbook settings, handling of incomplete
records and interpretation of counts and percentages.
