{{ config(materialized='table') }}

-- Unweighted usage counts per survey block (adults).

with u as (
    select d.seqn, d.cycle, count(distinct i.raw_product_id) as n
    from {{ ref('int_demo_all_cycles') }} as d
    left join {{ ref('int_dsqids_all_cycles') }} as i on d.seqn = i.seqn and d.cycle = i.cycle
    where d.has_supplement_data
    group by 1, 2
)

select
    cycle,
    count(*) as toplam_kisi,
    countif(n > 0) as supplement_kullanan_kisi,
    round(countif(n > 0) / count(*) * 100, 1) as kullanim_yuzdesi,
    round(avg(case when n > 0 then n end), 2) as ort_urun_sayisi_kullananlar,
    countif(n > 1) as coklu_urun_kullanan_kisi,
    round(countif(n > 1) / countif(n > 0) * 100, 1) as coklu_kullanim_yuzdesi
from u
group by cycle
order by cycle
