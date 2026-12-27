# Categorize Continuous Variables

Converts a continuous numeric variable into an ordered set of categories
using equal-width intervals, sample quantiles (Hyndman-Fan type 7),
hand-entered break points, mean +/- SD bands, a median split, or
Fisher-Jenks natural breaks. Reports the break points and the resulting
category frequencies, draws the distribution with the boundaries marked,
and can add the categorized variable straight to the dataset. Break
points and frequencies treat each row as one observation; aggregate to
patient level first when multiple specimens per patient are present.

## Usage

``` r
categorize(
  data,
  var = NULL,
  method = "quantile",
  nbins = 4,
  breaks = "",
  sdmult = 1,
  seed = 20240101,
  labels = "auto",
  customlabels = "",
  newvarname = "",
  excludeoutofrange = FALSE,
  includelowest = TRUE,
  rightclosed = TRUE,
  ordered = TRUE,
  excl = TRUE,
  showcode = TRUE,
  showplot = TRUE,
  showsummary = FALSE
)
```

## Arguments

- data:

  The data as a data frame.

- var:

  A numeric variable to be categorized into bins.

- method:

  Method for creating bins. Options are 'equal' for equal-width
  intervals, 'quantile' for quantile-based bins, 'manual' for custom
  break points, 'meansd' for cut points at the mean and at mean +/- k SD
  (four bands, following IBM SPSS Statistics Visual Binning; a band that
  falls outside the data is dropped and reported), 'median' for median
  split, or 'jenks' for Fisher-Jenks natural breaks clustering. Jenks
  breaks are computed exactly up to 20000 observations (or whenever
  there are 3000 or fewer distinct values); above both thresholds
  classInt works from a fixed-seed subsample and a note reports its
  exact size. Repeated runs always give identical break points.

- nbins:

  Number of categories to create (2-20). Used for equal, quantile, and
  jenks methods.

- breaks:

  Comma-separated break points for manual binning (e.g., "0, 25, 50, 75,
  100"). Use a period as the decimal separator (2.5, not 2,5): the comma
  only separates break points. Entries are sorted and duplicates
  removed, and the data minimum and maximum are added around them unless
  out-of-range exclusion is on.

- sdmult:

  Multiplier for standard deviation when using meansd method (default =
  1).

- seed:

  Random seed for natural breaks (Jenks) above 20000 observations when
  more than 3000 distinct values are present, where break points are
  computed on a random subsample. The break points table names the seed
  whenever it was used. The default reproduces the previous fixed
  behavior.

- labels:

  How to label the resulting categories.

- customlabels:

  Comma-separated custom labels (e.g., "Low, Medium, High"). Must match
  the number of categories.

- newvarname:

  Name for the new categorized variable, used both for the column added
  to the dataset and in the generated R code. Leave empty to name it
  after the source variable with a '\_cat' suffix.

- excludeoutofrange:

  Applies to the 'manual' method only. By default the break points are
  extended to the data minimum and maximum, so every observation falls
  in a category and no case is lost. Set this to TRUE to keep the break
  points exactly as entered and drop observations that fall outside
  them; the number excluded is reported. Has no effect on the computed
  methods, whose break points already span the data.

- includelowest:

  If TRUE, closes the open outer boundary (the minimum in the first
  interval when rightclosed = TRUE, or the maximum in the last interval
  when rightclosed = FALSE; corresponds to include.lowest in cut()).

- rightclosed:

  If TRUE, intervals are right-closed (left-open). If FALSE, left-closed
  (right-open).

- ordered:

  If TRUE, creates an ordered factor to preserve category ordering, and
  the variable added to the dataset is marked as ordinal rather than
  nominal so the category order is kept in later analyses.

- excl:

  If TRUE (default), the percentages in the frequency table are taken
  over the categorized observations only, and missing or out-of-range
  rows carry no percentage. If FALSE, every row of the data is used as
  the denominator, so the missing and out-of-range rows carry their own
  share and the category percentages no longer sum to 100 on their own.
  Break points are always computed from the non-missing values.

- showcode:

  Display R code to reproduce the categorization.

- showplot:

  Display a histogram/density plot showing the original distribution and
  cut points.

- showsummary:

  Display a copy-ready plain-language methods and results sentence
  summarizing the categorization, break points, and category
  frequencies.

## Value

A results object containing:

|                            |     |     |     |     |           |
|----------------------------|-----|-----|-----|-----|-----------|
| `results$todo`             |     |     |     |     | a html    |
| `results$summaryText`      |     |     |     |     | a html    |
| `results$freqTable`        |     |     |     |     | a table   |
| `results$breakpointsTable` |     |     |     |     | a table   |
| `results$plot`             |     |     |     |     | an image  |
| `results$rcode`            |     |     |     |     | a html    |
| `results$reportSentence`   |     |     |     |     | a html    |
| `results$addtodata`        |     |     |     |     | an output |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$freqTable$asDF`

`as.data.frame(results$freqTable)`

## Examples

``` r
if (FALSE) { # \dontrun{
# Age split into quartiles
categorize(
    data = histopathology,
    var = Age,
    method = 'quantile',
    nbins = 4)
} # }
```
