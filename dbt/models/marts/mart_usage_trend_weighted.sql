{{ config(materialized='table') }}

-- Cycle bazinda AGIRLIKLI genel kullanim trendi.
-- Her cycle kendi orijinal agirligi ile hesaplanir (bkz. supplement_weight)
-- (combining-cycles formulu burada KULLANILMAZ - cycle'lar ayri ayri karsilastiriliyor)
-- Agirlik: supplement_weight (1999-2020 WTINT; 2021-2023 WTDRD1).
-- Payda: yalnizca has_supplement_data = true. 2021-2023'te telefon mulakatini
-- tamamlamayanlar 'kullanmiyor' DEGIL, 'veri yok' -> paydadan cikarilir.
-- *_20plus: JAMA Netw Open / CDC Data Brief 561 ile karsilastirma icin >=20 yas.

with usage_per_person as (

    select
        d.seqn,
        d.cycle,
        d.age_years,
        d.supplement_weight,
        count(distinct i.raw_product_id) as n_products_used

    from {{ ref('int_demo_all_cycles') }} as d
    left join {{ ref('int_dsqids_all_cycles') }} as i
        on d.seqn = i.seqn and d.cycle = i.cycle

    where d.has_supplement_data

    group by d.seqn, d.cycle, d.age_years, d.supplement_weight

)

select
    cycle,

    round(
        sum(case when n_products_used > 0 then supplement_weight else 0 end)
        / sum(supplement_weight) * 100, 1
    ) as kullanim_yuzdesi_agirlikli,

    round(
        sum(case when age_years >= 20 and n_products_used > 0 then supplement_weight else 0 end)
        / nullif(sum(case when age_years >= 20 then supplement_weight else 0 end), 0) * 100, 1
    ) as kullanim_yuzdesi_agirlikli_20plus,

    round(
        sum(case when n_products_used > 1 then supplement_weight else 0 end)
        / sum(case when n_products_used > 0 then supplement_weight else 0 end) * 100, 1
    ) as coklu_kullanim_yuzdesi_agirlikli

from usage_per_person
group by cycle
order by cycle
