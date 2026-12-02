# Note: NHANES "Combining Cycles" Weight Adjustment

## Rule

When combining several NHANES cycles, the survey weights must be rescaled
by total duration.

## Source

Standard rule (for equal 2-year cycles):
"The standard rule is to divide the original two-year sample weight by
the number of cycles being combined."
https://ehsanx.github.io/EpiMethods/surveydata0.html

Special case (2017-2020 "pre-pandemic", 3.2 years):
"To combine 2015-2016 (2 years) and 2017-March 2020 (3.2 years), the new
weight (MEC52Y) would be calculated as: MEC52Y = (2 / 5.2) * WTMEC2YR..."
https://ehsanx.github.io/EpiMethods/surveydata0.html

Official CDC NHANES Tutorials (Weighting Module):
https://wwwn.cdc.gov/nchs/nhanes/tutorials/weighting.aspx

## Formula applied

combined_weight = (cycle_duration / total_duration) * cycle's_own_2year_weight

| Cycle | Duration (years) |
|---|---|
| 2011-2012 | 2.0 |
| 2013-2014 | 2.0 |
| 2015-2016 | 2.0 |
| 2017-2020 | 3.2 |
| 2021-2023 | 2.0 |
| Total | 11.2 |

Implementation: `int_demo_all_cycles.sql` (`combined_interview_weight` and
`combined_exam_weight` columns).

## Important note

The `combined_*` weights are used only to summarise all of 2011-2023 as a single
cross-section. For trend analysis (comparison across cycles), each cycle's OWN
original weight must be used.

## 2021-2023 supplement data: different weight and denominator (CORRECTION)

In the 1999-2020 cycles the supplement questions were part of the household
interview, so `WTINT2YR` and all interview participants were the correct
denominator. In 2021-2023 (CDC Data Brief 561) the 30-day supplement data were
collected in the post-MEC **telephone dietary interview** because of COVID.
Consequences:

- Weight: the **Dietary Day 1 weight (`WTDRD1`)**, which adjusts for telephone
  non-response and day of week. `WTINT2YR` is not used.
- Denominator: people with a non-missing DSDCOUNT in DSQTOT_L (n=6,754 across all
  ages, matching CDC). DSQTOT_L has 8,860 rows, but 2,106 of them have DSDCOUNT
  empty = no supplement data. People who did not complete the telephone interview
  have NO supplement data. They are "no data", not "non-users", and are removed
  from the denominator of the usage rate. For adults 20+ this gives 4,793 people.
- Implementation: `int_demo_all_cycles.supplement_weight` and
  `has_supplement_data`. In earlier cycles `supplement_weight = interview_weight`
  and `has_supplement_data = true`.
- Old (wrong) calculation: 4,017 / 11,933 = 33.7% (weighted 34.3%). CDC's adult
  (age 20+) estimate is 60.2%. For comparison see
  `mart_usage_trend_weighted.kullanim_yuzdesi_agirlikli_20plus`.
