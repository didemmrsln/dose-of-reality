{{ config(materialized='view') }}

-- Age-specific Tolerable Upper Intake Levels (NIH Office of Dietary Supplements fact sheets).
-- Age bands are [age_min, age_max) in years.
-- Six ingredients carry verified, age-specific values (vitamin A is checked but out of scope;
-- the study ingredients are vitamin D, iron, magnesium, niacin, zinc).
-- Other ingredients keep the earlier single-value entries from the raw reference table and
-- are NOT used in any exceedance result.
-- Vitamin D: current FNB value (100 mcg from age 9). The older 50 mcg is out of date.

with verified as (
    select * from unnest([
        struct('VITAMIN D' as ingredient_name, 1 as age_min, 4 as age_max, 63.0 as ul_value, 'mcg' as unit),
        ('VITAMIN D', 4, 9, 75.0, 'mcg'), ('VITAMIN D', 9, 200, 100.0, 'mcg'),
        ('IRON', 1, 14, 40.0, 'mg'), ('IRON', 14, 200, 45.0, 'mg'),
        ('ZINC', 1, 4, 7.0, 'mg'), ('ZINC', 4, 9, 12.0, 'mg'), ('ZINC', 9, 14, 23.0, 'mg'),
        ('ZINC', 14, 19, 34.0, 'mg'), ('ZINC', 19, 200, 40.0, 'mg'),
        ('MAGNESIUM', 1, 4, 65.0, 'mg'), ('MAGNESIUM', 4, 9, 110.0, 'mg'), ('MAGNESIUM', 9, 200, 350.0, 'mg'),
        ('NIACIN', 1, 4, 10.0, 'mg'), ('NIACIN', 4, 9, 15.0, 'mg'), ('NIACIN', 9, 14, 20.0, 'mg'),
        ('NIACIN', 14, 19, 30.0, 'mg'), ('NIACIN', 19, 200, 35.0, 'mg'),
        ('VITAMIN A', 1, 4, 600.0, 'mcg'), ('VITAMIN A', 4, 9, 900.0, 'mcg'), ('VITAMIN A', 9, 14, 1700.0, 'mcg'),
        ('VITAMIN A', 14, 19, 2800.0, 'mcg'), ('VITAMIN A', 19, 200, 3000.0, 'mcg')
    ])
)

select
    c.ingredient_name, c.age_min, c.age_max, c.ul_value, c.unit,
    case c.ingredient_name
        when 'MAGNESIUM' then 'Supplement/medication sources only (food excluded)'
        when 'NIACIN' then 'Supplemental niacin only (nicotinic acid + nicotinamide)'
        when 'VITAMIN A' then 'Preformed vitamin A (retinol/esters); beta-carotene share removed upstream'
        else 'Total intake per source'
    end as scope_note,
    case c.ingredient_name
        when 'VITAMIN D' then 'NIH ODS Vitamin D fact sheet (FNB)'
        when 'IRON' then 'NIH ODS Iron fact sheet (IOM 2001)'
        when 'ZINC' then 'NIH ODS Zinc fact sheet (IOM 2001)'
        when 'MAGNESIUM' then 'NIH ODS Magnesium fact sheet (IOM 1997)'
        when 'NIACIN' then 'NIH ODS Niacin fact sheet (IOM 1998)'
        when 'VITAMIN A' then 'NIH ODS Vitamin A fact sheet (IOM 2001)'
    end as source,
    true as age_specific
from verified c

union all

select
    upper(ingredient), 0, 200, ul_value, unit, scope_note,
    concat('Earlier single-value entry, not age-specific: ', source),
    false
from {{ source('nhanes_raw', 'ul_reference') }}
where upper(ingredient) not in ('VITAMIN D', 'IRON', 'ZINC', 'MAGNESIUM', 'NIACIN', 'VITAMIN A')
