{{ config(materialized='view') }}

-- The vitamin A UL applies to preformed vitamin A (retinol) only. DSII lists the
-- beta-carotene share of a product's vitamin A as separate rows
-- ("... % OF VITAMIN A", unit code 3 = %). This view gives that share per product so
-- the retinol-only amount can be derived. Products without a stated share are
-- treated as all retinol (an upper bound).
-- Vitamin A is checked but out of scope for the five study ingredients.

select
    cast(DSDPID as int64) as product_id,
    least(100.0, sum(DSDQTY)) as carotene_pct_of_vit_a
from {{ source('nhanes_raw', 'dsii') }}
where upper(DSDINGR) like '%OF VITAMIN A' and DSDUNIT = 3
group by 1
