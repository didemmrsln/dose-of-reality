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

combined_weight = (block_duration / 23.2) * block's_own_weight

The ten survey blocks span 23.2 years in total:

| Block | Duration (years) |
|---|---|
| 1999-2002 (two cycles, 4-year weight) | 4.0 |
| 2003-2004 | 2.0 |
| 2005-2006 | 2.0 |
| 2007-2008 | 2.0 |
| 2009-2010 | 2.0 |
| 2011-2012 | 2.0 |
| 2013-2014 | 2.0 |
| 2015-2016 | 2.0 |
| 2017-2020 (pre-pandemic) | 3.2 |
| 2021-2023 | 2.0 |
| Total | 23.2 |

Implementation: `int_demo_all_cycles.sql` (`combined_interview_weight` and
`combined_exam_weight` columns).

## Which weight is used where

- **Per-block estimates and trend charts** (every `mart_*` percentage by block:
  usage, overlap, above-UL, dashboard tables) use each block's OWN weight
  (`supplement_weight`). Within one block the rescaling factor cancels out, so
  the percentage is the same either way, and each block stays a stand-alone
  cross-section.
- **Pooled estimates and tests across blocks** (for example the design-based trend
  tests and the 24-year pooled share of overlap among people above a UL) use
  `combined_interview_weight`, i.e. the duration-scaled weight. `mart_person_level`
  exposes it for the notebook.
- Never use `combined_*` weights to compare blocks with each other by their raw
  weighted counts: they describe the average over the whole 23.2-year period.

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
