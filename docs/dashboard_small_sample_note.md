# Dashboard Note: Small-Sample Transparency

## Status

The `mart_dashboard_ingredient` table behind the dashboard
(cycle x ingredient x gender x age x ethnicity breakdown, 2,997 rows)
has 936 rows (31.2%) with fewer than 20 people.
(Recounted after the 2021-2023 fix and with all 10 cycles included.)

## Design decision

These rows were not deleted. They stay in the table for transparency, and every
row carries an explicit `n_kisi` (number of people) column. In the dashboard:

1. `n_kisi` is always kept visible
2. Conditional formatting flags rows where `n_kisi` < 20
3. An optional "minimum sample size" filter can be added

## Rationale

Large-looking differences in small-sample cells can be misleading.
Making this risk visible, rather than hiding it, makes the dashboard
more trustworthy.
