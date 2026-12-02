{{ config(materialized='table') }}

select cycle, seqn, ingredient_name, has_overlap
from {{ ref('person_ingredient_flags') }}
