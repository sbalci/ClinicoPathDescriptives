# Venn Diagram Documentation

Open **Exploration > ClinicoPath Descriptive Plots > Venn Diagram**.
The tables below pair jamovi controls with arguments and results in `venn()`.

## Feature Summary

Choose a positive level for each of two to seven categorical variables.
The analysis counts unweighted records with all selected variables observed.
Other recorded levels are treated as negative. Check how unavailable and
indeterminate codes are stored. Numeric `NaN` and missing values are
excluded. A recorded text label `"NaN"` remains a selectable level.
If that label means unavailable, mark it missing before selecting levels.

In `histopathologyDescriptives.omv` choose `Present` for `LVI` and `PNI`.
In the corresponding R data, both are present in 37 of 248 complete records.
Adding `PreinvasiveComponent` gives 247 complete records and 36 positive for
both original sets. Ten of these are positive for all three.

- **Overlap calculations** reports inclusive counts. An exclusive region
  excludes records positive for additional sets. The denominator for
  percentages includes complete records outside all sets.
- Use classic Venn for two to four variables. With more sets choose the
  advanced Venn diagram or an UpSet plot. Filtering bars with `minSize` can
  hide combinations without changing the summary denominator.
- The membership table displays at most 100 analyzed records. Save
  `membershipGroups` in jamovi for the full assignment. Rows excluded for
  missing data remain missing. A change to a true level can change each
  row's group. Check the saved assignment against the membership table.
- Report the count alongside rare percentages. One shared positive record
  among 2,500 is 0.04%. The clinical and report text retain that precision.

See [Venn diagrams and UpSet plots](15-function-venn.Rmd) for the counts.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `var1` | Variable 1 (required) | Variable | - | permitted: factor, numeric |
| `var1true` | True level | Level | - | a level of `var1` |
| `var2` | Variable 2 (required) | Variable | - | permitted: factor, numeric |
| `var2true` | True level | Level | - | a level of `var2` |
| `var3` | Variable 3 (optional) | Variable | - | permitted: factor, numeric |
| `var3true` | True level | Level | - | a level of `var3` |
| `var4` | Variable 4 (optional) | Variable | - | permitted: factor, numeric |
| `var4true` | True level | Level | - | a level of `var4` |
| `var5` | Variable 5 (optional) | Variable | - | permitted: factor, numeric |
| `var5true` | True level | Level | - | a level of `var5` |
| `var6` | Variable 6 (optional) | Variable | - | permitted: factor, numeric |
| `var6true` | True level | Level | - | a level of `var6` |
| `var7` | Variable 7 (optional) | Variable | - | permitted: factor, numeric |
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
| `edgeAlpha` | Edge opacity | Number | `1` | 0 to 1 |
| `fillAlpha` | Fill opacity | Number | `0.5` | 0 to 1 |
| `showSetLabels` | Set names | Bool | `TRUE` |  |
| `setLabelColor` | Set label color | String | `"black"` |  |
| `fillColorMapping` | Fill color mapping | Bool | `TRUE` |  |
| `colorPalette` | Color palette | List | `"default"` | `default` = Default; `Blues` = Blues (sequential); `Greens` = Greens (sequential); `OrRd` = Orange-Red (sequential); `YlGnBu` = Yellow-Green-Blue (sequential); `PuBu` = Purple-Blue (sequential); `YlOrRd` = Yellow-Orange-Red (sequential); `viridis` = Viridis (perceptually uniform); `plasma` = Plasma (perceptually uniform); `magma` = Magma (perceptually uniform); `inferno` = Inferno (perceptually uniform); `cividis` = Cividis (colorblind-safe) |
| `showSetCalculations` | Set calculations | Bool | `FALSE` |  |
| `calculateOverlap` | Overlap calculations | Bool | `FALSE` |  |
| `calculateDiscern` | Unique member calculations | Bool | `FALSE` |  |
| `calculateUnite` | Union calculations | Bool | `FALSE` |  |
| `showMembershipTable` | Membership table | Bool | `FALSE` |  |
| `membershipGroups` | Membership groups | Output | - | adds a column to the dataset (jamovi only) |
| `showGlossary` | Statistical glossary | Bool | `FALSE` |  |

Pass every `Level` argument when calling the analysis from R. Use `NULL` for unused levels.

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
| `reportSentences` | Copy-Ready Report Sentences | Html | `(reportSentences \|\| explanatory)` |
| `assumptions` | Interpretation Guide & Assumptions | Html | `(assumptions \|\| explanatory)` |
| `setCalculations` | Set Calculations | Html | `(showSetCalculations)` |
| `membershipTable` | Membership Table | Table | `(showMembershipTable)` |
| `membershipGroups` | Add Membership Groups to Data | Output | Always |
| `glossary` | Statistical Glossary | Html | `(showGlossary)` |

The last column indicates which option enables a result. A condition such as
`option:value` requires that specific selection. Read any notices above the
results before interpreting the output.

## Changelog

The 1.2.0 guide clarifies the workbook settings, handling of incomplete
records and interpretation of counts and percentages.
