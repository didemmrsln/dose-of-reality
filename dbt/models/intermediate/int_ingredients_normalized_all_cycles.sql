{{ config(materialized='view') }}

-- Unit conversion to micrograms. IU is convertible only for vitamins A, D and E.
-- Units that cannot be converted (% DV, etc.) count as 0 in totals (documented limitation).
-- Vitamin A: the beta-carotene share is subtracted so only retinol is compared with the UL.

select
    n.seqn, n.cycle, n.product_id, n.product_name, n.age_years, n.gender, n.ethnicity_v1, n.ethnicity_v3,
    n.ingredient_name, n.quantity, n.unit_code, n.category, n.unit_label,
    case
        when n.ingredient_name = 'VITAMIN A'
            then n.quantity_mcg * (1 - coalesce(c.carotene_pct_of_vit_a, 0) / 100.0)
        else n.quantity_mcg
    end as quantity_mcg,
    n.unit_convertible,
    c.carotene_pct_of_vit_a
from (
    select
        seqn, cycle, dspi_product_id as product_id, product_name, age_years, gender, ethnicity_v1, ethnicity_v3,
        ingredient_name, quantity, unit_code, category,
        case unit_code
            when 1 then 'mg' when 2 then 'IU' when 3 then '% DV' when 4 then 'mcg' when 5 then 'gm'
            when 6 then 'mL' when 7 then 'kcal' when 8 then 'DU' when 9 then 'HUT' when 10 then 'LU'
        end as unit_label,
        case
            when unit_code = 1 then quantity * 1000
            when unit_code = 4 then quantity
            when unit_code = 5 then quantity * 1000000
            when unit_code = 2 and ingredient_name = 'VITAMIN A' then quantity * 0.3
            when unit_code = 2 and ingredient_name = 'VITAMIN D' then quantity * 0.025
            when unit_code = 2 and ingredient_name = 'VITAMIN E' then quantity * 670
            else null
        end as quantity_mcg,
        case
            when unit_code in (1, 4, 5) then true
            when unit_code = 2 and ingredient_name in ('VITAMIN A', 'VITAMIN D', 'VITAMIN E') then true
            else false
        end as unit_convertible
    from {{ ref('int_supplement_ingredients_all_cycles') }}
) as n
left join {{ ref('stg_vitamin_a_carotene_share') }} as c
    on n.ingredient_name = 'VITAMIN A' and n.product_id = c.product_id
