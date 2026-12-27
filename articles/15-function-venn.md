# Visualizing Set Overlaps with Venn Diagrams and UpSet Plots

## Overview

[`venn()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/venn.md)
visualizes co-occurrence across **two to seven** categorical variables
in several ways.

- **Classic Venn diagram (`ggvenn`)** — up to 4 sets, with an Okabe-Ito
  palette.
- **Advanced Venn diagram (`ggVennDiagram`)** — 2 to 7 sets,
  customizable region labels and shapes, using all analyzed cases
  (`total_n`) as the percentage denominator across every table and plot.
- **UpSet plots (`UpSetR` and `ComplexUpset`)** — scalable intersection
  charts, most useful with three or more sets, where overlapping circles
  become hard to read.
- **Summary, set calculations and membership table** — positive counts
  per set, inclusive intersections, unique members and row-level
  membership. In jamovi you can also save membership groups in a new
  column.

### Try the jamovi workbook

Open `histopathologyDescriptives.omv` and select **Venn Diagram** under
**Exploration \> ClinicoPath Descriptive Plots**. Choose `LVI` and `PNI`
and select **Present** as the true level for both. These represent
lymphovascular and perineural invasion. In the packaged R data, 37 of
248 complete records meet both criteria. Add `PreinvasiveComponent` with
true level **Present**. Before comparing the two pictures, check **Total
Count** again.

One recorded level per variable counts as positive. Other observed
levels count as negative, so first resolve codes for unknown,
indeterminate and untested status. Use proper missing values for
unavailable results. Numeric `NaN` and missing values are excluded. A
recorded text label `"NaN"` remains a selectable level. If that label
means unavailable, mark it missing before selecting levels. Use one
record per intended unit. Venn uses unweighted records.

Because `var1true` through `var7true` are jamovi `Level` options (which
never carry schema defaults), pass `NULL` for unused slots when calling
[`venn()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/venn.md)
from R.

## Loading the Example Data

``` r

library(ClinicoPathDescriptives)
data("histopathology", package = "ClinicoPathDescriptives")
```

## Three-Set Overlap (Venn + UpSet)

``` r

res_venn <- venn(
  data = histopathology,
  var1 = "LVI",
  var1true = "Present",
  var2 = "PNI",
  var2true = "Present",
  var3 = "PreinvasiveComponent",
  var3true = "Present",
  var4 = NULL, var4true = NULL,
  var5 = NULL, var5true = NULL,
  var6 = NULL, var6true = NULL,
  var7 = NULL, var7true = NULL,
  show_ggvenn = TRUE,
  show_ggVennDiagram = TRUE,
  show_upsetR = TRUE,
  show_complexUpset = TRUE,
  showAnnotations = TRUE,
  showSetCalculations = TRUE,
  calculateOverlap = TRUE,
  calculateDiscern = TRUE,
  calculateUnite = TRUE,
  regionLabels = "both",
  labelPrecisionDigits = 1
)

res_venn$summary
```

| Summary of True Counts |  |  |  |  |
|:---|---:|---:|---:|---:|
| Variable | True Count | False Count | Total Count | True % |
| LVI | 105 | 142 | 247 | 42.51 % |
| PNI | 82 | 165 | 247 | 33.20 % |
| PreinvasiveComponent | 62 | 185 | 247 | 25.10 % |
| *Note.* "True" means the variable equals the level selected for it: LVI = Present; PNI = Present; PreinvasiveComponent = Present. Every count, percentage and sentence below calls that level positive. |  |  |  |  |

``` r

print(res_venn$plotGgVennDiagram)
```

![](15-function-venn_files/figure-html/three-set-1.png)

``` r

print(res_venn$plotComplexUpset)
```

![](15-function-venn_files/figure-html/three-set-2.png)

``` r


markers <- histopathology[c("LVI", "PNI", "PreinvasiveComponent")]
observed <- markers[complete.cases(markers), ]
with(observed, table(LVI, PNI, PreinvasiveComponent))
#> , , PreinvasiveComponent = Absent
#> 
#>          PNI
#> LVI       Absent Present
#>   Absent      77      32
#>   Present     50      26
#> 
#> , , PreinvasiveComponent = Present
#> 
#>          PNI
#> LVI       Absent Present
#>   Absent      19      14
#>   Present     19      10
```

The third variable excludes one additional record that met both original
criteria. The three-set analysis has 247 complete records.

| Question | How to read the result | Count |
|----|----|---:|
| Are both LVI and PNI present, regardless of the third finding? | Inclusive overlap in **Set calculations** | 36 |
| Are only LVI and PNI present? | Exclusive two-set region | 26 |
| Are all three present? | Central region | 10 |
| Is at least one present? | Union | 170 |
| Are all three absent? | Outside the union | 77 |

The inclusive count already contains the ten records in the center.
Adding the center again double-counts them. A large overlap alone says
nothing about causation, diagnostic accuracy or agreement beyond chance.

## Interpreting Denominators and Missing Values

Only the selected variables determine completeness. The summary and
region percentages include complete records outside the union in the
denominator. The LVI and PNI only region therefore represents 26/247 =
10.5%. Per-set percentages can add to more than 100% because sets
overlap. For rare findings, keep the numerator and denominator with the
percentage. One shared positive result in 2,500 complete records is
0.04%. The clinical summary and report sentences retain extra decimal
places near zero and 100%. A diagram label can round more coarsely
depending on **Percentage decimal places**.

The classic UpSet plot omits the all-negative combination. The annotated
plot can show it. `minSize` filters displayed intersections, so totals
from the visible bars alone may undercount the analyzed sample.
`showAnnotations` adds counts in the classic plot and percentages in the
annotated plot.

## Membership Table and Five-to-Seven Set Workflows

For five or more sets, disable classic `ggvenn` and choose an UpSet plot
or the advanced Venn diagram. `showMembershipTable = TRUE` displays the
first **100** analyzed records. In jamovi, **Membership groups** saves
assignments for all analyzed records. Excluded rows remain missing. Use
the row number to match a record to the source data.

Try changing the true level for LVI from `Present` to `Absent`. A record
with both markers present now belongs to PNI alone in a two-set
analysis. Compare the membership table with the saved column for that
record. Return the level to `Present` before interpreting overlap of
positive findings. Clearing a true level pauses the analysis until you
select one.

``` r

res_mem <- venn(
  data = histopathology,
  var1 = "LVI",
  var1true = "Present",
  var2 = "PNI",
  var2true = "Present",
  var3 = NULL, var3true = NULL,
  var4 = NULL, var4true = NULL,
  var5 = NULL, var5true = NULL,
  var6 = NULL, var6true = NULL,
  var7 = NULL, var7true = NULL,
  show_ggvenn = FALSE,
  show_complexUpset = TRUE,
  showMembershipTable = TRUE
)

res_mem$summary
```

| Summary of True Counts |  |  |  |  |
|:---|---:|---:|---:|---:|
| Variable | True Count | False Count | Total Count | True % |
| LVI | 106 | 142 | 248 | 42.74 % |
| PNI | 83 | 165 | 248 | 33.47 % |
| *Note.* "True" means the variable equals the level selected for it: LVI = Present; PNI = Present. Every count, percentage and sentence below calls that level positive. |  |  |  |  |

``` r

head(res_mem$membershipTable$asDF)
#>   Row     Group LVI PNI
#> 1   1       LVI Yes  No
#> 2   2      None  No  No
#> 3   3      None  No  No
#> 4   4       LVI Yes  No
#> 5   5      None  No  No
#> 6   6 LVI & PNI Yes Yes
```

## Changelog

The 1.2.0 guide distinguishes inclusive overlaps from exclusive regions,
shows how adding a set changes the denominator and corrects the
membership display limit.
