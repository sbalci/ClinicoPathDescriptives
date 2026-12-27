# Alluvial Diagrams

Draws an alluvial diagram: a flow picture of how cases move between the
categories of several categorical variables. Ribbon width is the number
of cases taking that path; with the GG Alluvial engine and a weight
variable it is the total of that weight over those cases, while the Easy
Alluvial engine always counts cases. Every axis variable is drawn with
its own recorded values as the strata.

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
  explicit GG Alluvial weight is selected. With an explicit weight, the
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
  to color the flows in the ggalluvial plot.

- orient:

  Orientation of the plot. One of 'horr' (horizontal) or 'vert'
  (vertical). Superseded by flowDirection, which offers the same choices
  and more, so this setting is applied only while flowDirection is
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
  weight variable under the GG Alluvial engine, the weight total and
  percentage of total weight are listed as well. Rows are ordered by
  frequency (commonest first), or by weight total (largest weight first)
  when weighted under the GG Alluvial engine.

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

  Optional GG Alluvial weight for flow thickness. When dataset weights
  are active, select the same frequency column to apply it once or turn
  off dataset weighting. With this weight selected, the condensation
  panel counts each analyzed source row once.

- sankeyStyle:

  Apply Sankey diagram styling (narrow nodes, sigmoid curves).

- curveType:

  Curve style for flows. Requires ggalluvial engine.

- flowDirection:

  Direction of flow in the diagram.

- engine:

  Choose plotting engine: easyalluvial for automatic plots, ggalluvial
  for manual control with curve types and Sankey styling.

- labelNodes:

  Show node labels (for ggalluvial engine).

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
