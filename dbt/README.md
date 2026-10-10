# dbt project: NHANES dietary supplement analysis

Models for the *Dose of Reality* analysis (NHANES 1999–2023, BigQuery project
`dose-of-reality-506713`, location EU). Raw tables live in `nhanes_raw`; every model below is built into
`nhanes_dbt`.

## Layers

| Layer | Models | Purpose |
|---|---|---|
| `staging/` | `stg_demo_*`, `stg_dsqids_*`, `stg_dsqtot_*`, `stg_dspi`, `stg_dsii`, `stg_dsbi`, `stg_ul_reference` | One view per raw NHANES file, columns renamed and decoded |
| `intermediate/` | `int_demo_all_cycles`, `int_dsqids_all_cycles`, `int_supplement_ingredients*`, `int_ingredients_normalized*`, `int_ingredients_with_ul*` | Union of the 10 cycle blocks, product-ID crosswalk, unit standardisation, UL join |
| `marts/` | `mart_usage_trend*`, `mart_ingredient_overlap*`, `mart_ul_comparison*`, `mart_ul_source_breakdown_trend`, `mart_dashboard_usage`, `mart_dashboard_ingredient` | Analysis-ready tables (12 tables, 45 views in total) |

## Weights and denominators (important)

`int_demo_all_cycles` exposes two columns that every usage / overlap / exceedance model relies on:

- `supplement_weight` — 1999–2020: `WTINT2YR` (`WTINT4YR` for 1999–2002); 2021–2023: `WTDRD1` (Dietary Day 1).
- `has_supplement_data` — 1999–2020: always `true`; 2021–2023: `DSDCOUNT` is populated in `DSQTOT_L`
  (6,754 of 11,933 participants). Usage rates use only people with `has_supplement_data`.

Why: in 2021–2023 the 30-day supplement data was collected in a telephone dietary interview, not in the
household interview. See [`../docs/nhanes_combining_cycles_kurali.md`](../docs/nhanes_combining_cycles_kurali.md).

`int_dsqids_all_cycles` also drops antacid records for 2021–2023 (`DSDANTA` ≥ 1); supplement records carry the
SAS zero (5.4e-79) in that column, so the filter is `coalesce(antacid_flag, 0) < 1`.

## Running

Profile name `dose_of_reality` (BigQuery, `oauth`, dataset `nhanes_dbt`). From the `dbt/` folder:

```bash
dbt debug
dbt run
```

Expected result: `PASS=57` (12 table models, 45 views). Sanity check after a run:

```sql
select countif(has_supplement_data) from `nhanes_dbt.int_demo_all_cycles` where cycle = '2021-2023'; -- 6754
select kullanim_yuzdesi_agirlikli_20plus from `nhanes_dbt.mart_usage_trend_weighted` where cycle = '2021-2023'; -- 60.2
```

Table and column names inside the marts are partly Turkish (`kullanim_yuzdesi`, `cakisma_yuzdesi`, ...);
they are kept for compatibility with existing notebooks and dashboard sources.
