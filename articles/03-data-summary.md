# Summarising Clinicopathological Data

This vignette focuses on the functions that generate tables and textual
summaries.

## Continuous Variables

[`summarydata()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/summarydata.md)
provides descriptive statistics (mean, median, quartiles) for numeric
variables. Beyond `vars` it accepts `distr`, `decimal_places`,
`outliers` and `report_sentences`.

``` r

summarydata(
  data = histopathology,
  vars = vars(Age, OverallTime),  # `vars` is restricted to numeric variables
  distr = TRUE,
  decimal_places = 2
)
```

## Categorical Variables

[`reportcat()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/reportcat.md)
summarises categorical variables with counts and percentages. Its `vars`
argument only accepts categorical variables, so use `Grade_Level`
(character) rather than `Grade` (numeric).

``` r

reportcat(
  data = histopathology,
  vars = vars(Sex, Grade_Level)
)
```

## Cross Tables

Use
[`crosstable()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/crosstable.md)
to create cross tabulations with statistical tests. The `group` argument
defines the column variable and must be categorical. Styles (`sty`) are
`arsenal`, `finalfit`, `gtsummary`, `nejm` (default), `lancet` and
`hmisc`.

``` r

crosstable(
  data = histopathology,
  vars = vars(Sex, Grade),
  group = "PreinvasiveComponent",
  sty = "nejm",
  excl = TRUE,
  cont = "mean",   # mean | median
  pcat = "chisq"   # chisq | fisher
)
```

## Table One for Publications

[`tableone()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/tableone.md)
creates publication-ready tables of baseline characteristics. `sty`
selects the rendering engine: `t1` = tableone (default), `t2` =
gtsummary, `t3` = arsenal, `t4` = janitor.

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
