{{ config(materialized='table') }}

-- Survey-weighted usage per block (adults). Each block uses its own weight (supplement_weight:
-- WTINT2YR/WTINT4YR to 2017-20, WTDRD1 in 2021-23). Denominator: people with supplement data.
-- Expected: 52.0% (1999-02) ... 60.2% (2021-23) of adults; multi-product use among users 48.5 ... 56.9.

with u as (
    select d.seqn, d.cycle, d.supplement_weight as sw, count(distinct i.raw_product_id) as n
    from {{ ref('int_demo_all_cycles') }} as d
    left join {{ ref('int_dsqids_all_cycles') }} as i on d.seqn = i.seqn and d.cycle = i.cycle
    where d.has_supplement_data
    group by 1, 2, 3
)

select
    cycle,
    round(sum(if(n > 0, sw, 0)) / sum(sw) * 100, 1) as kullanim_yuzdesi_agirlikli,
    round(sum(if(n > 0, sw, 0)) / sum(sw) * 100, 1) as kullanim_yuzdesi_agirlikli_20plus,
    round(sum(if(n > 1, sw, 0)) / sum(if(n > 0, sw, 0)) * 100, 1) as coklu_kullanim_yuzdesi_agirlikli
from u
group by cycle
order by cycle
