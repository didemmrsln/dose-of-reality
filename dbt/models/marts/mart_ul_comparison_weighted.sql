{{ config(materialized='table') }}

-- Kisi + ingredient bazinda UL asimi, hem HAM hem AGIRLIKLI (2021-2023: WTDRD1 dietary_weight; telefon diyet mulakati)

with base as (
    select
        seqn,
        ingredient_name,
        category,
        ul_value_mcg,
        has_ul_defined,
        unit_convertible,
        quantity_mcg
    from {{ ref('int_ingredients_with_ul') }}
),

aggregated as (
    select
        seqn,
        ingredient_name,
        category,
        ul_value_mcg,
        has_ul_defined,
        sum(case when unit_convertible then quantity_mcg else 0 end) as total_quantity_mcg
    from base
    group by seqn, ingredient_name, category, ul_value_mcg, has_ul_defined
),

with_exceeds as (
    select
        a.*,
        tot.dietary_weight as interview_weight,
        case
            when has_ul_defined and total_quantity_mcg > ul_value_mcg then true
            when has_ul_defined then false
            else null
        end as exceeds_ul
    from aggregated a
    inner join {{ ref('stg_dsqtot_l') }} tot on a.seqn = tot.seqn and tot.dietary_weight > 0
)

select
    ingredient_name,
    category,

    count(*) as toplam_kisi_ham,
    countif(exceeds_ul) as asim_sayisi_ham,
    round(countif(exceeds_ul) / count(*) * 100, 1) as asim_yuzdesi_ham,

    sum(interview_weight) as toplam_agirlik,
    sum(case when exceeds_ul then interview_weight else 0 end) as asim_agirlik,
    round(
        sum(case when exceeds_ul then interview_weight else 0 end)
        / sum(interview_weight) * 100, 1
    ) as asim_yuzdesi_agirlikli

from with_exceeds
where has_ul_defined
group by ingredient_name, category
