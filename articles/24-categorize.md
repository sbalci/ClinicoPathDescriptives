# Vignette: Categorizing Continuous Variables for Clinicopathological Reporting

## What this analysis is for

[`categorize()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/categorize.md)
turns one continuous numeric variable into a factor, using a binning
rule you choose, and reports the resulting break points, the frequency
of each category, a distribution plot with the cut-points drawn on it,
and the R code that reproduces the same recoding with the `jmvcore`
package.

Use categories to describe a prespecified reporting rule. For example, a
study might report the distribution of a proliferation index or tumor
size across fixed intervals. The module shows exactly where the
boundaries fall and how many observations each interval contains. It
cannot validate a clinical cutoff, determine a disease stage, or assess
treatment eligibility. All boundaries below illustrate the options on
simulated data.

## The statistical caveat, up front

Cutting a continuous measurement into categories throws information
away. It costs power, it makes the result depend on where you happened
to put the boundary, and it hides dose-response relationships by
pretending that two patients on either side of a threshold differ while
two patients at opposite ends of the same band do not. Optimal or
“data-derived” cut-points found by trying several thresholds and keeping
the most significant one are the worst case: they inflate the type I
error rate and rarely replicate.

> Altman DG, Royston P. **The cost of dichotomising continuous
> variables.** *BMJ* 2006;332:1080. <doi:10.1136/bmj.332.7549.1080>

The analysis itself repeats this citation in its completion notice.
Categorize when there is a clinical reason to - an established reporting
threshold, a guideline stage definition, a decision rule that a
clinician will actually act on - and keep the continuous variable in the
model whenever you can.

## Example data

``` r

set.seed(42)
n <- 240

path_data <- data.frame(
  Ki67_Index   = pmin(pmax(rnorm(n, mean = 22, sd = 15), 0), 95),
  TumorSize_mm = rlnorm(n, meanlog = 3, sdlog = 0.5),
  Marker       = rnorm(n, mean = 68, sd = 22)
)

head(path_data)
```

``` r

library(ClinicoPathDescriptives)
```

## Binning methods

The `method` option is a list with exactly six levels: `equal`,
`quantile` (the default), `manual`, `meansd`, `median`, `jenks`.

### `quantile` - equal numbers per group (default)

Break points are the R type 7 sample quantiles at
`seq(0, 1, length.out = nbins + 1)`, de-duplicated. Every category holds
roughly the same number of patients, which is what you want for
tertiles, quartiles or a median-free “balanced” split.

``` r

res_q <- categorize(
    data   = path_data,
    var    = "Ki67_Index",
    method = "quantile",   # default
    nbins  = 4             # default 4 -> quartiles
)

res_q$freqTable
res_q$breakpointsTable
```

Tied values collapse bins: if you ask for four quartiles of a variable
where a quarter of the cases share one value, you may get three. The
analysis raises a *bin collapse* warning when the number of categories
it managed to build differs from `nbins`, because calling the result
“quartiles” would then be wrong.

### `equal` - equal-width intervals

`seq(min(x), max(x), length.out = nbins + 1)`. Bands are the same width
on the measurement scale, so counts can be wildly unequal on a skewed
variable such as tumor size. Use it when the width itself is the
meaningful thing (10 mm steps), not when you want comparable group
sizes.

``` r

res_eq <- categorize(
    data   = path_data,
    var    = "TumorSize_mm",
    method = "equal",
    nbins  = 5
)
```

### `manual` - your own cut-points

`breaks` is a **string** of comma-separated numbers (it is a `String`
option, not a numeric vector). They are parsed, trimmed and sorted for
you.

``` r

res_manual <- categorize(
    data   = path_data,
    var    = "Marker",
    method = "manual",
    breaks = "30, 60, 90",     # illustrative cut-points in marker units
    labels = "custom",
    customlabels = "Up to 30, Above 30 to 60, Above 60 to 90, Above 90"
)

res_manual$breakpointsTable
```

By default the outer break points are **extended** to the data minimum
and maximum - a value below 30 or above 90 is not lost, it simply joins
the first or last band. That is why the example above yields four
categories from three entered break points: the observed minimum and
maximum are prepended and appended. Count the categories before you
write the labels.

`nbins` is ignored for this method; the number of categories is
determined by the break points.

### `meansd` - mean +/- k standard deviations

Break points are
`c(min(x), mean - sdmult * sd, mean, mean + sdmult * sd, max(x))`,
i.e. **up to four** categories regardless of `nbins`. `sdmult` is a
number between 0.5 and 3, default 1. On a skewed or bounded variable
`mean - sdmult * sd` can fall at or below the minimum (or
`mean + sdmult * sd` at or above the maximum); that boundary is then
dropped, you get three (or two) categories, and a notice says which band
fell outside the data.

``` r

res_sd <- categorize(
    data   = path_data,
    var    = "Ki67_Index",
    method = "meansd",
    sdmult = 1        # default; 0.5 to 3 permitted
)
```

Both the mean and the SD are pulled by outliers, so a handful of extreme
values will drag every boundary. The analysis screens for extreme values
with a 3 x IQR rule and warns you when it finds any, suggesting
`quantile` or `jenks` instead. A constant variable or fewer than two
observed values stops the analysis. For manual intervals, leaving the
break points blank displays entry instructions. An invalid entry such as
`2,5 7,5` stops the calculation. Enter `2.5, 7.5` for two decimal
thresholds.

### `median` - dichotomization at the median

Break points are `c(min(x), median(x), max(x))`: two groups, `nbins`
ignored. Convenient, ubiquitous in the pathology literature, and
precisely the practice Altman and Royston were writing against. Prefer a
guideline threshold via `manual` when one exists.

``` r

res_med <- categorize(
    data   = path_data,
    var    = "Ki67_Index",
    method = "median",
    labels = "semantic"    # -> "Low", "High"
)
```

### `jenks` - natural breaks

Fisher-Jenks natural breaks, computed with
`classInt::classIntervals(x, n = nbins, style = "jenks")`. It places
boundaries to minimize the within-class sum of squared deviations from
class means. The resulting groups depend on the observed distribution
and have no inherent clinical meaning.

`classInt` is consulted at run time; if it is not installed the analysis
falls back to quantile break points and tells you so in a warning.
Install it with `install.packages("classInt")` to get true Jenks
optimization.

Up to 20,000 observations (or whenever there are 3,000 or fewer distinct
values) the breaks are computed on all the data. Above both limits
`classInt` works from a random subsample; `seed` (default `20240101`)
fixes that subsample so repeated runs give the same break points, and a
notice reports that subsampling was used.

``` r

res_jk <- categorize(
    data   = path_data,
    var    = "Ki67_Index",
    method = "jenks",
    nbins  = 3
)
```

## Number of categories

`nbins` is an integer between 2 and 20, default 4. It is used by
`equal`, `quantile` and `jenks` only - `manual` takes its category count
from the break points, `meansd` produces up to four bands. A median
split requires the median to be strictly inside the observed range.

## Labeling the categories

`labels` has five levels:

| `labels` | What you get |
|----|----|
| `auto` (default) | Interval notation built from the break points, e.g. `[0.0, 12.4]`, `(12.4, 20.7]` - brackets follow the closure options below |
| `semantic` | 2 bins: Low / High. 3: Low / Medium / High. 4: Low / Medium-Low / Medium-High / High. 5: Very Low / Low / Medium / High / Very High. 6: Very Low / Low / Medium-Low / Medium-High / High / Very High. 7: Very Low / Low / Medium-Low / Medium / Medium-High / High / Very High. More than 7: `Level 1`, `Level 2`, … |
| `numbered` | `1`, `2`, `3`, … |
| `lettered` | `A`, `B`, `C`, … |
| `custom` | Your own names, from `customlabels` |

`customlabels` is a comma-separated string. It must supply exactly as
many labels as there are categories, and they must be unique; if the
count does not match or a label is duplicated the analysis warns and
falls back to `Category 1`, `Category 2`, … rather than silently merging
levels. Count the categories first - remember that `manual` extends the
outer breaks.

``` r

res_lab <- categorize(
    data         = path_data,
    var          = "Ki67_Index",
    method       = "quantile",
    nbins        = 3,
    labels       = "custom",
    customlabels = "Lower third, Middle third, Upper third"
)
```

`newvarname` (default `""`) names the derived variable. Left empty, the
name is the original variable plus `_cat`, e.g. `Ki67_Index_cat`.

The labels “Low” and “High” describe relative position in the chosen
split. Check the numerical intervals before applying the labels to any
other cohort.

## Interval closure

These two options decide which side of a boundary a patient sitting
exactly on it falls, and they matter a great deal at a reporting
threshold.

- `rightclosed` (default `TRUE`) - intervals are right-closed /
  left-open: `(a, b]`. A Ki-67 of exactly 20 with a break at 20 falls in
  the *lower* band. Set it to `FALSE` for left-closed / right-open
  intervals `[a, b)`, where 20 falls in the *upper* band. Use
  `rightclosed = FALSE` when an illustrative reporting rule includes
  equality in the upper interval.
- `includelowest` (default `TRUE`) - the extreme interval is closed at
  the outer end so the minimum (with `rightclosed = TRUE`) or the
  maximum (with `rightclosed = FALSE`) is not left uncategorized.

Both map directly onto [`cut()`](https://rdrr.io/r/base/cut.html)’s
`right =` and `include.lowest =` arguments, and the bracket notation in
the *Range* column of the frequency table follows whatever you chose.

``` r

# Illustrative boundary only. A value of 20 belongs to the upper band.
res_ge20 <- categorize(
    data        = path_data,
    var         = "Ki67_Index",
    method      = "manual",
    breaks      = "20",
    rightclosed = FALSE,      # [a, b) -> exactly 20 counts as high
    includelowest = TRUE,
    labels      = "semantic"
)
```

`ordered` (default `TRUE`) requests an ordered factor in R. Check the
level order and measurement type in downstream analyses, especially when
custom labels are used.

`excl` (default `TRUE`) uses the number categorized as the percentage
denominator. Set `excl = FALSE` to include every row, including missing
and uncategorized observations. The table shows these separately when
present. Infinite input values are counted as missing.

### Check boundaries on a small example

``` r

edges <- data.frame(x = c(29, 30, 60, 90, 91, NA))
edge_result <- categorize(
  data = edges, var = "x", method = "manual", breaks = "30,60,90",
  excludeoutofrange = TRUE, rightclosed = FALSE, includelowest = TRUE,
  excl = FALSE, showplot = FALSE
)
edge_result$freqTable$asDF
```

The intervals are `[30,60)` and `[60,90]`. They contain one and two
rows, respectively. Two values fall outside the range and one is
missing. The first interval accounts for 1/6 of all rows or 1/3 of
categorized rows if you switch `excl` to `TRUE`. Turn off
`includelowest` with the same left-closed intervals and 90 becomes
uncategorized.

## Outputs

| Output | Contents |
|----|----|
| `todo` | Instructions before a variable is chosen. Warnings and information appear above the results. A fatal error stops the analysis. |
| `summaryText` | N total, N valid, N missing, range, mean, median, SD of the input variable |
| `breakpointsTable` | Every break point, in order |
| `freqTable` | Category, range, count, percent, cumulative percent (plus a Missing row, and an Out of range row, when needed) |
| `plot` | Histogram with density curve and the break points as red dashed lines, shown when `showplot = TRUE` (default) |
| `rcode` | Copy-paste R that reproduces the recoding, shown when `showcode = TRUE` (default) |
| `reportSentence` | A copy-ready methods and results sentence (method, break points, category frequencies), shown when `showsummary = TRUE` (default `FALSE`) |

``` r

res <- categorize(
    data     = path_data,
    var      = "Ki67_Index",
    method   = "quantile",
    nbins    = 3,
    labels   = "semantic",
    showcode = TRUE,   # default
    showplot = TRUE    # default
)

res$summaryText
res$freqTable
res$breakpointsTable
res$rcode
```

## Warnings the analysis will raise

These are quality gates worth reading rather than dismissing:

- **Small bins** - at least one category has fewer than 5 observations
  or less than 2% of categorized observations. Inspect precision and
  expected counts.
- **Severe bin imbalance** - one category holds more than 70% of
  categorized observations. The imbalance may reflect the study
  population.
- **Bin collapse** - fewer distinct categories than `nbins` were
  achievable because of ties or limited range, so “quartiles” or
  “tertiles” is no longer an accurate description.
- **Custom labels mismatch / duplicates** - label count does not match
  the category count, or labels repeat; `Category 1`, `Category 2`, …
  are used instead.
- **Jenks fallback** - `classInt` is not installed and quantile breaks
  were used.
- **Outlier sensitivity** - extreme values detected while using
  `meansd`.
- **Completion note** - N, number of groups, method, and the Altman &
  Royston caveat.

## Adding the result back to the dataset

In jamovi, tick **Categorized variable** in the options panel (the
`addtodata` output). The new column appears in the spreadsheet
immediately, named by `newvarname` or `<variable>_cat`, and can be used
straight away in Cross Tables, Alluvial Diagrams, Table One, survival
analyses and so on.

The `addtodata` output writes directly to a jamovi spreadsheet. In R,
enable `showcode = TRUE` and copy the recipe from `rcode`. Set `data` to
a copy of your source frame. The recipe calls
[`jmvcore::toNumeric()`](https://rdrr.io/pkg/jmvcore/man/toNumeric.html)
to recover recorded numeric values when jamovi has stored a measurement
as a coded factor. An ordinary factor with text labels alone cannot
supply those measurements.

For example, the three recorded values below are 10, 40 and 80. Two
equal intervals have a boundary at 45. With the default interval
closure, the first group contains 40 observations, the second contains
20, and one observation is missing.

``` r

x <- factor(c(rep(c("a", "b", "c"), each = 20), NA))
attr(x, "values") <- c(10, 40, 80)
coded <- data.frame(measurement = x)
groups <- categorize(data = coded, var = "measurement", method = "equal",
                     nbins = 2, showcode = TRUE)
groups$freqTable$asDF
```

Use this conversion only when the recorded numbers are genuine
measurements. For the earlier numeric example, the following code
reproduces the recoding.

``` r

# The shape of what the rcode output prints for a quantile split:
breaks <- unique(sort(quantile(path_data$Ki67_Index,
                              probs = seq(0, 1, length.out = 4),
                              na.rm = TRUE)))
labels <- c("Low", "Medium", "High")

path_data$Ki67_Index_cat <- cut(
  path_data$Ki67_Index,
  breaks = breaks,
  labels = labels,
  include.lowest = TRUE,
  right = TRUE,
  ordered_result = TRUE
)

table(path_data$Ki67_Index_cat)
```

## Values outside your break points

With `method = "manual"` and the default closure settings, jamovi keeps
the entered thresholds and extends the range when necessary. Entering
`30,60,90` on this simulated marker yields four bins because the
observed minimum is below 30 and the maximum exceeds 90.

That also means you get a bin below your lowest threshold and one above
your highest. If you would rather **drop** those observations and keep
only the range you specified, set `excludeoutofrange = TRUE`:

``` r

categorize(
    data              = path_data,
    var               = "Marker",
    method            = "manual",
    breaks            = "30,60,90",
    excludeoutofrange = TRUE      # keep 30-90 only; drop everything outside
)
```

The break points are then exactly `30, 60, 90` (two bins), and
observations below 30 or above 90 are excluded. The analysis reports how
many went, split by direction - here *“Excluded 45 observations (18.8%
of non-missing) that fall outside the break points (30 to 90): 12 below
and 33 above”* - and the frequency table lists them in an *Out of range*
row, so the loss is never silent.

The option applies to `manual` only. Computed methods span the observed
range. Even then, turning off `includelowest` can leave an endpoint
uncategorized.

## Practical checklist

1.  Specify why the reporting groups are useful before inspecting
    outcomes.
2.  Prefer an established threshold (`manual`) over a data-derived one.
3.  Check `rightclosed` against how your threshold is written (`>` vs
    `>=`).
4.  Read the break points table - especially after `manual`, where the
    outer breaks are extended.
5.  Read the frequency table for tiny or dominant categories before you
    run anything downstream.
6.  Report the cut-points and the rule in your methods section, and keep
    the continuous analysis alongside the categorical one.
