# Variable Tree

Enhanced function for generating comprehensive tree summaries of
variables. Supports current CRAN vtree package with advanced styling,
statistical summaries, and interpretation features. Consolidates
functionality from legacy versions with modern vtree capabilities.

## Usage

``` r
vartree(
  data,
  vars = NULL,
  percvar = NULL,
  percvarLevel,
  summaryvar = NULL,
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
  showcount = TRUE,
  legend = FALSE,
  pattern = FALSE,
  sequence = FALSE,
  ptable = FALSE,
  mytitle = "",
  useprunesmaller = FALSE,
  prunesmaller = 5,
  showInterpretation = TRUE,
  maxwidth = 600
)
```

## Arguments

- data:

  The data as a data frame.

- vars:

  Categorical variables for tree construction.

- percvar:

  Variable for percentage calculations.

- percvarLevel:

  Specific level for percentage calculations.

- summaryvar:

  Continuous variable for statistical summaries (mean, SD) in tree
  nodes.

- summarylocation:

  Where to display statistical summaries in the tree.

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

  Exclude rows with missing values from analysis.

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

  Display percentages in tree nodes.

- showcount:

  Display counts in tree nodes.

- legend:

  Show legend for tree visualization.

- pattern:

  Generate pattern-based tree analysis.

- sequence:

  Generate sequence-based tree analysis.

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
| `results$notices`        |     |     |     |     | a preformatted |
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
