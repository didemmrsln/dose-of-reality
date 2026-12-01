{{ config(materialized='table') }}

-- Latest block (2021-2023) snapshot of ingredient overlap.

select
    ingredient_name,
    count(*) as toplam_kisi_ham,
    countif(has_overlap) as cakisma_sayisi_ham,
    sum(supplement_weight) as toplam_agirlik,
    sum(if(has_overlap, supplement_weight, 0)) as cakisma_agirlik,
    round(100 * sum(if(has_overlap, supplement_weight, 0)) / sum(supplement_weight), 1) as cakisma_yuzdesi_agirlikli
from {{ ref('person_ingredient_flags') }}
where cycle = '2021-2023'
group by 1
