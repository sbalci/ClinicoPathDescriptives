# Table One for a Clinical Cohort

## Describe the cohort before comparing groups

Open `tableone_test.omv` in jamovi and select a Table One output to
inspect its settings. To start a new analysis choose **Exploration \>
ClinicoPath Descriptives \> Table One**. The example has 150 synthetic
records. Decide what a row represents before calling this a patient
count. Multiple samples from a single patient can change a patient-level
summary.

Table One summarizes the whole cohort. For group columns, hypothesis
tests or standardized differences, use **Cross Tables**. Table One
supplies descriptive summaries without confidence intervals.

## Standard medical format

Select `Age` and `Sex` as **Variables**. Turn on **Analysis summary**,
**About this analysis** and **Copy-ready report sentence**. The default
continuous summary is mean (SD). Enable **Median (Q1, Q3)** to see how
the same records look with the median and quartiles.

``` r

library(ClinicoPathDescriptives)
data("tableone_test", package = "ClinicoPathDescriptives")

basic <- tableone(
  data = tableone_test, vars = c("Age", "Sex"), sty = "t1",
  nonnormal = TRUE, showSummary = TRUE, showAbout = TRUE,
  showReportSentence = TRUE
)
basic$standardTable
```

| Table One (Standard medical format) |  |  |  |  |
|:---|----|:---|----|----|
|  |  |  | Missing |  |
| Variable |  | Overall | N | Percent |
| Number of cases |  | 150 |  |  |
| Age | Median (Q1, Q3) | 61.50 (55.00, 70.00) | 0 | 0.00 % |
| Sex | Male | 91 (60.7) | 0 | 0.00 % |
| *Note.* Continuous variables are shown as median (Q1, Q3) using R type-7 quartiles; categorical variables as N (percent of cases with a recorded value for that variable). |  |  |  |  |
| *Note.* A variable with two categories is shown by its second category only. |  |  |  |  |
| *Note.* Missing counts the cases without a recorded value, as a number and as a percentage of all cases in the table. |  |  |  |  |

Median age is 61.5 years and the middle half of recorded ages runs from
55 to 70. The brackets give the two quartiles. Their difference, 15
years, is the interquartile range. The binary row identifies the level
being counted (here 91/150 Male). Check which level appears before
quoting its percentage. A note below the table says that a variable with
two categories is shown by its second category only. The last two
columns, **N** and **Percent** under the heading **Missing**, count the
records without a value. Both are 0 here. Add `PreinvasiveComponent` and
leave **Missing-value exclusion (NA)** off. Three of 150 records lack
this result, so the columns show 3 and 2%. **Publication-ready
descriptives** and **Comprehensive descriptive table** have the same two
columns.

## Publication-ready descriptives

``` r

pathology <- tableone(
  data = tableone_test,
  vars = c("TumorSize", "TumorStage", "Grade", "LymphNodes",
           "LVI", "PNI", "PreinvasiveComponent", "TumorType"),
  sty = "t2", excl = FALSE, showReportSentence = TRUE
)
pathology$publicationTable
```

| Summary Table (Publication-ready) |  |  |  |  |
|:---|----|:---|----|----|
|  |  |  | Missing |  |
| Variable |  | Overall | N | Percent |
| Number of cases |  | 150 |  |  |
| TumorSize | Median (Q1, Q3) | 4.55 (2.90, 6.40) | 0 | 0.00 % |
| TumorStage | I | 34 (23%) | 0 | 0.00 % |
|  | II | 56 (37%) |  |  |
|  | III | 37 (25%) |  |  |
|  | IV | 23 (15%) |  |  |
| Grade | 1 | 29 (19%) | 0 | 0.00 % |
|  | 2 | 85 (57%) |  |  |
|  | 3 | 36 (24%) |  |  |
| LymphNodes | Negative | 68 (45%) | 0 | 0.00 % |
|  | Positive | 82 (55%) |  |  |
| LVI | Absent | 87 (58%) | 0 | 0.00 % |
|  | Present | 63 (42%) |  |  |
| PNI | Absent | 116 (77%) | 0 | 0.00 % |
|  | Present | 34 (23%) |  |  |
| PreinvasiveComponent | Absent | 80 (54%) | 3 | 2.00 % |
|  | Present | 67 (46%) |  |  |
| TumorType | Adenocarcinoma | 80 (53%) | 0 | 0.00 % |
|  | Mixed | 23 (15%) |  |  |
|  | Other | 7 (4.7%) |  |  |
|  | Squamous Cell | 40 (27%) |  |  |
| *Note.* Continuous variables are shown as median (Q1, Q3) using type-2 quartiles; categorical variables as N (percent of cases with a recorded value for that variable). |  |  |  |  |
| *Note.* Missing counts the cases without a recorded value, as a number and as a percentage of all cases in the table. |  |  |  |  |

This style reports medians and quartiles for continuous measurements. It
uses R quantile type 2, which can differ from the type 7 quartiles of
Standard medical format. The `nonnormal` switch only affects `"t1"`.
This style can show a numeric variable with fewer than ten distinct
values as categories. A notice above the results names such variables.
Set category codes to Nominal or Ordinal in jamovi, or use a factor in
R.

With `excl = FALSE` (default), each variable uses its recorded cases.
For example, three records lack `PreinvasiveComponent` in this dataset.
Its category percentages use 147 recorded values. The other variables
can retain all 150 cases.

The jamovi table follows your number format and theme, and copies into a
document as a table. For a version with the layout of a printed table,
tick **Styled table** below **Table style**. In R, set
`styledTable = TRUE` and read `tablestyle2`. The numbers are the same.

``` r

styled <- tableone(
  data = tableone_test,
  vars = c("TumorSize", "TumorStage", "PreinvasiveComponent"),
  sty = "t2", styledTable = TRUE
)
cat(as.character(styled$tablestyle2$content))
```

| Characteristic           |      N = 150      |
|:-------------------------|:-----------------:|
| TumorSize                | 4.55 (2.90, 6.40) |
| TumorStage               |                   |
| I                        |     34 (23%)      |
| II                       |     56 (37%)      |
| III                      |     37 (25%)      |
| IV                       |     23 (15%)      |
| PreinvasiveComponent     |                   |
| Absent                   |     80 (54%)      |
| Present                  |     67 (46%)      |
| Unknown                  |         3         |
| ¹ Median (Q1, Q3); n (%) |                   |

## Comprehensive descriptive table

``` r

labs <- tableone(
  data = tableone_test, vars = c("Hemoglobin", "WBC", "Ki67", "CA199"),
  sty = "t3", excl = TRUE, showSummary = TRUE
)
labs$comprehensiveTable
```

| Descriptive Table (Comprehensive) |  |  |  |  |
|:---|----|:---|----|----|
|  |  |  | Missing |  |
| Variable |  | Overall | N | Percent |
| Number of cases |  | 123 |  |  |
| Hemoglobin | Mean (SD) | 12.39 (2.27) | 0 | 0.00 % |
|  | Range | 6.00 - 19.50 |  |  |
| WBC | Mean (SD) | 8.43 (3.03) | 0 | 0.00 % |
|  | Range | 2.00 - 16.40 |  |  |
| Ki67 | Mean (SD) | 36.41 (20.48) | 0 | 0.00 % |
|  | Range | 0.00 - 87.00 |  |  |
| CA199 | Mean (SD) | 63.69 (124.56) | 0 | 0.00 % |
|  | Range | 0.70 - 1228.30 |  |  |
| *Note.* Continuous variables are shown as mean (SD) and range; categorical variables as N (percent of cases with a recorded value for that variable). |  |  |  |  |
| *Note.* Missing counts the cases without a recorded value, as a number and as a percentage of all cases in the table. |  |  |  |  |

Here **Missing-value exclusion (NA)** restricts all four laboratory
summaries to the same 123 records. This style includes means, standard
deviations and observed ranges. Turn exclusion off to compare
variable-specific samples. A complete-case analysis can select a
different clinical population when testing depends on patient
characteristics. Describe the exclusions and confirm measurement units
before using any draft text.

## Simple frequency tables

``` r

outcomes <- tableone(
  data = tableone_test, vars = c("Treatment", "Response", "VitalStatus"),
  sty = "t4", excl = FALSE
)
freq <- outcomes$frequencyTable$asDF
freq[freq$variable == "Response", ]
```

    ##                                  variable               level   n   percent
    ## "Response\\nComplete Response"   Response   Complete Response  20 0.1333333
    ## "Response\\nPartial Response"    Response    Partial Response  54 0.3600000
    ## "Response\\nProgressive Disease" Response Progressive Disease  34 0.2266667
    ## "Response\\nStable Disease"      Response      Stable Disease  39 0.2600000
    ## "Response\\nMissing"             Response             Missing   3 0.0200000
    ## "Response\\nTotal"               Response               Total 150 1.0000000
    ##                                  validPercent
    ## "Response\\nComplete Response"      0.1360544
    ## "Response\\nPartial Response"       0.3673469
    ## "Response\\nProgressive Disease"    0.2312925
    ## "Response\\nStable Disease"         0.2653061
    ## "Response\\nMissing"                       NA
    ## "Response\\nTotal"                  1.0000000

Twenty records show Complete Response. **Percent** uses all 150 records
(13.3%). **Valid Percent** uses the 147 with recorded response (13.6%).
The R columns `percent` and `validPercent` store proportions from 0
to 1. Keep the three missing responses visible and avoid counting them
as treatment failures without a specified endpoint definition.

This style accepts nominal, ordinal, text and logical variables with at
most 20 recorded categories. A level without observations is listed with
a count of 0, and numeric measurements are skipped. Variables omitted
from a style or entirely missing do not define the complete-case sample.
With **Styled table** on (`styledTable = TRUE`) the same values also
appear as styled HTML tables, one per variable, in
`outcomes$tablestyle4`.

Try selecting `Age` and `Response` together. The **Not tabulated** note
explains why the frequency table covers only `Response`. For a missing
response, use the dataset’s missing-value code. A recorded blank string
counts as a category in this style. Check for blank strings before
comparing these results with **Summary of Categorical Variables**, which
counts them as missing.

If a calculation fails for one column, review the surviving tables and
the note for that column. Table One withholds the analysis summary and
copy-ready text until the error is resolved. If no table can be
produced, check the selected variables, active filters and missing-value
exclusion.

Warnings about a small sample, missing values, lost cases and numbers
that look like category codes appear above the results. **Data quality
check** (`showDataQuality = TRUE`) adds general advice in a separate
panel. It is off by default.

## Check weights before reporting

With dataset weights active, Table One can expand integer frequencies
into repeated observations. The reported N can therefore be the sum of
frequencies even where the draft refers to rows. Keep a record of the
source row count and the frequency total. Turn weights off for raw
record counts. Fractional weights may be rounded during expansion. A
complex survey needs methods that account for its design.
