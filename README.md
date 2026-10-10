# Dose of Reality — Overlap Deceives, Exceedance Is Real

Data analysis of U.S. dietary supplement use: does taking multiple
supplements that share the same nutrient push people past the
official safe upper limit — and does that risk differ by gender, age,
or ethnicity, or shift under the pressure of a pandemic?

**Metrics:** Overlap = taking the same ingredient from >1 product in the
past 30 days. Exceedance = total intake of an ingredient exceeding its
official Tolerable Upper Intake Level (UL).

## Data

- NHANES Dietary Supplement Use Data (CDC, public domain) — 46,102
  person-cycle observations across 10 survey cycles, 1999–2023
  ([source](https://wwwn.cdc.gov/nchs/nhanes/search/default.aspx?Component=Dietary))
- NHANES Supplement Product/Ingredient Reference Tables (DSPI/DSII/DSBI)
  — cross-cycle product-to-ingredient mapping, bridging a 2016/2017
  product-ID system change
- IOM/NAS Dietary Reference Intakes — official UL values for 6
  ingredients (Vitamin D, Iron, Magnesium, Niacin, Zinc, Vitamin A)

## Method

- **Warehouse:** BigQuery, layered dbt architecture (staging →
  intermediate → marts), 10 survey cycles combined per NHANES's
  official cycle-combining and duration-weighting rules
- **Analysis:** Python (pandas) in Colab
- **Statistics:** design-based survey statistics (`svy` package) — t-tests,
  Kruskal-Wallis rank tests, one-sample proportion test — accounting
  for NHANES's complex stratified/clustered sampling design
- **Counterfactual Modeling:** pre-pandemic trend (1999–2020) projected
  forward to quantify the pandemic's actual deviation from expected
  usage, rather than forecasting an inherently atypical period directly

## Key Findings

- About 64% of UL exceedance cases stem from ingredient overlap rather
  than single-product dosage (t=21.54, p<0.0001)
- The gender gap in overlap and exceedance has held structurally
  stable for 24 years and survives official survey weighting
  (t=−14.02, p<0.0001)
- Age is the strongest demographic factor — risk rises monotonically
  with age (F=586.52, p<0.0001)
- The Non-Hispanic Black exceedance rate edged ahead of Non-Hispanic
  White in 2021–2023 (13.8% vs 13.3%), reversing a hierarchy that had
  held for most of the period — a small gap, worth monitoring
- Overall supplement use in 2021–2023 is 54.0% (60.2% among adults 20+,
  matching CDC/JAMA Network Open), only 1.2 points below the
  pre-2021 trend projection. An earlier version of this analysis showed
  a 20.9-point collapse; that was a denominator and weighting error, found
  and fixed (see below). Overlap and exceedance for zinc and vitamin D
  nonetheless rose faster than trend

## Correction: the 2021–2023 usage rate

An earlier version reported 34.3% supplement use in 2021–2023 and a
20.9-point pandemic "collapse". Cross-checking against CDC Data Brief 561
and JAMA Network Open (60.2% among adults) exposed a pipeline error:

- **Denominator.** In 1999–2020 the supplement questions were part of the
  in-home interview. In 2021–2023 they were asked in a telephone dietary
  interview, so only 6,754 of 11,933 participants have supplement data. The
  rest were counted as non-users.
- **Weight.** CDC specifies the Dietary Day 1 weight (`WTDRD1`) for this
  cycle, not the interview weight.
- **Antacids.** `DSQIDS_L` also records antacids; they are now excluded.

| 2021–2023 | Before | After |
|---|---|---|
| People in the usage denominator | 11,933 | 6,754 |
| Supplement users | 4,017 | 3,762 |
| Weighted usage, all ages | 34.3% | 54.0% |
| Weighted usage, adults 20+ | — | 60.2% (CDC: 60.2%) |
| Pandemic gap vs pre-2021 trend | −20.9 pts | −1.2 pts |

Details: [`docs/nhanes_combining_cycles_kurali.md`](./docs/nhanes_combining_cycles_kurali.md).

## Full Write-Up

Full methodology, limitations, and statistical detail are in the
accompanying report and presentation:

- 📊 [Interactive Dashboard](#) — Looker Studio *(coming soon)*
- 📄 [Report (PDF)](./Dose_of_Reality_Report_EN.pdf)
- 🎞️ [Presentation (PDF)](./Dose_of_Reality_Presentation_EN.pdf)
- 🎬 [Video Summary](https://drive.google.com/file/d/1Q9-42b-Aue8TZS1yXjlc7bWH6I7K32kV/view?usp=share_link) — narrative overview
- 📓 [Analysis Notebook](./notebooks/dose_of_reality.ipynb)

---

Workintech Data Science & Analytics Bootcamp — Capstone Project, 2026
Didem Arslan
