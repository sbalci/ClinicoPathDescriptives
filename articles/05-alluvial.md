# Comprehensive Guide to Alluvial Diagrams in ClinicoPathDescriptives

## Introduction

An alluvial diagram connects the categories recorded on each row. A
ribbon joining stage, invasion and outcome can show a common
combination. Only an explicitly longitudinal design justifies
interpreting the axis order as time.

Choose **Exploration \> ClinicoPath Descriptive Plots \> Alluvial
Diagrams**. **Layout**, below the variable boxes, sets how the diagram
is drawn. **Automatic layout** counts rows. **Custom layout (weights,
curves, node labels)** adds control over curves, node labels and an
optional weight. The notice above the diagram lists ignored settings.
The worked examples run the analysis in R. The remaining snippets show
options to try in jamovi.

## Loading Required Libraries and Data

``` r

library(ClinicoPathDescriptives)

# Load the histopathology dataset
data("histopathology", package = "ClinicoPathDescriptives")

# Preview the data structure
head(histopathology[c("TStage", "LVI", "PNI", "Mortality5yr")])
#> # A tibble: 6 × 4
#>   TStage LVI     PNI     Mortality5yr
#>    <dbl> <chr>   <chr>   <chr>       
#> 1      4 Present Absent  Alive       
#> 2      4 Absent  Absent  Dead        
#> 3      4 Absent  Absent  Dead        
#> 4      4 Present Absent  Alive       
#> 5      1 Absent  Absent  Alive       
#> 6      4 Present Present Alive
```

## Basic Alluvial Diagrams

### Check the flow table in the workbook

Open `histopathologyDescriptives.omv`. Select `TStage`, `LVI`, `PNI` and
`Mortality5yr` in that order. Turn on **Missing-value exclusion (NA)**
and **Flow table**. Leave dataset weights off. The corresponding R
example lets you verify how many records contribute to the ribbons.

``` r

flow <- alluvial(
  data = histopathology,
  vars = c("TStage", "LVI", "PNI", "Mortality5yr"),
  excl = TRUE,
  showFlowTable = TRUE
)
paths <- flow$flowTable$asDF
head(paths)
#>                          path  n        pct
#> 1  4 → Absent → Absent → Dead 23 0.09349593
#> 2  3 → Absent → Absent → Dead 20 0.08130081
#> 3 4 → Present → Absent → Dead 19 0.07723577
#> 4 4 → Absent → Absent → Alive 15 0.06097561
#> 5 4 → Absent → Present → Dead 15 0.06097561
#> 6 3 → Present → Absent → Dead 14 0.05691057
sum(paths$n)
#> [1] 246
print(flow$plot)
```

![](05-alluvial_files/figure-html/workbook-flow-1.png)

The four columns are complete in 246 of 250 records. The most frequent
path has stage 4, absent lymphovascular invasion (LVI), absent
perineural invasion (PNI) and `Mortality5yr = Dead`. Its 23 records
account for 23/246 = 9.35% of the plotted sample. This percentage
describes the complete path. To describe the outcome within stage 4, you
would need a stage-specific denominator. This plot makes no adjustment
for incomplete follow-up.

### Simple Three-Variable Flow

Select at least two variables. This example uses sex, grade and LVI.

``` r

# Basic alluvial diagram
alluvial(
    data = histopathology,
    vars = c("Sex", "Grade_Level", "LVI")
)
```

### Four-Variable Analysis

Add a fourth variable and check how many paths remain easy to follow.

``` r

# Four-variable alluvial diagram
alluvial(
    data = histopathology,
    vars = c("Sex", "Race", "Group", "Grade_Level")
)
```

## Fill Color Options

Use **Fill by** (`fill`) to color paths in the automatic layout. The
custom layout uses **Fill variable** (`fillGgalluvial`).

### Fill by First Variable (Default)

``` r

# Color flows based on the first variable
alluvial(
    data = histopathology,
    vars = c("Sex", "Grade_Level", "LVI", "PNI"),
    fill = "first_variable"
)
```

### Fill by Last Variable

``` r

# Color flows based on the last variable
alluvial(
    data = histopathology,
    vars = c("Sex", "Grade_Level", "LVI", "PNI"),
    fill = "last_variable"
)
```

### Fill by All Flows

``` r

# Color each unique flow path differently
alluvial(
    data = histopathology,
    vars = c("Sex", "Race", "Group"),
    fill = "all_flows"
)
```

### Fill by Values

``` r

# Color by variable values
alluvial(
    data = histopathology,
    vars = c("Grade_Level", "LVI", "PNI"),
    fill = "values"
)
```

## Flow Direction

**Flow direction** (`flowDirection`) sets where the first variable
stands. **Right to Left** (`"right_left"`) and **Bottom to Top**
(`"bottom_top"`) are also available. It replaces the earlier **Plot
orientation** setting.

### Left to Right (Default)

``` r

# Left to right (default)
alluvial(
    data = histopathology,
    vars = c("Sex", "Race", "Group"),
    flowDirection = "left_right"
)
```

### Top to Bottom

``` r

# Top to bottom
alluvial(
    data = histopathology,
    vars = c("Sex", "Race", "Group"),
    flowDirection = "top_bottom"
)
```

## Marginal Plots

The automatic layout can add a histogram of each variable. When marginal
plots are on, the diagram and histograms occupy a fixed grid. The notice
above the plot lists which style and direction settings the grid
ignores.

``` r

# Alluvial diagram with marginal histograms
alluvial(
    data = histopathology,
    vars = c("Sex", "Grade_Level", "LVI"),
    marg = TRUE
)
```

## Custom Titles

Turn off marginal plots before adding a custom title.

``` r

# Alluvial diagram with custom title
alluvial(
    data = histopathology,
    vars = c("Sex", "Race", "Group", "Grade_Level"),
    usetitle = TRUE,
    mytitle = "Patient Demographics and Clinical Characteristics Flow",
    marg = FALSE  # A custom title is not applied while marginal plots are on
)
```

## Missing Value Handling

With `excl = FALSE` a separate missing category preserves the row. Treat
that category as a recording gap. With `excl = TRUE` the main diagram
requires complete observations on the displayed axes and any active
**Fill variable** of the custom layout. An extra fill variable can
therefore change the sample even though it adds no axis.

### Include Missing Values (Default)

``` r

# Include missing values in the analysis
alluvial(
    data = histopathology,
    vars = c("Sex", "PreinvasiveComponent", "LVI"),
    excl = FALSE
)
```

### Exclude Missing Values

``` r

# Exclude missing values from the analysis
alluvial(
    data = histopathology,
    vars = c("Sex", "PreinvasiveComponent", "LVI"),
    excl = TRUE
)
```

## Condensation Plots

Starting from `condensationvar`, the second plot adds whichever
remaining axis creates the fewest distinct paths at each step. The order
can differ from the main diagram. The two panels report the number of
distinct paths and 100 times that number divided by the row count. A
value of 100 means every record has a different path. A value of 50
means two records per path on average.

``` r

# Main alluvial diagram with condensation analysis
alluvial(
    data = histopathology,
    vars = c("Grade_Level", "LVI", "PNI"),
    condensationvar = "Sex",  # This will generate a second plot
    fill = "first_variable"
)
```

Here the condensation plot starts from `Sex`. With exclusion enabled,
the panel checks the condensation variable and the axes. The main
diagram can use a different subset if a separate fill variable or weight
is missing. Review the sample notice even when row counts match. If a
continuous condensation variable prevents the second plot from
appearing, choose a categorical variable. You can still interpret the
main plot. An invalid axis or a conflicting weight prevents the main
analysis from running.

## Advanced Examples

### Distinguish records from weights

With dataset weights off, set **Layout** to the custom layout and select
one numeric **Weight Variable**. If you enable the same column as a
dataset weight, the diagram uses it once. If the sources disagree, the
analysis stops. For paths with weights 1, 2 and 3, check that the
largest path accounts for 3 of 6 units (50%).

``` r

counts <- data.frame(
  Stage = factor(c("I", "II", "II")),
  Finding = factor(c("Absent", "Absent", "Present")),
  Frequency = c(1, 2, 3)
)
weighted_flow <- alluvial(
  data = counts,
  vars = c("Stage", "Finding"),
  engine = "ggalluvial",
  weight = "Frequency",
  condensationvar = "Stage",
  labelNodes = TRUE,
  showCounts = TRUE,
  showFlowTable = TRUE
)
weighted_flow$flowTable$asDF
#>           path n       pct w      wpct
#> 1 II → Present 1 0.3333333 3 0.5000000
#> 2  II → Absent 1 0.3333333 2 0.3333333
#> 3   I → Absent 1 0.3333333 1 0.1666667
print(weighted_flow$plot)
```

![](05-alluvial_files/figure-html/weighted-flow-1.png)

``` r

print(weighted_flow$plot2)
```

![](05-alluvial_files/figure-html/weighted-flow-2.png)

The path from stage II to Present occupies one of three source records
(33.3%) and three of six frequency units (50%). Ribbon widths show the
weighted shares. The node labels sum the weights across all paths
through each category. Rows with zero or missing explicit weight do not
contribute to the ribbons.

### Compare the condensation denominators

Enter the three rows above in jamovi and use `Stage` as the
**Condensation variable**. Set the dataset weight to `Frequency`.
Compare the last point of the condensation plot under these settings.

| Layout | Weight Variable | Rows counted | Distinct paths per 100 rows |
|----|----|---:|---:|
| Custom layout | Empty | 6 expanded records | 50 |
| Custom layout | Frequency | 3 source rows | 100 |
| Automatic layout | Inactive | 6 expanded records | 50 |

There are three paths throughout. With the explicit weight, each
analyzed source row counts once for condensation and its frequency
determines ribbon width. Otherwise jamovi expands the dataset
frequencies before counting paths. Leaving both weight settings empty
counts the three source rows for both displays.

### Comprehensive Clinical Analysis

``` r

# Comprehensive analysis with multiple parameters
alluvial(
    data = histopathology,
    vars = c("Sex", "Race", "Group", "Grade_Level", "LVI"),
    condensationvar = "PNI",
    excl = TRUE,
    fill = "all_flows",
    usetitle = TRUE,
    mytitle = "Comprehensive Histopathological Characteristics Analysis"
)
```

### Treatment Response Analysis

These simulated columns are sampled independently. Any apparent
difference in response illustrates the layout and does not estimate
treatment benefit.

``` r

# Create treatment response data for alluvial plot
set.seed(123)
treatment_data <- data.frame(
  PreTreatment = sample(c("None", "Chemotherapy", "Radiation"), 100, replace = TRUE),
  Treatment = sample(c("Surgery", "Chemotherapy", "Immunotherapy", "Combination"), 100, replace = TRUE),
  Response = sample(c("Complete", "Partial", "Stable", "Progressive"), 100, replace = TRUE)
)

# Custom layout: color by a chosen variable, label the nodes,
# and list every path in a table
alluvial(
    data = treatment_data,
    vars = c("PreTreatment", "Treatment", "Response"),
    engine = "ggalluvial",
    fillGgalluvial = "PreTreatment",
    labelNodes = TRUE,
    usetitle = TRUE,
    mytitle = "Treatment Response Pathways",
    showFlowTable = TRUE
)
```

### Grade, Marker Expression and Risk Category

`Risk_Category` is a label already supplied in this teaching dataset.
The diagram does not estimate risk or validate a classification rule.

``` r

# Colorectal carcinoma immunohistochemistry example data shipped with the package
data("colorectal_ihc_data", package = "ClinicoPathDescriptives")

alluvial(
    data = colorectal_ihc_data,
    vars = c("Gender", "Tumor_Grade", "p53", "Risk_Category"),
    fill = "last_variable",
    excl = TRUE,
    usetitle = TRUE,
    mytitle = "Colorectal Carcinoma: Grade, p53 and Risk Category"
)
```

## Parameter Combinations and Constraints

### Important Constraints

1.  **Marginal plots** (`marg = TRUE`) require the automatic layout and
    disable palette, theme, shading, flow direction, subtitle and custom
    title settings.

2.  The **automatic layout** (`engine = "easyalluvial"`, the default)
    uses `fill` and `marg`. The **custom layout**
    (`engine = "ggalluvial"`) uses `fillGgalluvial`, `weight`,
    `labelNodes`, `showCounts`, `sankeyStyle` and `curveType`.

3.  **Plot orientation** (`orient`) is no longer in the panel. Use
    `flowDirection`. A script with `orient = "horr"` still draws from
    top to bottom, and a notice names the setting to use instead.

4.  **Condensation variable** adds a second plot when the selected data
    are usable.

Settings that the chosen layout ignores are listed in the notice above
the plot.

### Valid Parameter Combinations

``` r

# Valid: Marginal plots with the automatic layout (default)
alluvial(
    data = histopathology,
    vars = c("Sex", "Grade_Level", "LVI"),
    marg = TRUE,
    usetitle = FALSE
)

# Valid: Custom title with flow from top to bottom
alluvial(
    data = histopathology,
    vars = c("Sex", "Race", "Group"),
    marg = FALSE,
    flowDirection = "top_bottom",
    usetitle = TRUE,
    mytitle = "Top-to-Bottom Flow Diagram"
)

# Valid: All flow coloring
alluvial(
    data = histopathology,
    vars = c("Grade_Level", "LVI", "PNI", "PreinvasiveComponent"),
    fill = "all_flows",
    excl = TRUE
)
```

## Complete Parameter Reference

| Parameter | Type | Options | Default | Description |
|----|----|----|----|----|
| `vars` | Variables | \- | `NULL` | Variables for the alluvial diagram (at least two) |
| `condensationvar` | Variable | \- | `NULL` | Variable for condensation plot |
| `excl` | Boolean | `TRUE`/`FALSE` | `FALSE` | Exclude missing values |
| `marg` | Boolean | `TRUE`/`FALSE` | `FALSE` | Include marginal histograms, automatic layout only |
| `fill` | List | `first_variable`, `last_variable`, `all_flows`, `values` | `first_variable` | Color fill strategy, automatic layout only |
| `orient` | List | `vert`, `horr` | `vert` | Not in the panel, kept for older scripts. Use `flowDirection` |
| `usetitle` | Boolean | `TRUE`/`FALSE` | `FALSE` | Use custom title |
| `mytitle` | String | \- | `"Alluvial Plot"` | Custom title text |
| `fillGgalluvial` | Variable | \- | `NULL` | Fill variable, custom layout only |
| `maxvars` | Integer | 2 to 20 | `8` | Draw the first selected axes up to this limit |
| `showFlowTable` | Boolean | `TRUE`/`FALSE` | `FALSE` | Table of every path with its number of cases and percentage |
| `colorPalette` | List | `default`, `jamovi`, `viridis`, `plasma`, `set3`, `pastel1`, `dark2` | `default` | Color palette (`jamovi` follows jamovi’s global palette) |
| `showCounts` | Boolean | `TRUE`/`FALSE` | `FALSE` | Show counts on nodes, custom layout only |
| `themeStyle` | List | `jamovi`, `default`, `minimal`, `classic`, `grey`, `bw` | `jamovi` | Plot theme (`jamovi` follows jamovi’s global plot theme) |
| `enhancedGradients` | Boolean | `TRUE`/`FALSE` | `FALSE` | Translucent flow shading (when `colorPalette` is `default`) |
| `plotSubtitle` | String | \- | `""` | Plot subtitle |
| `weight` | Variable | \- | `NULL` | Weight variable for ribbon width, custom layout only |
| `sankeyStyle` | Boolean | `TRUE`/`FALSE` | `FALSE` | Sankey styling (narrow nodes, sigmoid curves), custom layout only |
| `curveType` | List | `cubic`, `linear`, `quintic`, `sine`, `arctangent`, `sigmoid` | `cubic` | Flow curve shape, custom layout only |
| `flowDirection` | List | `left_right`, `top_bottom`, `right_left`, `bottom_top` | `left_right` | Flow direction |
| `engine` | List | `easyalluvial`, `ggalluvial` | `easyalluvial` | Layout: `easyalluvial` = Automatic layout, `ggalluvial` = Custom layout |
| `labelNodes` | Boolean | `TRUE`/`FALSE` | `FALSE` | Label the nodes, custom layout only |

## Best Practices

- Use a separate record for each intended observational unit. Repeated
  specimens from one person contribute multiple rows unless aggregated
  beforehand.
- Check axis order, missing categories and path counts before choosing
  colors. Numeric axes with more than 20 distinct values need meaningful
  grouping.
- Start with two or three axes. Readability depends on the number of
  paths and how evenly the records are distributed across them. Inspect
  the flow table if ribbons overlap.

## Interpretation Guidelines

Width reflects the row count or, in the custom layout with a weight
variable, the weight total. Fill color can split the same path into
multiple ribbons. The flow table groups by the displayed axes. Reversing
an axis or changing the palette cannot establish a causal direction or
test an association.

## Changelog

The 1.2.0 guide adds a four-axis workbook exercise and separate checks
for record counts, weight totals and the sample used by the condensation
panel.

## Session Information

``` r

sessionInfo()
#> R version 4.6.2 (2026-10-29)
#> Platform: x86_64-pc-linux-gnu
#> Running under: Ubuntu 26.04.1 LTS
#> 
#> Matrix products: default
#> BLAS:   /usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3 
#> LAPACK: /usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.32.so;  LAPACK version 3.12.0
#> 
#> locale:
#>  [1] LC_CTYPE=C.UTF-8       LC_NUMERIC=C           LC_TIME=C.UTF-8       
#>  [4] LC_COLLATE=C.UTF-8     LC_MONETARY=C.UTF-8    LC_MESSAGES=C.UTF-8   
#>  [7] LC_PAPER=C.UTF-8       LC_NAME=C              LC_ADDRESS=C          
#> [10] LC_TELEPHONE=C         LC_MEASUREMENT=C.UTF-8 LC_IDENTIFICATION=C   
#> 
#> time zone: UTC
#> tzcode source: system (glibc)
#> 
#> attached base packages:
#> [1] stats     graphics  grDevices utils     datasets  methods   base     
#> 
#> other attached packages:
#> [1] ClinicoPathDescriptives_1.2.3
#> 
#> loaded via a namespace (and not attached):
#>   [1] naniar_1.1.0           RColorBrewer_1.1-3     gtExtras_0.6.2        
#>   [4] rstudioapi_0.19.0      jsonlite_2.1.0         magrittr_2.0.5        
#>   [7] pwr_1.3-0              farver_2.1.2           rmarkdown_2.33        
#>  [10] fs_2.1.0               ragg_1.6.0             vctrs_0.7.4           
#>  [13] paletteer_1.7.1        base64enc_0.1-6        janitor_2.2.1         
#>  [16] htmltools_0.5.9        ICS_1.4-2              forcats_1.0.1         
#>  [19] ggcharts_0.2.1         curl_8.3.0             ComplexUpset_1.3.3    
#>  [22] haven_2.6.1            survey_4.5             broom_1.0.13          
#>  [25] finalfit_1.1.0         sass_0.5.0             parallelly_1.50.0     
#>  [28] KernSmooth_2.23-27     bslib_0.12.0           DiagrammeRsvg_0.1     
#>  [31] htmlwidgets_1.6.4      desc_1.4.3             fontawesome_0.5.3     
#>  [34] plyr_1.8.9             lubridate_1.9.5        cachem_1.1.0          
#>  [37] gt_1.4.0               mime_0.13              lifecycle_1.0.5       
#>  [40] pkgconfig_2.0.3        Matrix_1.7-6           R6_2.6.1              
#>  [43] fastmap_1.2.0          shiny_1.16.1           vtree_5.7.0           
#>  [46] benford.analysis_0.1.5 future_1.83.0          snakecase_0.11.1      
#>  [49] digest_0.6.39          tangram_0.8.3          colorspace_2.1-4      
#>  [52] rematch2_2.1.2         patchwork_1.3.2        textshaping_1.1.0     
#>  [55] labeling_0.4.3         gtsummary_2.7.0        progressr_1.2.0       
#>  [58] timechange_0.4.0       compiler_4.6.2         proxy_0.4-29          
#>  [61] withr_3.0.3            S7_1.0.1               backports_1.5.1       
#>  [64] viridis_0.6.5          DBI_1.4.0              UpSetR_1.4.1          
#>  [67] performance_0.20.0     MASS_7.3-66            lava_1.12             
#>  [70] classInt_0.4-11        tools_4.6.2            otel_0.3.0            
#>  [73] httpuv_1.6.17          ICSOutlier_0.4-1       visdat_0.6.1          
#>  [76] future.apply_1.21.0    nnet_7.3-21            glue_1.8.1            
#>  [79] dbscan_1.3.2           promises_1.5.0         grid_4.6.2            
#>  [82] ggvenn_0.1.19          generics_0.1.4         recipes_1.4.0         
#>  [85] gtable_0.3.6           labelled_2.16.1        class_7.3-24          
#>  [88] tidyr_1.3.2            data.table_1.18.6.1    hms_1.1.4             
#>  [91] ggVennDiagram_1.5.7    utf8_1.2.6             xml2_1.6.0            
#>  [94] pillar_1.11.1          stringr_1.6.0          later_1.4.8           
#>  [97] mitools_2.7            splines_4.6.2          dplyr_1.2.1           
#> [100] moments_0.14.1         lattice_0.23-1         survival_3.8-12       
#> [103] tidyselect_1.2.1       easyalluvial_0.4.1     knitr_1.53            
#> [106] gridExtra_2.3.1        V8_8.3.0               svglite_2.3.0         
#> [109] xfun_0.64              hardhat_1.4.4          jmvcore_28.3          
#> [112] timeDate_4052.112      stringi_1.8.9          yaml_2.3.12           
#> [115] boot_1.3-32            kableExtra_1.4.1       evaluate_1.0.5        
#> [118] codetools_0.2-20       tibble_3.3.1           cli_3.6.6             
#> [121] rpart_4.1.27           xtable_1.8-8           systemfonts_1.3.6     
#> [124] jquerylib_0.1.4        Rcpp_1.1.2             globals_0.21.0        
#> [127] tableone_0.13.2        parallel_4.6.2         pkgdown_2.2.1         
#> [130] gower_1.0.2            ggplot2_4.0.5          arsenal_3.7.4         
#> [133] ggalluvial_0.12.6      listenv_1.2.0          viridisLite_0.4.3     
#> [136] mvtnorm_1.5-0          ipred_0.9-16           scales_1.4.0          
#> [139] prodlim_2026.03.11     e1071_1.7-17           ggridges_0.5.7        
#> [142] insight_1.8.0          purrr_1.3.0            rlang_1.3.0           
#> [145] mice_3.20.0
```
