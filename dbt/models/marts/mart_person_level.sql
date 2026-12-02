{{ config(materialized='table') }}

-- Grain: one row per adult with supplement data and one or more vitamin/mineral ingredients.
-- THE ANALYSIS TABLE used by the notebook for survey-weighted statistics.
--   any_overlap : same ingredient (ANY vitamin/mineral ingredient) in 2+ products
--   any_exceeds : above the age-specific UL for at least one of the FIVE study ingredients
-- The two use different ingredient scopes on purpose: overlap sizes the group that could
-- stack, exceedance is only judged where a UL was verified and the ingredient passed both gates.

with overlap as (
    select cycle, seqn, logical_or(has_overlap) as any_overlap
    from {{ ref('person_ingredient_flags') }}
    group by cycle, seqn
),

exceed_five as (
    select cycle, seqn, logical_or(tot > ul) as any_exceeds
    from (
        select cycle, seqn, ingredient_name,
               sum(case when unit_convertible then quantity_mcg else 0 end) as tot,
               any_value(ul_value_mcg) as ul
        from {{ ref('int_ingredients_with_ul_all_cycles') }}
        where has_ul_defined and ingredient_name in ('VITAMIN D','IRON','MAGNESIUM','NIACIN','ZINC')
        group by 1, 2, 3
    )
    group by cycle, seqn
)

select
    o.cycle, o.seqn,
    o.any_overlap,
    coalesce(x.any_exceeds, false) as any_exceeds,
    o.any_overlap and coalesce(x.any_exceeds, false) as exceeds_with_overlap,
    d.gender, d.ethnicity_v1, d.age_years,
    d.supplement_weight, d.supplement_weight as interview_weight,
    d.combined_interview_weight, d.survey_stratum, d.survey_psu
from overlap as o
join {{ ref('int_demo_all_cycles') }} as d
    on d.cycle = o.cycle and d.seqn = o.seqn and d.has_supplement_data
left join exceed_five as x
    on o.cycle = x.cycle and o.seqn = x.seqn
