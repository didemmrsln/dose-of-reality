{{ config(materialized='table') }}

-- Share of each ingredient's users (weighted) who get it from 2+ products, per block.

select
    cycle, ingredient_name,
    round(100 * sum(if(has_overlap, supplement_weight, 0)) / sum(supplement_weight), 1) as cakisma_yuzdesi_agirlikli
from {{ ref('person_ingredient_flags') }}
group by 1, 2
