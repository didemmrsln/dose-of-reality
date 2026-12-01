-- Fails if any child or adolescent leaked into the analysis table.
select * from {{ ref('mart_person_level') }} where age_years < 20
