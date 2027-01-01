# Benford's Law Analysis - Comprehensive Guide for Data Quality Screening

## Introduction to Benford’s Law

Benford’s Law, also known as the Newcomb-Benford Law or the First-Digit
Law, describes the frequency distribution of leading digits in many
naturally occurring datasets. It is used as a **screening** tool in
auditing, data validation, and quality assurance: a departure from the
expected digit pattern is a reason to look at how a variable was
recorded. It is never, on its own, evidence of fraud or fabrication.

### What is Benford’s Law?

#### **Mathematical Foundation**

Benford’s Law states that in many naturally occurring collections of
numbers, the leading digit d (where d ∈ {1, 2, 3, 4, 5, 6, 7, 8, 9})
occurs with probability:

**P(d) = log₁₀(1 + 1/d)**

This gives the following expected frequencies:

- Digit 1: 30.1%
- Digit 2: 17.6%
- Digit 3: 12.5%
- Digit 4: 9.7%
- Digit 5: 7.9%
- Digit 6: 6.7%
- Digit 7: 5.8%
- Digit 8: 5.1%
- Digit 9: 4.6%

The same formula extends to the first two digits (10-99, 90
combinations) and the first three digits (100-999, 900 combinations).

#### **Historical Background**

- **1881**: Astronomer Simon Newcomb first observed this pattern
- **1938**: Physicist Frank Benford rediscovered and systematically
  studied it
- **1995**: Theodore Hill published a statistical derivation of the law
- **Today**: Used in forensic accounting and in data-quality screening

### When Does Benford’s Law Apply?

#### **Conditions**

Benford’s Law describes data that:

1.  **Span several orders of magnitude** (e.g., from tens to hundreds of
    thousands)
2.  **Result from natural processes** (not artificially constrained)
3.  **Are not assigned** numbers (IDs, codes)
4.  **Are positive** (a leading digit is undefined for zero and awkward
    for change scores)
5.  **Are numerous enough** for the digit frequencies to be estimated

The module turns these into explicit requirements before it reports a
finding:

| Requirement | What happens when it is not met |
|----|----|
| No zero or negative values | The analysis stops with an error naming how many zeros and negatives were found |
| At least 30 valid observations | The analysis stops with an error |
| A span of at least two orders of magnitude | Statistics are shown, but the Assessment is **Not assessable** |
| Values recorded with at least as many significant digits as the analysis reads (2- and 3-digit analysis) | Statistics are shown, but the Assessment is **Not assessable at this digit count**, and a warning recommends 1-digit analysis |
| At least 100 observations and an expected count of at least 1 in every digit bin | Statistics are shown, but the Assessment is **Limited evidence** |

Missing values are dropped. Infinite and `NaN` values are excluded with
a warning.

#### **Variables That Often Suit the Method**

- **Financial**: Transaction amounts, charges, payments
- **Geographic**: Population sizes, river lengths
- **Counts and markers over a wide range**: Sequencing read counts,
  viral loads, tumor markers, population counts

#### **Variables That Do Not**

- **Assigned numbers**: Record numbers, phone numbers, postal codes
- **Constrained ranges**: Age, percentages, scores, most routine
  laboratory values (hemoglobin, sodium, platelet counts span far less
  than two orders of magnitude)
- **Values clustered by design**: Fixed prices, doses, protocol-defined
  time points

The module checks numerical eligibility, but it cannot tell how a
variable was generated. An assigned identifier may pass all its
numerical checks. Consider how the values arose, including rounding,
limits of detection, and repeated measurements. Range, duplicate and
missingness checks often suit clinical measurements better.

The range check can set isolated extremes aside. An exact 100-fold span
meets the range requirement, including decimal endpoints such as 0.07
and 7. Multiplying the whole series by 100 changes the endpoints to 7
and 700 and preserves the assessment. A span from 0.07 to 6.99 falls
short. Check other eligibility conditions separately. Avoid adding
extreme observations to reach the threshold.

Clearing the selected variable hides the tables, text and plot. If a
configured analysis stops, earlier results can stay on screen, greyed,
below the error message. Correct the input and rerun it before copying
results. When the decimal separator is a comma, spaces separate
thousands in the data range.

## Getting Started with Benford Analysis

### The `benford` analysis in one line

In jamovi the analysis is under **Exploration \> ClinicoPath Data
Quality \> Benford Analysis**. It has two main options. Four checkboxes
in the box **Additional Outputs** add text and are off by default:

| Option | UI label | Type | Default | Meaning |
|----|----|----|----|----|
| `var` | Variable | Variable | \- | The numeric variable to analyze |
| `digits` | Number of digits | Integer | `2` | Number of leading digits tested, min `1`, max `3` (`1` = first digit, `2` = first-two digits, `3` = first-three digits) |
| `showReport` | Report sentence | Bool | `FALSE` | Fills `reportSentence` |
| `showDetails` | Detailed text output | Bool | `FALSE` | Fills `text` and `text2` |
| `showAbout` | About this analysis | Bool | `FALSE` | Fills `explanation` |
| `showGuidelines` | Analysis guidelines | Bool | `FALSE` | Fills `todo` |

It returns these result items. Those marked *optional* are empty until
their checkbox is ticked:

| Result item | Title in jamovi | Type | Content |
|----|----|----|----|
| `explanation` | About Benford’s Law in Clinical Data | Html | *Optional.* What the analysis does and how to read the finding |
| `summary` | Analysis Summary | Table | Sample size and data range, MAD, chi-square test, Mantissa Arc Test, observations in the two most-deviating bins and the expected share there, Assessment |
| `todo` | Guidelines | Html | *Optional.* Analysis guidelines |
| `text` | Detailed Analysis Results | Preformatted | *Optional.* Data range and the test statistics |
| `digitDistribution` | Leading-Digit Distribution | Table | Expected and observed share per leading-digit bin |
| `text2` | Leading-Digit Bin Membership | Preformatted | *Optional.* Which two bins deviate most and how many observations fall in them |
| `binMembership` | Observations in the Two Selected Bins | Table | Up to 100 observations in those two bins |
| `reportSentence` | Report Sentence | Html | *Optional.* A copy-ready summary sentence |
| `plot` | Digit Distribution Analysis | Image | Diagnostic panels comparing observed and expected digit frequencies |

Errors and warnings appear as notices at the top of the results.

### Load Required Libraries and Data

The package ships an example dataset for this analysis, `benford_test`
(500 rows, 21 columns). Its columns are positive amounts and counts with
wide ranges (`transaction_amount`, `population_size`, `city_population`,
`hospital_charges`, `medicare_payment`, `prescription_cost`,
`genomic_counts`, `gene_expression`), narrow-range variables
(`wbc_count`, `platelet_count`, `narrow_range`, `truncated_data`,
`length_of_stay`), patterned variables (`rounded_values`,
`repeated_pattern`, `uniform_random`), and two columns that cannot be
analyzed as they are (`with_zeros`, `with_negatives`).

``` r

library(ClinicoPathDescriptives)
library(dplyr)

data("benford_test", package = "ClinicoPathDescriptives")

dim(benford_test)
names(benford_test)
```

### Try the saved analyses in jamovi

Open `benford_test.omv` from the Data Library. Select each analysis in
the results pane to inspect **Variable** and **Number of digits**.

| Variable | Digits | Observed values | What to look for |
|----|---:|---:|----|
| `population_size` | 1 | 500 | Nine first-digit bins. The assessment reports “No departure detected”. |
| `psa_level` | 2 | 460 | Ninety possible prefixes. The assessment reports “Departure detected”. 60 of 90 expected counts are below five, so treat the approximate p-value cautiously. |

Switch `psa_level` to one digit to compare digit counts on the same
observations. These are synthetic data. The exercise illustrates the
effect of the settings and provides no evidence about a patient’s result
or the integrity of any study.

### Basic Benford Analysis Workflow

1.  **Data selection**: Choose a positive numeric variable that spans at
    least two orders of magnitude
2.  **Benford analysis**: Run the analysis with 1, 2, or 3 leading
    digits
3.  **Interpretation**: Read the Assessment row and the notices
4.  **Follow-up**: If a departure is detected, look at how the variable
    was collected and recorded

## Core Examples and Applications

### Example 1: A Wide-Range Variable

`transaction_amount` runs from about 10 to about 99,000, almost four
orders of magnitude.

``` r

benford_result <- benford(
  data = benford_test,
  var = "transaction_amount",
  digits = 2,                   # 2 is the default; use 1 for first-digit only
  showDetails = TRUE            # fills the text output; FALSE is the default
)

# The Analysis Summary table as a data frame
benford_result$summary$asDF

# Other result items
benford_result$text               # data range and test statistics
benford_result$digitDistribution  # expected vs observed share per bin
benford_result$plot               # diagnostic plot
```

The Assessment row reads “No departure detected” (chi-square = 77.83, df
= 89, p = 0.80). With 500 observations and two digits, the MAD row also
says that its conformity label is not reliable at this sample size; see
[Mean Absolute Deviation](#mean-absolute-deviation-mad) below.

“No departure detected” means the leading-digit frequencies are
consistent with Benford’s Law. It does not establish that the data are
free of errors, because the test looks only at leading digits.

### Example 2: A Variable That Departs

``` r

benford_gene <- benford(
  data = benford_test,
  var = "gene_expression",
  digits = 1
)

benford_gene$summary$asDF
```

Here the Assessment is “Departure detected”. The first-digit counts
differ enough from the expected distribution to trigger the screening
rule. Systematic rounding, preferred or repeated values, truncation at a
detection limit, and a subset of records entered differently all produce
this, as does a variable that simply does not follow Benford’s Law. The
test does not distinguish among these causes.

`gene_expression` holds whole-number counts, and 118 of its 485 values
have a single significant digit (for example 1 to 9). A two-digit
analysis reads each missing digit as a zero, so those values pile up in
the bins ending in zero. With `digits = 2` the module therefore gives no
verdict: the Assessment is “Not assessable at this digit count” and a
warning recommends 1-digit analysis.

### Example 3: A Narrow-Range Variable

White blood cell counts in `benford_test` run from 1,000 to 50,000, a
span of 1.7 orders of magnitude.

``` r

benford_wbc <- benford(
  data = benford_test,
  var = "wbc_count",
  digits = 1
)

benford_wbc$summary$asDF
```

The statistics are computed and shown, a warning notice explains that
the data span less than two orders of magnitude, and the Assessment is
“Not assessable”. Below two orders of magnitude the leading-digit
frequencies are determined by where the range starts and stops, so a
small p-value there says nothing about recording quality.

### Example 4: Zeros and Negative Values

``` r

# The zero values stop this call. Run the second example separately.
benford(data = benford_test, var = "with_zeros")

# Keep the strictly positive values, then run again
positive_only <- benford_test %>%
  filter(!is.na(with_zeros), with_zeros > 0)

benford(data = positive_only, var = "with_zeros", digits = 1)
```

The second call runs. The remaining values span less than two orders of
magnitude, so the assessment is “Not assessable”.

Filtering changes the population under study. Keep meaningful zeros and
signed changes in the original data. Only screen a positive subset when
the research question independently justifies it, and document the
exclusions.

### Example 5: Small Samples

``` r

# 60 observations: computed, but the Assessment is "Limited evidence"
benford(data = head(benford_test, 60), var = "transaction_amount", digits = 1)

# 20 observations: the analysis stops (fewer than 30 valid values)
benford(data = head(benford_test, 20), var = "transaction_amount", digits = 1)
```

The number of digits matters here. With 500 observations, `digits = 3`
gives “Limited evidence” for `transaction_amount`, because 900 bins
cannot each have an expected count of one.

### Example 6: Simulated Data

Simulated data make it clear what the analysis reacts to. The first
column is log-normal over several orders of magnitude. In the second, a
quarter of the values are replaced by a preferred value (5, 50, 500, …).

``` r

set.seed(2026)
n <- 2000
conforming <- rlnorm(n, meanlog = 6, sdlog = 2)
heaped <- ifelse(runif(n) < 0.25, 5 * 10^floor(log10(conforming)), conforming)
sim <- data.frame(conforming, heaped)

benford(data = sim, var = "conforming", digits = 1)$summary$asDF
benford(data = sim, var = "heaped", digits = 1)$summary$asDF
```

The first is reported as “No departure detected” and the second as
“Departure detected”. The analysis reports the second departure without
knowing that preferred values caused it.

## Reading the Results in R

[`benford()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/benford.md)
returns a jamovi results object. Tables convert to data frames with
`$asDF`; the `Preformatted` items print as text and need
`showDetails = TRUE`.

``` r

res <- benford(data = benford_test, var = "transaction_amount", digits = 1,
               showDetails = TRUE)

res$summary$asDF            # statistic, value, interpretation
res$digitDistribution$asDF  # leadingDigits, expected, observed, deviation
res$binMembership$asDF      # row, value, leadingDigits
res$text                    # Preformatted
res$text2                   # Preformatted
```

With one digit, `digitDistribution` shows all nine first digits. With
two or three digits it shows the ten bins with the largest absolute
difference between observed and expected share.

The chi-square statistic and the MAD for the first digit can be
reproduced in base R:

``` r

x <- benford_test$transaction_amount
first_digit <- as.integer(substr(sprintf("%.14e", x), 1, 1))

observed <- tabulate(first_digit, nbins = 9)
expected <- log10(1 + 1 / (1:9))

chisq.test(observed, p = expected)               # X-squared = 3.25, df = 8
mean(abs(observed / sum(observed) - expected))   # MAD = 0.0078
```

To screen several variables, loop over their names. The functions in
this package capture their variable arguments unevaluated, so a variable
that holds a column name must be injected with `!!` (or passed through
[`do.call()`](https://rdrr.io/r/base/do.call.html)); writing `var = v`
would look for a column called `v`.

``` r

for (v in c("population_size", "hospital_charges", "wbc_count")) {
  res <- benford(data = benford_test, var = !!v, digits = 1)
  s <- res$summary$asDF
  cat(v, ":", s$value[s$statistic == "Assessment"], "\n")
}
```

## Understanding the Statistical Tests

### Chi-Square Goodness-of-Fit Test

The Assessment uses this test alongside the MAD rules described below.

- **Null hypothesis**: Leading digits follow Benford’s Law
- **Test statistic**: χ² = Σ\[(Observed - Expected)² / Expected\]
- **Degrees of freedom**: number of digit bins minus one - 8 with
  `digits = 1`, 89 with the default `digits = 2`, and 899 with
  `digits = 3`

The chi-square p-value is a large-sample approximation. When the
smallest expected bin count is below one, the module reports “Limited
evidence” and treats the p-value as descriptive only. The smallest
expected share is 4.6% with one digit, 0.44% with two, and 0.043% with
three, so an expected count of one in every bin needs about 22, 230, and
2,300 observations respectively.

Because the test gains power with sample size, a very large sample can
show a statistically detectable departure that is small in magnitude.
The module says so when the chi-square test and the MAD disagree.

### Mean Absolute Deviation (MAD)

- **MAD = (1/k) × Σ\|Observed share - Expected share\|**, where *k* is
  the number of digit bins

The module classifies the MAD with Nigrini’s (2012, Table 7.1) cut-offs,
which depend on the number of digits:

| Conformity label                 | 1 digit  | 2 digits  | 3 digits   |
|----------------------------------|----------|-----------|------------|
| Close conformity                 | ≤ 0.006  | ≤ 0.0012  | ≤ 0.00036  |
| Acceptable conformity            | ≤ 0.012  | ≤ 0.0018  | ≤ 0.00044  |
| Marginally acceptable conformity | ≤ 0.015  | ≤ 0.0022  | ≤ 0.00050  |
| Nonconformity                    | \> 0.015 | \> 0.0022 | \> 0.00050 |

These cut-offs were derived for large accounting populations. In smaller
samples, sampling noise alone produces a MAD above them: with two digits
and 500 observations, data that follow Benford’s Law exactly have an
expected MAD of about 0.0036, already past the “Nonconformity” cut-off
of 0.0022. The module therefore uses the MAD label for the Assessment
only when the nonconformity cut-off exceeds twice the expected sampling
noise:

| Digits | Observations needed before the MAD label is used |
|--------|--------------------------------------------------|
| 1      | 981                                              |
| 2      | 5,204                                            |
| 3      | 10,203                                           |

Below these sizes the MAD value is still shown, the row states that the
label is not reliable, and the Assessment rests on the chi-square test.

When the label is used, a MAD in the “Marginally acceptable conformity”
band is reported as a departure, and the Assessment row says whether the
chi-square test also detects one; if it does not, the evidence for that
departure is described as weak.

### Mantissa Arc Test

The Mantissa Arc Test (Alexander, 2009) examines whether the mantissas
of log₁₀(value) are uniformly spread. It is reported as a supplementary
result; the Assessment row is not based on it.

### Observations in Most-Deviating Bins

The “Observations in Most-Deviating Bins” row counts all observations in
the two bins whose shares deviate most from Benford’s Law. The same row
names the bins and gives the share expected there. With
`population_size` and one digit, 170 rows fall in the selected bins and
the table lists the first 100. Membership alone says nothing about the
quality of an individual record. After a jamovi filter, the row numbers
refer to positions in the filtered data.

### Choosing the Number of Digits

- **1 digit** (9 bins): works with the smallest samples; the MAD label
  is usable from about 1,000 observations
- **2 digits** (90 bins, the default): more sensitive to patterns such
  as heaping on particular two-digit values, but needs more data (an
  expected count of one per bin from about 230 observations; the MAD
  label from about 5,200)
- **3 digits** (900 bins): for large datasets only

Two and three digits also need values recorded to that many significant
digits. For example, 7 and 0.4 each have just one significant digit. If
too many observations lack precision, the Assessment is “Not assessable
at this digit count” and 1-digit analysis is the one to use.

A standalone *second*-digit-only test is not offered by this module.

## Interpretation Guidelines

### The Assessment Row

| Assessment | Meaning |
|----|----|
| No departure detected | Leading-digit frequencies are consistent with Benford’s Law. Not evidence that the data contain no errors. |
| Departure detected | The chi-square test or an eligible MAD label triggered the screen. Check which criterion was met before interpreting it. |
| Not assessable | The data span less than two orders of magnitude, where the method does not apply. |
| Not assessable at this digit count | Too many values are recorded with fewer significant digits than the 2- or 3-digit analysis reads. Use 1-digit analysis. |
| Limited evidence | Fewer than 100 observations, or an expected count below one in at least one digit bin. |

The Assessment reports what the tests found, not how concerned to be.
That judgment depends on how the variable was collected.

### Common Causes of a Departure

**Properties of the variable:** - The variable does not follow Benford’s
Law (bounded, assigned, or clustered by design) - A mixture of
populations measured on different scales - Truncation at a detection
limit or a reporting threshold

**Recording patterns:** - Systematic rounding - Preferred or repeated
values - A subset of records entered or converted differently -
Copy-paste duplication

**Fabrication or manipulation** can also produce a departure, but it
cannot be inferred from a departure. Establishing it requires
source-data verification and an audit trail.

### Limitations and Considerations

#### **When NOT to Use Benford Analysis**

1.  **Inappropriate data types**
    - Assigned numbers (IDs, codes)
    - Constrained ranges (percentages, ratings, most routine laboratory
      values)
    - Small samples (fewer than 100 observations)
2.  **Limits of the method**
    - Cannot establish fraud or fabrication
    - False positives and false negatives both occur
    - Requires knowledge of how the variable was generated
    - Repeated measurements within a patient can invalidate the usual
      reference distribution. Define an independent unit of analysis
      before screening

#### **Good Practice**

1.  **Data preparation**
    - Check why zeros or negatives occur. Prefer a naturally positive
      variable
    - Check the range and the sample size before interpreting anything
2.  **Analysis**
    - Decide the number of digits before looking at the result
    - Read the notices; they state which requirement, if any, was not
      met
3.  **Follow-up**
    - Treat a departure as a prompt to review data collection
    - Document the method, the number of digits, and the sample size

## Practical Applications

### Clinical and Research Data

Benford screening is most useful for variables such as charges and
payments, counts with a long right tail, and some biomarkers that range
over several orders of magnitude (for example viral load or read
counts). For those, a workflow is:

``` r

# 1. Check the range first
range(benford_test$hospital_charges, na.rm = TRUE)
log10(max(benford_test$hospital_charges, na.rm = TRUE) /
      min(benford_test$hospital_charges, na.rm = TRUE))   # orders of magnitude

# 2. Run the screen
charges <- benford(data = benford_test, var = "hospital_charges", digits = 1)

# 3. Read the Assessment and its explanation
charges$summary$asDF

# 4. If a departure is detected, see which bins drive it
charges$digitDistribution$asDF
charges$binMembership$asDF
```

`hospital_charges` has 15 missing values; they are dropped and the
analysis reports 485 observations.

### Large Datasets

No subsampling is needed. The analysis counts leading digits, which is
fast, and larger samples are what make the two- and three-digit analyses
and the MAD label usable.

## Quality Assurance Checklist

### Before the Analysis

The variable is positive (zeros and negatives removed deliberately)

The values span at least two orders of magnitude

There are at least 100 independent observations

The variable is not assigned, bounded, or fixed by design

The number of digits suits the sample size

### After the Analysis

Notices read and addressed

Assessment row recorded together with the chi-square statistic, degrees
of freedom, and p-value

MAD reported with the statement of whether its label is reliable at this
sample size

A departure described as a departure, with candidate causes, not as
evidence of misconduct

### Reporting

Number of digits and sample size stated

Exclusions (zeros, negatives, missing values) stated

Limitations acknowledged

## Troubleshooting Common Issues

#### **“Analysis stopped: non-positive values present”**

The variable contains zeros or negative values. Choose a naturally
positive measurement or justify a restricted population as in Example 4.

#### **“Analysis stopped: too few valid observations”**

Fewer than 30 valid values. Select a variable with more recorded values,
or pool comparable measurements.

#### **“Data span less than two orders of magnitude”**

The Assessment will be “Not assessable”. This is a property of the
variable, not a problem with the data. Use range, duplicate, and
missingness checks instead.

#### **“Recorded precision too low for this digit count”**

The Assessment will be “Not assessable at this digit count”. The values
have fewer significant digits than the analysis reads. Set the number of
digits to 1.

#### **Assessment is “Limited evidence”**

Either there are fewer than 100 observations, or a digit bin has an
expected count below one. Use fewer digits or more data.

#### **The MAD row says “Nonconformity” but the Assessment says “No departure detected”**

The MAD label is not reliable at that sample size and was not used. The
row says so and gives the sample size at which the label becomes usable.

#### **The Mantissa Arc Test is significant but the chi-square test is not**

The Mantissa Arc Test is supplementary. The Assessment uses the
chi-square test and, at sufficient sample sizes, MAD. Treat multiple
comparisons as exploratory.

## Conclusion

Benford’s Law analysis is an inexpensive screen for one specific
property of a variable: whether its leading digits are distributed as
expected for data spanning several orders of magnitude.

### Key Points

1.  **Check applicability first**: positive values, at least two orders
    of magnitude, at least 100 observations
2.  **Read the Assessment row**: it already accounts for range, sample
    size, and sparse bins
3.  **A departure is a signal, not a diagnosis**: it does not identify a
    cause and is never evidence of fraud on its own
4.  **No departure is not a clean bill of health**: the test examines
    leading digits only
5.  **Combine with direct checks**: `checkdata`, `dataquality`, and
    `outlierdetection` examine missingness, duplicates, ranges, and
    outliers

### References

- Nigrini MJ. *Benford’s Law: Applications for Forensic Accounting,
  Auditing, and Fraud Detection*. Wiley; 2012.
  <https://doi.org/10.1002/9781119203094>
- Alexander JC. Remarks on the use of Benford’s Law. Working paper, Case
  Western Reserve University; 2009.
  <https://doi.org/10.2139/ssrn.1505147>
- Hill TP. A statistical derivation of the significant-digit law.
  *Statistical Science*. 1995;10(4):354-363.
- Durtschi C, Hillison W, Pacini C. The effective use of Benford’s Law
  to assist in detecting fraud in accounting data. *Journal of Forensic
  Accounting*. 2004;5:17-34.
