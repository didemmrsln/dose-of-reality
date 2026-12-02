{{ config(materialized='table') }}

-- Dashboard: usage by block x sex x age group x ethnicity (adults).

with u as (
    select
        d.seqn, d.cycle, d.gender,
        case when d.age_years < 35 then '20-34' when d.age_years < 50 then '35-49'
             when d.age_years < 65 then '50-64' else '65+' end as age_group,
        d.ethnicity_v1, d.supplement_weight as sw,
        count(distinct i.raw_product_id) as n
    from {{ ref('int_demo_all_cycles') }} as d
    left join {{ ref('int_dsqids_all_cycles') }} as i on d.seqn = i.seqn and d.cycle = i.cycle
    where d.has_supplement_data
    group by 1, 2, 3, 4, 5, 6
)

select
    cycle, gender, age_group, ethnicity_v1,
    count(*) as n_kisi,
    countif(n > 0) as n_kullanan,
    round(sum(if(n > 0, sw, 0)) / sum(sw) * 100, 1) as kullanim_yuzdesi,
    round(sum(if(n > 1, sw, 0)) / nullif(sum(if(n > 0, sw, 0)), 0) * 100, 1) as coklu_kullanim_yuzdesi
from u
group by 1, 2, 3, 4
