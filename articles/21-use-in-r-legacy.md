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

`female` and `male` are `Level` options. The jamovi compiler forbids
defaults on `Level`, so both are **required** arguments of the generated
R wrapper and must always be supplied.

``` r

ClinicoPathDescriptives::agepyramid(
    data = histopathology,
    age = Age,
    gender = Sex,
    female = "Female",
    male = "Male")
```

``` r

age_pyramid <-
ClinicoPathDescriptives::agepyramid(
    data = histopathology,
    age = Age,
    gender = Sex,
    female = "Female",
    male = "Male")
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

## Analyses shipped by ClinicoPathDescriptives

Each analysis exposes a plain R function plus its R6 backend class
(`<name>Class`).

| Function | Title |
|----|----|
| [`agepyramid()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/agepyramid.md) | Age Pyramid |
| [`alluvial()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/alluvial.md) | Alluvial Diagrams |
| [`benford()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/benford.md) | Benford Analysis |
| [`categorize()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/categorize.md) | Categorize Continuous Variables |
| [`checkdata()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/checkdata.md) | Single Variable Quality Check |
| [`chisqposttest()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/chisqposttest.md) | Chi-Square Post-Hoc Tests |
| [`crosstable()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/crosstable.md) | Cross Tables |
| [`dataquality()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/dataquality.md) | Multi-Variable Visual Quality |
| [`outlierdetection()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/outlierdetection.md) | Outlier Detection |
| [`reportcat()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/reportcat.md) | Summary of Categorical Variables |
| [`summarydata()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/summarydata.md) | Summary of Continuous Variables |
| [`tableone()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/tableone.md) | Table One |
| [`vartree()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/vartree.md) | Variable Tree |
| [`venn()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/venn.md) | Venn Diagram |

The bundled example dataset used above is `histopathology`.

### Arguments that are always required

Options of type `Level` cannot carry a default, so they are always
required arguments of the generated R wrapper. Pass `NULL` when the
parent variable is not supplied:

- [`agepyramid()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/agepyramid.md):
  `female`, `male`
- [`venn()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/venn.md):
  `var1true` … `var7true`
- [`vartree()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/vartree.md):
  `percvarLevel`, `pruneLevel1`, `pruneLevel2`, `followLevel1`,
  `followLevel2` (and the `Variable` options `vars`, `percvar`,
  `summaryvar`, `prunebelow`, `follow`, which likewise have no defaults)
