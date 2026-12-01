-- Fails (returns a row) if the 2021-23 headline shares drift from the published figures
-- (overlap 40.5%, above a UL 31.7% among adult vitamin/mineral users, survey-weighted).
select *
from {{ ref('mart_headline_person_level') }}
where cycle = '2021-2023'
  and (abs(pct_any_overlap - 40.5) > 0.1 or abs(pct_any_exceeds_ul - 31.7) > 0.1)
