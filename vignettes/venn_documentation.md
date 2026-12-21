# Venn Diagram Documentation

This note summarizes **Venn Diagram** (`venn`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `venn()` from R.

**Menu:** Exploration > ClinicoPath Descriptive Plots > Venn Diagram

## Feature Summary

Visualizes set overlaps across two to seven categorical variables using classic and advanced Venn diagrams and UpSet plots (UpSetR and ComplexUpset). Reports per-set positive counts, inclusive and exclusive intersection tables, case-level membership patterns, and optional saved membership group assignments.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `var1` | Variable 1 (required) | Variable | - | permitted: factor |
| `var1true` | True level | Level | - | a level of `var1` |
| `var2` | Variable 2 (required) | Variable | - | permitted: factor |
| `var2true` | True level | Level | - | a level of `var2` |
| `var3` | Variable 3 (optional) | Variable | - | permitted: factor |
| `var3true` | True level | Level | - | a level of `var3` |
| `var4` | Variable 4 (optional) | Variable | - | permitted: factor |
| `var4true` | True level | Level | - | a level of `var4` |
| `var5` | Variable 5 (optional) | Variable | - | permitted: factor |
| `var5true` | True level | Level | - | a level of `var5` |
| `var6` | Variable 6 (optional) | Variable | - | permitted: factor |
| `var6true` | True level | Level | - | a level of `var6` |
| `var7` | Variable 7 (optional) | Variable | - | permitted: factor |
| `var7true` | True level | Level | - | a level of `var7` |
| `show_upsetR` | Classic UpSet plot | Bool | `FALSE` |  |
| `show_complexUpset` | Annotated UpSet plot | Bool | `FALSE` |  |
| `show_ggvenn` | Classic Venn diagram | Bool | `TRUE` |  |
| `show_ggVennDiagram` | Advanced Venn diagram | Bool | `FALSE` |  |
| `sortBy` | Sort intersections by | List | `"freq"` | `freq` = Frequency; `degree` = Degree; `none` = None |
| `minSize` | Minimum intersection size | Integer | `0` | at least 0 |
| `showAnnotations` | Intersection labels (classic counts, annotated percentages) | Bool | `FALSE` |  |
| `explanatory` | All explanatory panels | Bool | `FALSE` |  |
| `aboutAnalysis` | About this analysis | Bool | `FALSE` |  |
| `clinicalSummary` | Clinical summary | Bool | `FALSE` |  |
| `reportSentences` | Report sentences | Bool | `FALSE` |  |
| `assumptions` | Assumptions | Bool | `FALSE` |  |
| `shapeType` | Venn diagram shape | List | `"auto"` | `auto` = Automatic; `circle` = Circle; `ellipse` = Ellipse; `polygon` = Polygon; `triangle` = Triangle |
| `regionLabels` | Region labels | List | `"count"` | `count` = Count; `percent` = Percent; `both` = Both count and percent; `none` = None |
| `labelGeometry` | Label style | List | `"label"` | `label` = Label (with background); `text` = Text (no background) |
| `labelPrecisionDigits` | Percentage decimal places | Integer | `1` | 0 to 3 |
| `setNameSize` | Set name size | Number | `5` | 1 to 20 |
| `labelSize` | Region label size | Number | `4` | 1 to 20 |
| `edgeSize` | Edge line width | Number | `1` | 0.1 to 5 |
| `edgeColor` | Edge color | String | `"black"` |  |
| `edgeLineType` | Edge line type | List | `"solid"` | `solid` = Solid; `dashed` = Dashed; `dotted` = Dotted; `dotdash` = Dot-dash; `longdash` = Long dash; `twodash` = Two dash |
| `edgeAlpha` | Edge transparency | Number | `1` | 0 to 1 |
| `fillAlpha` | Fill transparency | Number | `0.5` | 0 to 1 |
| `showSetLabels` | Set names | Bool | `TRUE` |  |
| `setLabelColor` | Set label color | String | `"black"` |  |
| `fillColorMapping` | Fill color mapping | Bool | `TRUE` |  |
| `colorPalette` | Color palette | List | `"default"` | `default` = Default; `Blues` = Blues (Sequential); `Greens` = Greens (Sequential); `OrRd` = Orange-Red (Sequential); `YlGnBu` = Yellow-Green-Blue (Sequential); `PuBu` = Purple-Blue (Sequential); `YlOrRd` = Yellow-Orange-Red (Sequential); `viridis` = Viridis (Perceptually Uniform); `plasma` = Plasma (Perceptually Uniform); `magma` = Magma (Perceptually Uniform); `inferno` = Inferno (Perceptually Uniform); `cividis` = Cividis (Colorblind-Safe) |
| `showSetCalculations` | Set calculations | Bool | `FALSE` |  |
| `calculateOverlap` | Overlap calculations | Bool | `FALSE` |  |
| `calculateDiscern` | Unique member calculations | Bool | `FALSE` |  |
| `calculateUnite` | Union calculations | Bool | `FALSE` |  |
| `showMembershipTable` | Membership table | Bool | `FALSE` |  |
| `membershipGroups` | Add membership groups to data | Output | - | adds a column to the dataset (jamovi only) |
| `showGlossary` | Statistical glossary | Bool | `FALSE` |  |

`Level` options cannot have a default, so they are required arguments in R; pass `NULL` for one that does not apply.

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `welcome` | Welcome | Html | Always |
| `summary` | Summary of True Counts | Table | Always |
| `plotGgvenn` | Classic Venn Diagram | Image | `(show_ggvenn)` |
| `plotGgVennDiagram` | Advanced Venn Diagram | Image | `(show_ggVennDiagram)` |
| `plotUpsetR` | Classic UpSet Plot | Image | `(show_upsetR)` |
| `plotComplexUpset` | Annotated UpSet Plot | Image | `(show_complexUpset)` |
| `aboutAnalysis` | About This Analysis | Html | `(aboutAnalysis \|\| explanatory)` |
| `clinicalSummary` | Clinical Summary | Html | `(clinicalSummary \|\| explanatory)` |
| `reportSentences` | Copy-Ready Clinical Summary | Html | `(reportSentences \|\| explanatory)` |
| `assumptions` | Interpretation Guide & Assumptions | Html | `(assumptions \|\| explanatory)` |
| `setCalculations` | Set Calculations | Html | `(showSetCalculations)` |
| `membershipTable` | Membership Table | Table | `(showMembershipTable)` |
| `membershipGroups` | Add Membership Groups to Data | Output | Always |
| `glossary` | Statistical Glossary | Html | `(showGlossary)` |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.
