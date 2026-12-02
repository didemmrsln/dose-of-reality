{{ config(materialized='table') }}

-- Share of each ingredient's users (weighted) above the age-specific UL, per block.
-- Study ingredients: vitamin D 0.0 -> 16.5, iron 8.3 -> 17.6 (peak 19.6), magnesium 7.1 -> 13.7,
-- niacin 24.1 -> 12.3, zinc 3.6 -> 10.8 (1999-02 -> 2021-23).

select
    cycle, ingredient_name,
    round(100 * sum(if(exceeds_ul, supplement_weight, 0)) / sum(supplement_weight), 1) as asim_yuzdesi_agirlikli
from {{ ref('person_ingredient_flags') }}
where has_ul_defined
group by 1, 2
