# Summary of Continuous Variables in Clinical Data

## Compare measurements with different distributions

Open `summarydata_test.omv` in jamovi and choose **Exploration \>
ClinicoPath Descriptives \> Summary of Continuous Variables**. Compare
`age_normal` and `weight_normal` with `psa_mild_skew` and
`crp_moderate_skew`. Enable **Distribution diagnostics**, **Outlier
detection**, **Draft report sentences** and **Interpretation guidance
and glossary**. **Distribution plots** is on by default. The tables
follow the number format of jamovi, which you can change in the jamovi
settings.

``` r

library(ClinicoPathDescriptives)
data("summarydata_test", package = "ClinicoPathDescriptives")

measurements <- summarydata(
  data = summarydata_test,
  vars = c("age_normal", "weight_normal", "psa_mild_skew", "crp_moderate_skew"),
  distr = TRUE, outliers = TRUE,
  report_sentences = TRUE, show_guidance = TRUE
)
stats_table <- measurements$statistics$asDF
stats_table
```

    ##                              variable   n missing    mean        sd minimum
    ## "age_normal"               age_normal 200       0 64.6450 11.675640    29.0
    ## "weight_normal"         weight_normal 200       0 74.1395 15.592476    40.0
    ## "psa_mild_skew"         psa_mild_skew 200       0  6.5065  5.010051     0.7
    ## "crp_moderate_skew" crp_moderate_skew 200       0  4.7190  5.945298     0.2
    ##                         q1 median     q3 maximum
    ## "age_normal"        58.000  65.00 73.000    97.0
    ## "weight_normal"     64.500  73.95 84.875   123.4
    ## "psa_mild_skew"      3.275   5.50  8.350    40.7
    ## "crp_moderate_skew"  1.400   3.00  5.400    41.8

``` r

print(measurements$distributionPlots)
```

![](03-summarydata_files/figure-html/continuous-summaries-1.png)

The age mean (64.645) and median (65) are close. For `crp_moderate_skew`
the mean is 4.719, the median is 3.0 and the maximum is 41.8. Review the
plot and the recorded units. A few large values can raise the mean. The
median and quartiles help describe a typical record, while the mean may
be relevant when the target is an average. State the quantity of
interest and check the draft against the data before reporting it.

The analysis uses unweighted rows and each variable’s available values.
In R, `$asDF` returns unrounded results. The report sentences follow the
precision of the data, with one more decimal for the mean and the SD. Q1
and Q3 are the 25th and 75th percentiles using R quantile type 7. The
interquartile range (IQR) is Q3 minus Q1. The SD is the sample standard
deviation.

Two more outputs are off by default. **Summary sentences**
(`summary_text = TRUE`) gives one line of text per variable, and
**Styled table** (`styledTable = TRUE`) gives a formatted table with
small plots. Without these options `measurements$text` and
`measurements$text1` are empty.

## Reproduce an outlier flag

``` r

crp <- summarydata_test$crp_moderate_skew
q <- quantile(crp, c(0.25, 0.75), type = 7, na.rm = TRUE, names = FALSE)
lower <- q[1] - 1.5 * diff(q)
upper <- q[2] + 1.5 * diff(q)
flag <- which(crp < lower | crp > upper)
c(lower = lower, upper = upper, flagged = length(flag))
```

    ##   lower   upper flagged 
    ##    -4.6    11.4    20.0

``` r

head(data.frame(row = flag, value = crp[flag]))
```

    ##   row value
    ## 1   1  30.7
    ## 2  21  12.7
    ## 3  23  11.6
    ## 4  24  21.0
    ## 5  37  15.2
    ## 6  58  15.8

Here Q1 is 1.4, Q3 is 5.4 and the upper fence is 11.4. The rule flags
observations strictly beyond the fences. These are statistical review
flags. They do not define a clinical reference interval, change values
or remove observations. Compare the flagged values with source records
and units. A long right tail can produce many genuine large results.

The analysis withholds this rule for fewer than four recorded
observations, a zero IQR or a value occurring in more than two thirds of
observations. For example, with seven zeros and three tens, the notice
reports that 7 of 10 values are identical and skips the screen. The
quartiles are 0 and 7.5. Even though all ten observations fall within
the calculated fences of −11.25 and 18.75, the result is still a skipped
screen. Check how the zeros were coded and whether the measurement has a
detection limit.

## Read the distribution diagnostics

``` r

measurements$distribution$asDF
```

    ##                              variable         w            p   skewness
    ## "age_normal"               age_normal 0.9958667 8.670186e-01 -0.1493091
    ## "weight_normal"         weight_normal 0.9909311 2.433621e-01  0.1585822
    ## "psa_mild_skew"         psa_mild_skew 0.7449304 2.814742e-17  3.1153432
    ## "crp_moderate_skew" crp_moderate_skew 0.6240450 9.725205e-21  3.4915423
    ##                      kurtosis
    ## "age_normal"         3.094072
    ## "weight_normal"      2.988995
    ## "psa_mild_skew"     18.286422
    ## "crp_moderate_skew" 18.457521

The four statistics have their own table, **Distribution Diagnostics**.
A value that cannot be computed is an empty cell, and a footnote gives
the reason. For `crp_moderate_skew` the skewness is 3.49 and the
kurtosis 18.46.

- Shapiro–Wilk uses 3 to 5,000 nonmissing, nonconstant observations. It
  can detect small departures in large samples and miss important
  departures in small samples. Ties and measurement rounding affect the
  test.
- Type 1 moment skewness uses at least three observations. Positive
  values indicate a longer or heavier right tail in many common
  distributions. Pearson kurtosis uses at least four observations and
  has a normal reference of 3. Both statistics require variation.
- These tests are unadjusted across variables. A large p-value cannot
  establish normality. For a later model, examine the relevant
  within-group observations, paired differences or residuals and
  consider the study design.
- Very large offsets relative to the spread can degrade numerical
  precision. For example, subtract a documented time origin before
  summarizing elapsed times. Retain the origin and units with any
  transformed results.
- If a histogram of a variable would need more than 200 bars, a warning
  says that the variable has values far from the rest. Check those
  values for different units or missing-value codes such as 999 against
  the codebook.

## Audit changing sample sizes

``` r

available <- summarydata(
  data = summarydata_test,
  vars = c("bmi_complete", "systolic_bp_low_missing", "ldl_moderate_missing")
)
available$statistics$asDF[, c("variable", "n", "missing")]
```

    ##                                          variable   n missing
    ## "bmi_complete"                       bmi_complete 200       0
    ## "systolic_bp_low_missing" systolic_bp_low_missing 194       6
    ## "ldl_moderate_missing"       ldl_moderate_missing 170      30

Adding a variable with missing results leaves the other summaries on
their own available records. Record the valid N and missing count for
each measurement. **Interpretation guidance and glossary** also gives
the missing percentage, with extra decimal places close to 0% and 100%.
For example, one missing value in 2,501 records appears as 0.040%
missing. Entirely missing columns cannot supply a summary. Repeated
measurements contribute separate rows, so a patient with more visits can
influence the result more heavily.

For another exercise, open `treatmentResponse.omv` and inspect
`ResponseValue`. Compare the distribution and flagged observations with
the source values before assigning clinical meaning to the sign or size
of a change.
