# Summarising Clinicopathological Data

``` r

library(ClinicoPathDescriptives)
library(dplyr)   # for vars()
data("histopathology")
```

This vignette focuses on the functions that generate tables and textual
summaries.

## Continuous Variables

[`summarydata()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/summarydata.md)
provides descriptive statistics (mean, median, quartiles) for numeric
variables.

``` r

summarydata(
  data = histopathology,
  vars = vars(Age, OverallTime),
  distr = TRUE,          # optional distribution diagnostics
  decimal_places = 2     # 2 by default
)
```

## Categorical Variables

[`reportcat()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/reportcat.md)
summarises categorical variables with counts and percentages.

``` r

reportcat(
  data = histopathology,
  vars = vars(Sex, Grade)
)
```

## Cross Tables

Use
[`crosstable()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/crosstable.md)
to create cross tabulations with statistical tests. The `group` argument
defines the column variable.

``` r

crosstable(
  data = histopathology,
  vars = vars(Sex, Grade),
  group = "PreinvasiveComponent",
  sty = "nejm",
  excl = TRUE
)
```

## Table One for Publications

[`tableone()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/tableone.md)
creates publication-ready tables of baseline characteristics.

``` r

tableone(
  data = histopathology,
  vars = vars(Sex, PreinvasiveComponent, LVI, PNI, Grade, Age),
  sty = "t3",
  excl = TRUE
)
```

These functions output results objects that contain tables which can be
converted to data frames for further customisation.
