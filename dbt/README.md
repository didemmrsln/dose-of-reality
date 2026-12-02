# dbt project — Dose of Reality

BigQuery project `dose-of-reality-506713`. Raw NHANES tables live in dataset `nhanes_raw`.

## Lineage

```
nhanes_raw ──► staging (stg_*)            column cleanup per survey block, antacid keys,
                                          age-specific UL table, vitamin A carotene share
          └──► intermediate (int_*)       one row per person-product-ingredient across ten blocks
                                          (adults only, antacids removed in every cycle,
                                          units converted, UL joined by age)
          └──► marts                      person_ingredient_flags, mart_person_level (analysis table),
                                          headline / trend / dashboard marts
```

## Key models

| Model | Grain | Purpose |
|---|---|---|
| `int_demo_all_cycles` | person | Demographics, weights; adults only (`var min_age`, default 20) |
| `int_dsqids_all_cycles` | person-product | Product rows; antacids excluded in every cycle |
| `int_ingredients_with_ul_all_cycles` | person-product-ingredient | Quantity in mcg joined to the age-specific UL |
| `person_ingredient_flags` | person-ingredient | `has_overlap`, `exceeds_ul`, `is_study_ingredient` |
| `mart_person_level` | person | `any_overlap`, `any_exceeds` (five ingredients); input of the notebook statistics |
| `mart_headline_person_level` | block | Headline shares; checked by `tests/assert_headline_2021_23.sql` |

## Run

```bash
cd dbt
dbt run
dbt test
```

`dbt test` includes a check that the 2021–23 headline shares stay at 40.5% overlap and 31.7% above a UL,
and that no one under 20 reaches the analysis table.

## Notes

- Metric definitions: [`../docs/metric_definitions.md`](../docs/metric_definitions.md).
- 2021–23 supplement data come from the phone dietary interview, so people without it are
  excluded from the denominator (`has_supplement_data`) and the weight is WTDRD1.
