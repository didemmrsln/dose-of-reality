{{ config(materialized='table') }}

-- Grain: one row per person x ingredient (people with supplement data only).
-- has_overlap  : the person gets this ingredient from 2+ distinct products.
-- exceeds_ul   : summed labelled daily amount across all products is above the age-specific UL.
-- is_study_ingredient: one of the five study ingredients (exceedance is reported for these only).

with ov as (
    select cycle, seqn, ingredient_name,
           count(distinct dspi_product_id) > 1 as has_overlap
    from {{ ref('int_supplement_ingredients_all_cycles') }}
    group by 1, 2, 3
),

ex as (
    select cycle, seqn, ingredient_name,
           any_value(age_years) as age_years,
           any_value(has_ul_defined) as has_ul_defined,
           sum(case when unit_convertible then quantity_mcg else 0 end) as tot,
           any_value(ul_value_mcg) as ul
    from {{ ref('int_ingredients_with_ul_all_cycles') }}
    group by 1, 2, 3
)

select
    o.cycle, o.seqn, o.ingredient_name, e.age_years, d.supplement_weight,
    o.has_overlap, e.has_ul_defined,
    case when e.has_ul_defined then e.tot > e.ul end as exceeds_ul,
    o.ingredient_name in ('VITAMIN D','IRON','MAGNESIUM','NIACIN','ZINC') as is_study_ingredient
from ov as o
join ex as e using (cycle, seqn, ingredient_name)
join {{ ref('int_demo_all_cycles') }} as d
    on d.cycle = o.cycle and d.seqn = o.seqn and d.has_supplement_data
