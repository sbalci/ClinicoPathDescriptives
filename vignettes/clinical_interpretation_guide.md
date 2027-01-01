# Reading ClinicoPathDescriptives results in a pathology study

Start with a sentence that names the population, the observation unit, the
measurement and the denominator. The [nine guided examples](00-guided-examples.Rmd)
use the same saved settings discussed below. They are teaching exercises.
No individual treatment decision follows from these comparisons.

## What counts as one observation?

One patient can contribute several specimens, blocks or cores. If the question
concerns patients, define how specimens contribute to a patient-level result
before counting. If it concerns specimens, describe that population and
account for within-patient dependence in inference. Two rows with the same
patient identifier may represent separate visits. Keep the original records,
review the full study key and document any reconciliation.

**Before analysis**, review the measurement scale, unit, case filters, missing
codes and active dataset weights. Distinguish absent, indeterminate, untested
and missing observations. Recode blank or whitespace-only labels explicitly.
Keep a real category distinct from the label used for missing data.

## Which denominator answers the question?

In **Summary of Categorical Variables**, 40 of 120 measured specimens had a
high result (33.3%). Of all 300 records, 40 had a *recorded* high result
(13.3%) and 180 had no measurement. The first percentage concerns those
measured. The second reflects both measurement coverage and the recorded
result. Inferring positivity in the whole cohort requires assumptions about
the 180 unmeasured results.

In **Table One**, complete-case exclusion in the laboratory example retains
123 of 150 records. Compare missingness by group before comparing the retained
records. Variable-specific summaries preserve more observations but may
describe different people. Report the denominator beside each estimate.
[Heymans and Twisk](https://pubmed.ncbi.nlm.nih.gov/36150546/) discuss the
implications of assumptions about missing data.

Little’s test examines compatibility with a missing-completely-at-random
model. Non-rejection cannot establish that mechanism. The test cannot
distinguish missing at random from missing not at random. Prespecify the measurements
and check that the patterns can be analyzed. The test is withheld for
more than 53 eligible measurements, more than 31 incomplete measurements,
or a row missing all 31 incomplete measurements.

## Mean, median and spread

Choose the summary based on the question. The arithmetic mean can answer
a resource-planning question about average use per record even with a long
right tail. The median describes the middle of the observed distribution.
For skewed measurements, show quartiles and inspect the distribution before
choosing what to emphasize. A mean and SD describe sample location and spread.
A reference interval for patients requires its own definition and validation.

In **Treatment Response**, the mean recorded value is −6.62 (SD 61.65).
The median is −13.30, with the first and third quartiles at −49.68 and 18.90.
The difference between mean and median invites inspection of the upper tail.
Check the scale and direction of a response variable before interpreting its
sign. An outlier flag alone does not justify deleting a valid extreme response.

For **Categorize Continuous Variables**, report actual break points and the
side of each interval that includes equality. The ages in the quantile
example are tied. Group sizes differ even though the requested probabilities
are equally spaced. Sample-derived cut points may not transport to another
population. Keep the continuous measurements for analyses where possible.
See [Altman and Royston](https://pubmed.ncbi.nlm.nih.gov/16675816/).

## What did a quality screen actually check?

| Finding | What to verify |
|---|---|
| An unexpected clinical alert or a reassuring grade | Confirm units and population. A column name alone may trigger a rule intended for different units. Disable unsupported checks. Compare the detailed flags with the summary. |
| An outlier on only one method | Review its source record, assay limits and units. A joint distance may flag a combination missed by separate univariate rules. Report methods and voting threshold. |
| A result based on a subsample | Identify the rows analyzed and the seed. Re-estimating cutoffs on the full sample may increase or decrease the flag count. A row outside the sample is unassessed. |
| Unusual leading digits | Check rounding, truncation, positive-value eligibility, range and expected bin counts. A pattern alone cannot identify fraud. |
| Repeated values or identifiers | Compare patient, specimen, site, date and visit keys. Repeated rounded measurements and separate specimens may both be legitimate. |

## Reading the plots

### Age Pyramid

For a within-sex percentage, the denominator is the included total for that
sex. For an overall percentage, it is the entire included cohort. Review
excluded ages, omitted bands and interval endpoints before comparing two plots.
A hospital case series describes who reached that hospital. Estimating
population incidence also requires a population at risk and an observation
period. A wider bar alone cannot establish a higher incidence.

### Alluvial Diagrams

A ribbon links the categories recorded on the same row. In the histopathology
workbook they describe T stage, invasion markers and a status label. Swapping
the axes changes the presentation without changing the records. Only use
language about transitions when the variables represent ordered occasions
for the same units. Missing later observations may reflect follow-up or data
collection. The plot cannot establish why they are absent.

Check the unit represented by width. The custom layout uses matching dataset
and explicit weights once. Resolve any conflict by checking which column
contains the intended frequencies. For aggregated
records, reconcile path totals against source counts before interpreting
proportions. [jamovi's weighting guide](https://dev.jamovi.org/tutorial/tuts0202b-weighted-data)
explains automatic row expansion.

### Variable Tree and Venn Diagram

For a tree, name the parent or overall denominator and disclose pruning.
An omitted branch can still contain observations. Verify displayed branches
against underlying counts before quoting the generated text.

For a set diagram, define positivity for every marker. Among the 248 records
with both LVI and PNI known, 69 are positive for LVI only, 46 for PNI only,
37 for both and 96 for neither. Thus the LVI total is 106 and the PNI total
is 83. Adding these totals counts the 37 dual positives twice. The union
contains 152 records. With additional markers, specify whether an intersection
includes people positive for those other markers.

## Cross Tables and post-hoc comparisons

In **Histopathology Data Including Analysis**, high grade occurs in 56 of
119 Control records (47.1%) and 37 of 129 Treatment records (28.7%) with
both group and grade recorded. The absolute difference is 18.4 percentage
points, Control minus Treatment. These percentages describe the group mix.
They cannot establish a treatment effect on grade.

The overall Pearson test uses *all three* grade labels. Its p-value of
0.00996 does not quantify the difference in high-grade proportions.
For high versus low the adjusted p-value is 0.0482 with Holm and 0.0723
with Bonferroni. The counts are unchanged. Specify the comparison family and
adjustment in advance. A small p-value cannot establish practical importance,
and a large one cannot establish equivalence. See the
[American Statistical Association statement](https://www.amstat.org/asa/files/pdfs/P-ValueStatement.pdf).

| Quantity | Interpretation |
|---|---|
| Difference in proportions | Absolute difference using the stated order of groups. Multiply by 100 to express percentage points. |
| Ratio of proportions | Relative comparison. A risk ratio requires a defined risk period and suitable sampling. |
| Odds ratio | Ratio of odds, where odds equal p/(1 − p). It can differ substantially from a risk ratio for common outcomes. |
| Confidence interval | Report the estimand, method, sampling unit and uncertainty. Survey weights and clustering can require design-specific variance estimates. |

Do not infer an absolute risk reduction or a number needed to treat from
an unadjusted descriptive comparison. Those interpretations require a
defensible causal comparison over a specified period.

## Time and censoring

A recorded status proportion, the median of recorded times and median
survival are distinct quantities. For a censored outcome, define the
time origin and event and verify how censoring is recorded. A Kaplan–Meier
median is the first time the estimated survival curve reaches 0.5 or lower.
It may be unreached. Unknown vital status cannot be coded as known survival
solely to keep a record. See the [time-to-event overview](https://pubmed.ncbi.nlm.nih.gov/29768911/)
and the [clinical workflow](clinical-workflow.Rmd).

## Before copying a result

Record the analysis version, selected variables, group order, exclusions,
denominators, units, weighting, test actually run and any adjustments. Check
the table against the data, including the treatment of missing values. Keep
the workbook with its settings for reproducibility, subject to the study's
privacy requirements.
