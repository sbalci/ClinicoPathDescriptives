# Alluvial Diagrams

Draws an alluvial diagram: a flow picture of how cases move between the
categories of several categorical variables. Ribbon width is the number
of cases taking that path; with the custom layout and a weight variable
it is the total of that weight over those cases, while the automatic
layout always counts cases. Every axis variable is drawn with its own
recorded values as the strata.

## Usage

``` r
alluvial(
  data,
  vars = NULL,
  condensationvar = NULL,
  excl = FALSE,
  marg = FALSE,
  fill = "first_variable",
  fillGgalluvial = NULL,
  orient = "vert",
  usetitle = FALSE,
  mytitle = "Alluvial Plot",
  maxvars = 8,
  showFlowTable = FALSE,
  colorPalette = "default",
  showCounts = FALSE,
  themeStyle = "jamovi",
  enhancedGradients = FALSE,
  plotSubtitle = "",
  weight = NULL,
  sankeyStyle = FALSE,
  curveType = "cubic",
  flowDirection = "left_right",
  engine = "easyalluvial",
  labelNodes = FALSE
)
```

## Arguments

- data:

  The data as a data frame.

- vars:

  a string naming the variables from `data` that contains the values
  used for the Alluvial Diagram.

- condensationvar:

  The starting variable for counting distinct paths as axes are added.
  The ratio is 100 times the number of distinct paths divided by the
  number of analyzed rows. Dataset frequencies expand rows unless an
  explicit weight variable is selected. With an explicit weight, the
  denominator counts source rows once. A value of 100 means every path
  is unique.

- excl:

  Exclude missing values from the analysis.

- marg:

  Include marginal plots.

- fill:

  A list for the argument fill for selecting the variable to be
  represented by color. Default is 'first_variable'.

- fillGgalluvial:

  A string naming the categorical variable from `data` that will be used
  to color the flows. Needs the custom layout.

- orient:

  Replaced by flowDirection and has no effect in jamovi. It is kept so
  that existing scripts and saved analyses load: in an R script, 'horr'
  still draws the diagram from top to bottom while flowDirection is
  'left_right'.

- usetitle:

  Use a custom title for the plot.

- mytitle:

  Title for the plot.

- maxvars:

  Maximum number of variables to include in the alluvial plot.

- showFlowTable:

  Add a table of every path through the plotted variables with the
  number of cases on it and its percentage of all plotted cases; with a
  weight variable in the custom layout, the weight total and percentage
  of total weight are listed as well. Rows are ordered by frequency
  (commonest first), or by weight total (largest weight first) when
  weighted.

- colorPalette:

  Color palette for the diagram flows. Choose 'jamovi' to follow
  jamovi's global palette.

- showCounts:

  Display count values on nodes.

- themeStyle:

  Theme style for the plot background and elements. Choose 'jamovi' to
  follow jamovi's global plot theme.

- enhancedGradients:

  Apply translucent flow shading with softened edges using a
  perceptually uniform palette (when Color palette is set to Default).

- plotSubtitle:

  Subtitle for the plot (shown below the title).

- weight:

  Optional weight for the flow width in the custom layout. When dataset
  weights are active, select the same frequency column to apply it once
  or turn off dataset weighting. With this weight selected, the
  condensation panel counts each analyzed source row once.

- sankeyStyle:

  Apply Sankey diagram styling (narrow nodes, sigmoid curves).

- curveType:

  Curve style for flows. Needs the custom layout.

- flowDirection:

  Direction of flow in the diagram.

- engine:

  How the diagram is built. 'easyalluvial' is the automatic layout,
  which counts cases and can add marginal plots. 'ggalluvial' is the
  custom layout, with a weight variable, a fill variable of its own,
  curve types, Sankey styling and node labels.

- labelNodes:

  Show node labels. Needs the custom layout.

## Value

A results object containing:

|                     |     |     |     |     |          |
|---------------------|-----|-----|-----|-----|----------|
| `results$todo`      |     |     |     |     | a html   |
| `results$flowTable` |     |     |     |     | a table  |
| `results$plot`      |     |     |     |     | an image |
| `results$plot2`     |     |     |     |     | an image |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$flowTable$asDF`

`as.data.frame(results$flowTable)`

## Examples

``` r
if (FALSE) { # \dontrun{
# Flow of lymphovascular invasion, perineural invasion and treatment group
alluvial(
    data = histopathology,
    vars = vars(LVI, PNI, Group))
} # }
```
