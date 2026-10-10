{{ config(materialized='view') }}

select
    SEQN as seqn,
    DSDPID as product_id,
    DSDSUPP as product_name,
    DSDACTSS as days_used_30d,
    DSDANTA as antacid_flag,  -- ~0 (SAS zero 5.4e-79) = supplement, 1 = antacid w/ supplements, 2 = antacid w/ medications
    WTDRD1 as dietary_weight
from {{ source('nhanes_raw', 'dsqids_l') }}
