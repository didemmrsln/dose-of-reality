{{ config(materialized='table') }}

-- Dashboard: ingredient x block x sex x age group x ethnicity (adults, five study ingredients).

with c as (
    select
        f.cycle, f.seqn, f.ingredient_name, f.has_overlap, f.exceeds_ul, f.supplement_weight as sw,
        d.gender, d.ethnicity_v1,
        case when f.age_years < 35 then '20-34' when f.age_years < 50 then '35-49'
             when f.age_years < 65 then '50-64' else '65+' end as age_group
    from {{ ref('person_ingredient_flags') }} as f
    join {{ ref('int_demo_all_cycles') }} as d on d.cycle = f.cycle and d.seqn = f.seqn
    where f.has_ul_defined and f.is_study_ingredient
)

select
    cycle, ingredient_name, gender, age_group, ethnicity_v1,
    count(*) as n_kisi,
    countif(has_overlap) as n_cakisma,
    countif(exceeds_ul) as n_asim,
    countif(has_overlap and exceeds_ul) as n_cakismali_asim,
    countif(not has_overlap and exceeds_ul) as n_tek_urun_asim,
    round(sum(if(has_overlap, sw, 0)) / sum(sw) * 100, 1) as cakisma_yuzdesi,
    round(sum(if(exceeds_ul, sw, 0)) / sum(sw) * 100, 1) as asim_yuzdesi,
    round(sum(if(has_overlap and exceeds_ul, sw, 0)) / sum(sw) * 100, 1) as cakismali_asim_yuzdesi,
    round(sum(if(not has_overlap and exceeds_ul, sw, 0)) / sum(sw) * 100, 1) as tek_urun_asim_yuzdesi
from c
group by 1, 2, 3, 4, 5
