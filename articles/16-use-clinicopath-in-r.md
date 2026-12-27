# Use ClinicoPathDescriptives in R

``` r

library(ClinicoPathDescriptives)
```

``` r

data("histopathology")
```

``` r



dplyr::glimpse(histopathology)
```

`female` and `male` are `Level` options. jamovi never allows a default
on a `Level`, so both are REQUIRED arguments of the generated R wrapper
and must be passed explicitly (use `NULL` if `gender` itself is not
supplied).

``` r

agepyramid(
    data = histopathology,
    age = Age,
    gender = Sex,
    female = "Female",
    male = "Male")
```

``` r

age_pyramid <-
agepyramid(
    data = histopathology,
    age = Age,
    gender = Sex,
    female = "Female",
    male = "Male",
    age_groups = "custom",   # custom | who | who_infant | pediatric | reproductive | geriatric | lifecourse
    bin_width = 5)
```

``` r

age_pyramid$pyramidTable
```

``` r

age_pyramid$pyramidTable$asDF
```

``` r

age_pyramid$plot
```

``` r

age_pyramid$plot$state
```

``` r

age_pyramid$plot$plot
```

``` r

temp_file_png <- tempfile(fileext = ".png")
age_pyramid$plot$saveAs(temp_file_png)

age_pyramid_plot <- png::readPNG(temp_file_png)

temp_file_tiff <- tempfile(fileext = ".tiff")

tiff::writeTIFF(what = age_pyramid_plot,
                where = temp_file_tiff,
                compression = "LZW")
```

``` r

knitr::kable(age_pyramid$pyramidTable$asDF)
```

## Passing variable names

Column names can be given as strings (`age = "Age"`) or as bare names
(`age = Age`). Because of this, a bare name is always read as a column
name: if the names are stored in an R variable, unquote it with `!!` (or
pass the arguments through
[`do.call()`](https://rdrr.io/r/base/do.call.html)), otherwise the
analysis looks for a column called `my_vars`.

``` r

my_vars <- c("Age", "OverallTime")

res <- summarydata(data = histopathology, vars = !!my_vars)

# equivalent
res <- do.call(summarydata, list(data = histopathology, vars = my_vars))
```

## Reading results

A result table is converted to a data frame with `$asDF`; percentage
columns hold proportions (0-1). HTML results keep their text in
`$content`.

``` r

res$statistics$asDF
```
