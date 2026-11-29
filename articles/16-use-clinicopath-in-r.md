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
    age_groups = "custom",   # custom | pediatric | reproductive | geriatric | lifecourse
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
age_pyramid$plot$saveAs(paste0(temp_file_png, ".png"))

age_pyramid_plot <- png::readPNG(paste0(temp_file_png, ".png"))

temp_file_tiff <- tempfile(fileext = ".tiff")

tiff::writeTIFF(what = age_pyramid_plot,
                where = paste0(temp_file_tiff, ".tiff"),
                compression = "LZW")
```

``` r

htmlTable::htmlTable(
  kableExtra::kable(
    age_pyramid$pyramidTable$asDF
    ))
```

Age Pyramid

agepyramidClass

Age Pyramid

alluvial()

Alluvial Diagrams

alluvialClass

Alluvial Plot

benford()

Benford Analysis

crosstable()

Cross Tables

crosstableClass

Cross Table

histopathology

histopathology

reportcat()

Summary of Categorical Variables

reportcatClass

Summary of Categorical Variables

summarydata()

Summary of Continuous Variables

summarydataClass

Summary of Continuous Variables

tableone()

Table One

tableoneClass

Table One

venn()

Venn Diagram

vennClass
