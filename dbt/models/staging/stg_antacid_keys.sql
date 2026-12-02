{{ config(materialized='view') }}

-- Antacid records (DSDANTA 1-9) sit in the same raw tables as supplements.
-- Antacids are not supplements, so every cycle's antacid product rows are listed here
-- and removed in int_dsqids_all_cycles. (2021-23 antacids are filtered earlier, in
-- the stg_dsqids_l branch of that model.)
-- Raw column for the product id: DSDSUPID up to 2015-16, DSDPID from 2017-20.

select distinct cycle, seqn, product_id
from (
    select '1999-2002' as cycle, cast(SEQN as int64) as seqn, cast(cast(DSDSUPID as int64) as string) as product_id, DSDANTA as a from {{ source('nhanes_raw', 'dsqids_1999_2000') }}
    union all select '1999-2002', cast(SEQN as int64), cast(cast(DSDSUPID as int64) as string), DSDANTA from {{ source('nhanes_raw', 'dsqids_2001_2002') }}
    union all select '2003-2004', cast(SEQN as int64), cast(cast(DSDSUPID as int64) as string), DSDANTA from {{ source('nhanes_raw', 'dsqids_2003_2004') }}
    union all select '2005-2006', cast(SEQN as int64), cast(cast(DSDSUPID as int64) as string), DSDANTA from {{ source('nhanes_raw', 'dsqids_2005_2006') }}
    union all select '2007-2008', cast(SEQN as int64), cast(cast(DSDSUPID as int64) as string), DSDANTA from {{ source('nhanes_raw', 'dsqids_2007_2008') }}
    union all select '2009-2010', cast(SEQN as int64), cast(cast(DSDSUPID as int64) as string), DSDANTA from {{ source('nhanes_raw', 'dsqids_2009_2010') }}
    union all select '2011-2012', cast(SEQN as int64), cast(cast(DSDSUPID as int64) as string), DSDANTA from {{ source('nhanes_raw', 'dsqids_2011_2012') }}
    union all select '2013-2014', cast(SEQN as int64), cast(cast(DSDSUPID as int64) as string), DSDANTA from {{ source('nhanes_raw', 'dsqids_2013_2014') }}
    union all select '2015-2016', cast(SEQN as int64), cast(cast(DSDSUPID as int64) as string), DSDANTA from {{ source('nhanes_raw', 'dsqids_2015_2016') }}
    union all select '2017-2020', cast(SEQN as int64), cast(cast(DSDPID as int64) as string), DSDANTA from {{ source('nhanes_raw', 'dsqids_2017_2020') }}
)
where a >= 1 and a < 10
