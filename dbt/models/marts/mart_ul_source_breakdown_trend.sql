{{ config(materialized='table') }}

-- Is exceedance driven by stacking (overlap) or by one high-dose product? Per ingredient and block.

select
    cycle, ingredient_name,
    count(*) as toplam_kisi,
    countif(has_overlap and exceeds_ul) as hem_cakisma_hem_asim_kisi,
    countif(not has_overlap and exceeds_ul) as sadece_asim_kisi,
    round(100 * sum(if(has_overlap and exceeds_ul, supplement_weight, 0)) / sum(supplement_weight), 1) as cakismali_asim_yuzdesi_agirlikli,
    round(100 * sum(if(not has_overlap and exceeds_ul, supplement_weight, 0)) / sum(supplement_weight), 1) as tek_urun_asim_yuzdesi_agirlikli
from {{ ref('person_ingredient_flags') }}
where has_ul_defined
group by 1, 2
