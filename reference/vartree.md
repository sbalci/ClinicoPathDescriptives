# Variable Tree

Generates hierarchical variable trees summarizing counts, percentages,
optional continuous variable summaries (mean/SD or median/IQR), and
ordered pattern or sequence tables across categorical variables.
Supports pruning small subgroups, following or pruning below specific
levels, reference-level percentages, and plain-language interpretation.

## Usage

``` r
vartree(
  data,
  vars = NULL,
  percvar = NULL,
  percvarLevel,
  summaryvar = NULL,
  summarystat = "meansd",
  cdigits = "auto",
  summarylocation = "leafonly",
  style = "default",
  palette = "default",
  prunebelow = NULL,
  pruneLevel1,
  pruneLevel2,
  follow = NULL,
  followLevel1,
  followLevel2,
  excl = FALSE,
  vp = TRUE,
  horizontal = FALSE,
  sline = TRUE,
  varnames = FALSE,
  nodelabel = TRUE,
  pct = FALSE,
  pctdigits = 0,
  showcount = TRUE,
  legend = FALSE,
  pattern = FALSE,
  sequence = FALSE,
  ptable = FALSE,
  mytitle = "",
  useprunesmaller = FALSE,
  prunesmaller = 5,
  showInterpretation = FALSE,
  maxwidth = 600
)
```

## Arguments

- data:

  The data as a data frame.

- vars:

  Categorical variables for tree construction.

- percvar:

  Reference variable for node percentages. With missing-value exclusion,
  a chosen reference level and percentages enabled, its missing values
  exclude cases from the entire tree and pattern table.

- percvarLevel:

  Specific level for percentage calculations.

- summaryvar:

  Continuous variable for statistical summaries (mean/SD or median/IQR)
  in tree nodes.

- summarystat:

  Summary statistic displayed for the continuous variable: parametric
  mean and sample SD, or nonparametric median and interquartile range
  (Q1, Q3) for skewed clinical measurements.

- cdigits:

  Decimal places for continuous summaries. 'auto' uses 1 decimal place
  for typical clinical scales (\[1, 1e9)), 3 decimal places for small
  scales (\[0.001, 1)), and 3 significant digits in scientific notation
  for extreme scales (\< 0.001 or \>= 1e9).

- summarylocation:

  Where to display statistical summaries in the tree. In pattern or
  sequence mode, 'leafonly' places summaries on each pattern/sequence
  node and 'allnodes' adds the root node.

- style:

  Visual style preset: default (gradient-colored nodes and labels),
  clean (white nodes, uncoloured labels), minimal (vtree's plain
  layout - one flat tone per level, uncoloured labels, and more space
  between nodes).

- palette:

  Node fill palette for the default style. 'default' uses vtree's own
  rotation (reds, blues, greens, ...); 'colorblind' rotates single-hue
  blue, orange, purple and brown palettes that stay distinct under the
  common color-vision deficiencies. Ignored by the clean and minimal
  styles.

- prunebelow:

  Variable for conditional pruning of tree branches.

- pruneLevel1:

  First level for pruning condition.

- pruneLevel2:

  Second level for pruning condition.

- follow:

  Variable for conditional following of tree branches.

- followLevel1:

  First level for follow condition.

- followLevel2:

  Second level for follow condition.

- excl:

  Exclude rows missing any tree variable, the selected continuous
  summary variable or an active reference variable. The reference is
  active only with a selected level and percentages enabled.

- vp:

  Calculate percentages based on valid (non-missing) values.

- horizontal:

  Display tree in horizontal orientation.

- sline:

  Display variable names and values on same line.

- varnames:

  Show variable names in tree nodes.

- nodelabel:

  Show labels for tree nodes.

- pct:

  Pattern or sequence percentages use all analyzed cases. Child nodes
  use their parent as the base. Reference percentages use recorded
  reference values within each node. With exclusion enabled and a
  reference level selected, this option can change the analyzed sample.

- pctdigits:

  Number of decimal places for displayed node, reference-level, and
  pattern-table percentages (0 to 2).

- showcount:

  Display counts in tree nodes.

- legend:

  Show legend for tree visualization.

- pattern:

  Generate a pattern tree showing each unique ordered combination of the
  selected variables as a single chain without arrowheads.

- sequence:

  Generate a sequence tree showing each unique ordered combination of
  the selected variables with directional arrows for temporal pathways.

- ptable:

  Display pattern table alongside tree.

- mytitle:

  Custom title for the tree root.

- useprunesmaller:

  Enable pruning of nodes with small counts.

- prunesmaller:

  Minimum count threshold for node pruning.

- showInterpretation:

  Generate and display automatic interpretation of tree results.

- maxwidth:

  Maximum rendered width of the tree, in points. A tree wider than this
  is scaled down (width and height together, so it is not distorted); a
  tree narrower than this is left at its natural size.

## Value

A results object containing:

|                          |     |     |     |     |                |
|--------------------------|-----|-----|-----|-----|----------------|
| `results$todo`           |     |     |     |     | a html         |
| `results$text1`          |     |     |     |     | a html         |
| `results$text2`          |     |     |     |     | a table        |
| `results$reportSentence` |     |     |     |     | a preformatted |
| `results$interpretation` |     |     |     |     | a html         |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$text2$asDF`

`as.data.frame(results$text2)`

## Examples

``` r
if (FALSE) { # \dontrun{
# percvarLevel, pruneLevel1, pruneLevel2, followLevel1 and followLevel2 are
# 'Level' options. The jamovi compiler forbids a default on those, so the
# generated R function takes them as REQUIRED arguments: pass NULL whenever
# the variable they belong to is not being used.

# Basic variable tree
vartree(
    data = histopathology,
    vars = c("Grade", "Sex"),
    style = "default",
    showInterpretation = TRUE,
    percvarLevel = NULL,
    pruneLevel1 = NULL,
    pruneLevel2 = NULL,
    followLevel1 = NULL,
    followLevel2 = NULL
)

# Mean and SD of a continuous variable inside every node
vartree(
    data = histopathology,
    vars = c("Group", "Grade"),
    summaryvar = "Age",
    summarylocation = "allnodes",
    style = "clean",
    showInterpretation = TRUE,
    percvarLevel = NULL,
    pruneLevel1 = NULL,
    pruneLevel2 = NULL,
    followLevel1 = NULL,
    followLevel2 = NULL
)
} # }
```
