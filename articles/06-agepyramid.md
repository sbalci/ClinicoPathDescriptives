# Creating an Age Pyramid with ClinicoPathDescriptives

## Start with the jamovi workbook

Open `agepyramid_test.omv` and select **Age Pyramid** under
**Exploration \> ClinicoPath Descriptive Plots**. Use `age` in years and
`gender` as the grouping column. Choose `Female` and `Male` explicitly.
For the following exercise choose the **WHO/UN standard** preset, enable
**Split-panel pyramid**, and switch **Bar values** to **Percentages**.

``` r

library(ClinicoPathDescriptives)
data("agepyramid_test", package = "ClinicoPathDescriptives")
pyramid <- agepyramid(
  data = agepyramid_test,
  age = "age", gender = "gender",
  female = "Female", male = "Male",
  age_groups = "who",
  enableGGCharts = TRUE,
  plot_values = "percent",
  pct_base = "within_gender",
  showSummary = TRUE, showExplanations = TRUE
)
pyramid$dataInfo$asDF
#>                                                  metric count  pct details
#> "initial"                          Initial observations   500   NA    <NA>
#> "final"                              Final observations   485   NA    <NA>
#> "excluded"                                     Excluded    15 0.03    <NA>
#> "source_na"    Excluded: missing age/gender (source NA)    15   NA    <NA>
#> "female_level"                             Female level    NA   NA  Female
#> "male_level"                                 Male level    NA   NA    Male
tail(pyramid$pyramidTable$asDF, 3)
#>      Pop Female Male Female_Pct   Male_Pct
#> 17   5-9     15   12 0.05836576 0.05263158
#> 18   0-4     13   18 0.05058366 0.07894737
#> 19 Total    257  228 1.00000000 1.00000000
print(pyramid$plotGGCharts)
```

![](06-agepyramid_files/figure-html/workbook-1.png)

In the R data, 15 of 500 records lack an age. The two columns contain
257 female and 228 male observations. In the youngest band, 13 female
observations account for 13/257 = 5.1% of that column. Switch
**Percentage base** to **Of all observations**. The same 13 observations
now account for 13/485 = 2.7% of the analyzed cohort. Counts stay fixed.
The two plots show the same data in different layouts.

Use the recorded category names and report what the source column
measures. The two-sided display can omit other levels. Check **Data
Summary** before describing the cohort. When only one level is observed,
assign it explicitly and supply `NULL` for the unused side in R.

## Example 1. Create a ten-year age pyramid

``` r

# Create a sample data frame
set.seed(123) # for reproducibility
cohort_data <- data.frame(
  patient_id = 1:150,
  age = sample(20:85, 150, replace = TRUE),
  gender = sample(c("F", "M"), 150, replace = TRUE, prob = c(0.6, 0.4))
)

# View the first few rows
head(cohort_data)
#>   patient_id age gender
#> 1          1  50      M
#> 2          2  70      F
#> 3          3  33      F
#> 4          4  61      F
#> 5          5  69      F
#> 6          6  62      F
```

``` r

results1 <- agepyramid(
    data = cohort_data,
    age = "age",
    gender = "gender",
    female = "F", # Specify that 'F' represents females
    male = "M",   # Specify that 'M' represents males
    bin_width = 10, # Use 10-year age bins
    plot_title = "Age Distribution of Study Cohort"
)

print(results1$pyramidTable)
#> 
#>  Population Data                                                   
#>  ───────────────────────────────────────────────────────────────── 
#>    Age Group    Female (n)    Male (n)    Female (%)    Male (%)   
#>  ───────────────────────────────────────────────────────────────── 
#>    80-89                 5           1        5.21 %      1.85 %   
#>    70-79                14          10       14.58 %     18.52 %   
#>    60-69                12           9       12.50 %     16.67 %   
#>    50-59                17          12       17.71 %     22.22 %   
#>    40-49                21           9       21.88 %     16.67 %   
#>    30-39                13           4       13.54 %      7.41 %   
#>    20-29                14           9       14.58 %     16.67 %   
#>    Total                96          54      100.00 %    100.00 %   
#>  ───────────────────────────────────────────────────────────────── 
#>    Note. Percentages are column percentages within each gender
#>    (Female and Male each sum to 100%). Rounded per-bin
#>    percentages may not total exactly 100.

# View the plot
print(results1$plot)
```

![](06-agepyramid_files/figure-html/ten-year-bands-1.png)

## Example 2. Customizing Colors

Bar colors are chosen with `color_palette`, which accepts `"standard"`
(the default), `"jamovi"`, `"colorblind"`, `"grayscale"` or `"custom"`.
The `female_color` and `male_color` settings take effect when
`color_palette = "custom"`.

``` r

# Age pyramid with custom colors
results2 <- agepyramid(
    data = cohort_data,
    age = "age",
    gender = "gender",
    female = "F",
    male = "M",
    bin_width = 5, # Use 5-year age bins for more detail
    plot_title = "Age Distribution with Custom Colors",
    color_palette = "custom",  # Required for female_color / male_color to apply
    female_color = "#E74C3C",  # Red for the female bars
    male_color = "#3498DB"     # Blue for the male bars
)

# View the customized plot
print(results2$plot)
```

![](06-agepyramid_files/figure-html/custom-colors-1.png)

## Example 3. Different Age Bin Sizes

``` r

# Compare different bin widths
# Fine granularity with 2-year bins
results3 <- agepyramid(
    data = cohort_data,
    age = "age",
    gender = "gender",
    female = "F",
    male = "M",
    bin_width = 2,
    plot_title = "Detailed Age Distribution (2-year bins)",
    color_palette = "custom",
    female_color = "#2ECC71", # Green
    male_color = "#F39C12"    # Orange
)

print(results3$plot)
```

![](06-agepyramid_files/figure-html/two-year-bands-1.png)

## Example 4. Use the histopathology teaching data

``` r

# Load the histopathology dataset
data("histopathology", package = "ClinicoPathDescriptives")

# Create age pyramid for clinical cohort
clinical_results <- agepyramid(
    data = histopathology,
    age = "Age",
    gender = "Sex",
    female = "Female",
    male = "Male",
    bin_width = 10,
    plot_title = "Clinical Cohort Age Distribution",
    color_palette = "custom",
    female_color = "#9B59B6", # Purple
    male_color = "#1ABC9C"    # Teal
)

# View results
print(clinical_results$pyramidTable)
#> 
#>  Population Data                                                   
#>  ───────────────────────────────────────────────────────────────── 
#>    Age Group    Female (n)    Male (n)    Female (%)    Male (%)   
#>  ───────────────────────────────────────────────────────────────── 
#>    70-79                10           7        8.33 %      5.47 %   
#>    60-69                34          21       28.33 %     16.41 %   
#>    50-59                23          28       19.17 %     21.88 %   
#>    40-49                23          29       19.17 %     22.66 %   
#>    30-39                22          28       18.33 %     21.88 %   
#>    20-29                 8          15        6.67 %     11.72 %   
#>    Total               120         128      100.00 %    100.00 %   
#>  ───────────────────────────────────────────────────────────────── 
#>    Note. Percentages are column percentages within each gender
#>    (Female and Male each sum to 100%). Rounded per-bin
#>    percentages may not total exactly 100.
print(clinical_results$plot)
```

![](06-agepyramid_files/figure-html/histopathology-pyramid-1.png)

## Color Options

- `"standard"` (default) - the built-in pink/blue pair
- `"jamovi"` - follows the palette set in jamovi’s global plot settings
- `"colorblind"` - a color-vision-deficiency safe pair
- `"grayscale"` - print-friendly grays
- `"custom"` - use `female_color` and `male_color`

When `color_palette = "custom"`, `female_color` (default `"#E91E63"`)
and `male_color` (default `"#2196F3"`) accept hex codes such as
`"#FF5733"` or R color names such as `"darkgreen"`.

## Age Grouping

`bin_width` (default `5`) sets equal-width age bins. Alternatively,
`age_groups` selects a preset grouping - `"custom"` (the default, which
uses `bin_width`, or `custom_breaks` when you supply a comma-separated
list of cut points), `"who"`, `"who_infant"`, `"pediatric"`,
`"reproductive"`, `"geriatric"` or `"lifecourse"`.

With custom breaks such as `"0,18,45,65"` the last band remains
open-ended and `bin_width` is ignored. Starting the list at 18 excludes
records below 18. Age presets instead retain bands outside the range of
special interest. For example, `"geriatric"` puts all ages below 65 in
one band. To restrict the study to older adults, apply an explicit
sample filter. Bars show counts or proportions per band, so bands
covering different numbers of years cannot be compared as frequencies
per year.

### Five-year and infant age bands

- `"who"` gives 17 five-year bands from birth to under 85, plus a single
  open-ended band for ages 85 and over.
- `"who_infant"` splits the first interval into ages below 1 and ages 1
  to under 5. Use years consistently, so six months is 0.5 years.

These presets group ages. The analysis does not apply population age
standardization. Check that the final open-ended band matches the age
grouping required for your comparison.

``` r

standard_bands <- agepyramid(
    data       = histopathology,
    age        = "Age",
    gender     = "Sex",
    female     = "Female",
    male       = "Male",
    age_groups = "who",
    show_empty_bands = TRUE
)
standard_bands$pyramidTable$asDF
#>      Pop Female Male Female_Pct  Male_Pct
#> 1  70-74     10    7 0.08333333 0.0546875
#> 2  65-69     17   13 0.14166667 0.1015625
#> 3  60-64     17    8 0.14166667 0.0625000
#> 4  55-59     12   18 0.10000000 0.1406250
#> 5  50-54     11   10 0.09166667 0.0781250
#> 6  45-49      8   18 0.06666667 0.1406250
#> 7  40-44     15   11 0.12500000 0.0859375
#> 8  35-39     13   14 0.10833333 0.1093750
#> 9  30-34      9   14 0.07500000 0.1093750
#> 10 25-29      8   15 0.06666667 0.1171875
#> 11 Total    120  128 1.00000000 1.0000000
```

### Which bin edge is closed

Presets always use left-closed bands. For **Custom**, choose
`age_interval`.

- `"left"` includes the lower endpoint and excludes the upper endpoint.
  Age 65 starts the band from 65 to under 70.
- `"right"` includes the upper endpoint. The lowest band also includes
  its lower endpoint. With five-year breaks starting at zero, whole-year
  ages 0 through 5 contribute to the first band, then 6 through 10 to
  the next. Compare those widths before interpreting a larger first bar.

Set `show_empty_bands = TRUE` to keep gaps visible. For example, leaving
out an empty 50–54 band can place the 45–49 and 55–59 bands side by
side.

## Interpretation

Use one row per person if the figure describes people. With dataset
weights active, the bars and percentage calculations use sums of
positive weights, including fractions. Missing and zero weights do not
contribute. Report the analyzed row count separately from the total
weight. These descriptive summaries do not estimate survey-design
variance or confidence intervals.

The summary uses interpolated quartiles (R type 7) for equal weights.
With unequal weights it uses the first age reaching the requested
cumulative weight fraction, averaging adjacent distinct ages at exact
boundaries.

To check the denominator, enter the following four teaching records and
select `Weight` as the dataset weight. Set **Percentage base** to **Of
all observations** and enable **Natural-language summary**.

| Age | Gender | Weight |
|----:|--------|-------:|
|  20 | Female |   0.50 |
|  21 | Male   |   0.25 |
|  31 | Female |   0.10 |
|  32 | Male   |   0.15 |

Two of four records are female. Their combined weight is 0.60 out of
1.00, so their share of the total weight is 60%. Turn weighting off to
see the share of records, 50%. If only the first weight is positive, the
summary describes one contributing observation with a total weight of
0.50.

If the custom range excludes everyone or two adjacent boundaries produce
indistinguishable labels, correct the breaks and rerun. If the total
weight exceeds the numeric range, divide all weights by the same
positive factor. The percentages stay the same. Report the new units for
totals.

## Changelog

The 1.2.0 guide adds a workbook example, compares percentage
denominators and explains missing ages, weights, open-ended bands and
boundary ages.
