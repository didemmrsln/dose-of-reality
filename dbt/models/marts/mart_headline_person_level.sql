{{ config(materialized='table') }}

-- Headline shares per survey block, adults, survey-weighted, among vitamin/mineral users.
-- Expected 2021-2023: pct_any_overlap 40.5, pct_any_exceeds_ul 31.7 (see tests/assert_headline_2021_23.sql).

select
    cycle,
    count(*) as n_users,
    round(100 * sum(if(any_overlap, supplement_weight, 0)) / sum(supplement_weight), 1) as pct_any_overlap,
    round(100 * sum(if(any_exceeds, supplement_weight, 0)) / sum(supplement_weight), 1) as pct_any_exceeds_ul,
    round(100 * sum(if(exceeds_with_overlap, supplement_weight, 0))
          / nullif(sum(if(any_exceeds, supplement_weight, 0)), 0), 1) as pct_of_exceeders_with_overlap
from {{ ref('mart_person_level') }}
group by cycle
