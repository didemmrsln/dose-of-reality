# Dose of Reality — Overlap Deceives, Exceedance Is Real

A population-level study of U.S. dietary supplement use, 1999–2023. It asks how often adults
combine several supplements, how often the same ingredient appears in more than one product,
and how often the labelled daily dose adds up past the Tolerable Upper Intake Level (UL).

> This study describes behaviour and trends from survey data. It compares label doses with
> published limits. It is **not health advice**; it does not measure blood levels or judge any
> individual's supplement combination.

## Key findings

All figures are survey-weighted, adults aged 20 and over, from CDC NHANES.

- **Use is rising.** 60.2% of adults used a supplement in 2021–23 (52.0% in 1999–2002). A 2026
  JAMA Network Open study puts 2021–23 use at 60% (95% CI 57–63), consistent with this analysis.
- **Among vitamin or mineral users in 2021–23:** 56.9% take two or more products, 40.5% get the
  same ingredient from more than one product, and 31.7% are above the UL for at least one of five
  ingredients (vitamin D, iron, magnesium, niacin, zinc). That is about 18 of every 100 adults.
- **Overlap stayed flat; the rest rose.** Per decade: any use +3.8 points, two or more products
  +3.7, above a UL +2.5 (all p < 0.0001). Overlap changed by about +0.3 points (p = 0.66, not
  significant).
- **Overlap deceives.** In 2021–23 the share above a UL is 11.2% for single-product users,
  45.9% for multi-product users with no shared ingredient and 47.6% with a shared ingredient.
  The number of products separates the groups; shared ingredients add little on top. This is a
  descriptive comparison, not a formal test and not a causal claim.
- **Every ingredient has its own story.** Vitamin D rose from near zero to 16.5%. Iron peaked
  at 19.6% (2017–20) and is mostly a single-label dose issue. Niacin fell from 24.1% to 12.3%.
  Zinc stayed near 4% for twenty years, then reached 10.8% in 2021–23.
- **Who.** Women (34.3%) are above a UL more often than men (28.0%); adults 50+ (36–38%) more than
  adults under 50 (about 24%). Differences between ethnic groups are small (30.0–32.3%) and
  do not survive multiple-comparison correction.

Limits: label doses rather than blood levels; one serving per day assumed (checked against NCHS
daily intakes, within 0–3 points); self-reported 30-day recall; five ingredients only.

## Explore

- 📊 [Interactive research dashboard](https://didemmrsln.github.io/dose-of-reality/research_dashboard.html)
- 🎞️ [Interactive presentation](https://didemmrsln.github.io/dose-of-reality/Dose_of_Reality_Presentation_Interactive.html) · [slides (PDF)](./Dose_of_Reality_Presentation_EN.pdf)
- 📄 [Methodology report (PDF)](./Dose_of_Reality_Report_EN.pdf)
- 📓 [Analysis notebook](./notebooks/dose_of_reality.ipynb)
- 🎬 Video summary: updated version coming soon

## Data

- CDC NHANES Dietary Supplement Use files, ten survey blocks 1999–2023
  ([source](https://wwwn.cdc.gov/nchs/nhanes/search/default.aspx?Component=Dietary)):
  63,537 adults aged 20+, of whom 30,847 person-cycle rows are vitamin or mineral users.
- NHANES supplement product and ingredient reference tables (DSPI, DSII, DSBI), bridging the
  2016/2017 product-ID change.
- Age-specific ULs from NIH Office of Dietary Supplements fact sheets.

## Method

- **Warehouse:** BigQuery with a layered dbt project (`dbt/`): staging → intermediate → marts.
  See [dbt/README.md](./dbt/README.md).
- **Scope:** five ingredients chosen by two gates: above the UL for more than 5% of users in at
  least one cycle, and used by at least 30% of vitamin/mineral users in every cycle.
- **Statistics:** survey-weighted estimates and design-based tests in Python (`svy`); trends
  expressed per decade; duration-weighted combination of survey blocks; antacid products
  excluded in every cycle.
- **Definitions:** see [docs/metric_definitions.md](./docs/metric_definitions.md).

## Repository

```
dbt/           dbt project (staging, intermediate, marts, tests)
notebooks/     analysis notebook
docs/          metric definitions, notes, dashboard and presentation pages
```

## Part 2: the RAG layer

The follow-up question, whether supplements help or get in each other's way, is answered by a RAG built only on verified studies.

- Code and docs: https://github.com/didemmrsln/dose-of-reality-rag-showcase
- Project page (open Dose of Reality, then the RAG tab): https://didemarslanyenihayat.ai.studio
- Live question page: https://dose-of-reality.streamlit.app


## Part 3: Serving the answers (live chatbot)

Part 2 built a library of verified studies and a RAG system that answers only from it. Part 3 makes that system usable: a small web page where you pick a question about a supplement pair and get a sourced answer, in English or Turkish.

This is a first version. It covers four supplement pairs. Your own question is checked by code first: it needs exactly two ingredients the library knows, otherwise the answer is "out of scope". Counts ("N primary studies and M reviews reported…") are computed by code, and an optional plain-words version written by a language model is checked by a guard that falls back to the code-written answer if anything does not match.

**Limits, stated plainly.** The free hosting sleeps when idle, so the first request can take a while. Plain-words versions are capped at 30 a day across all visitors. Questions are logged temporarily, without IP address or user ID.

**Deployment and automation.** A FastAPI service in Docker (Render) and a Streamlit page (Streamlit Community Cloud). A daily job already collects candidate studies into a staging area; weekly extraction with two model judges and a monthly human audit are planned.

- Live page: https://dose-of-reality.streamlit.app
- Code and docs (synthetic demo database): https://github.com/didemmrsln/dose-of-reality-deploy-showcase
- RAG code: https://github.com/didemmrsln/dose-of-reality-rag-showcase
- Project page with the full story, video and short report: https://didemarslanyenihayat.ai.studio

A source lookup, not health advice. It checks that answers stay faithful to their sources, not whether the science itself is right.
---

Didem Arslan Yenihayat · Workintech Data Science Bootcamp capstone, 2026
