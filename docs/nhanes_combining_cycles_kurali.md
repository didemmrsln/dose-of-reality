# Not: NHANES "Combining Cycles" Agirlik Duzeltmesi

## Kural

Birden fazla NHANES cycle'ini birlestirirken, survey weight'ler toplam
sureye gore yeniden olceklenmelidir.

## Kaynak

Standart kural (esit 2 yillik cycle'lar icin):
"The standard rule is to divide the original two-year sample weight by
the number of cycles being combined."
https://ehsanx.github.io/EpiMethods/surveydata0.html

Ozel durum (2017-2020 "pre-pandemic", 3.2 yil):
"To combine 2015-2016 (2 years) and 2017-March 2020 (3.2 years), the new
weight (MEC52Y) would be calculated as: MEC52Y = (2 / 5.2) * WTMEC2YR..."
https://ehsanx.github.io/EpiMethods/surveydata0.html

Resmi CDC NHANES Tutorials (Weighting Module):
https://wwwn.cdc.gov/nchs/nhanes/tutorials/weighting.aspx

## Uygulanan Formul

combined_weight = (cycle_suresi / toplam_sure) * cycle_kendi_2yillik_agirligi

| Cycle | Sure (yil) |
|---|---|
| 2011-2012 | 2.0 |
| 2013-2014 | 2.0 |
| 2015-2016 | 2.0 |
| 2017-2020 | 3.2 |
| 2021-2023 | 2.0 |
| Toplam | 11.2 |

Uygulama: int_demo_all_cycles.sql (combined_interview_weight,
combined_exam_weight sutunlari).

## Onemli Not

combined_* agirliklari sadece "tum 2011-2023'u tek bir kesit gibi
ozetlemek" icin kullanilir. Trend analizinde (cycle'lar arasi
karsilastirma), her cycle'in KENDI orijinal agirligi kullanilmalidir.

## 2021-2023 Supplement Verisi: Farkli Agirlik ve Payda (DUZELTME)

1999-2020 cycle'larinda supplement sorulari hane mulakatinin parcasiydi, bu
yuzden `WTINT2YR` ve tum mulakat katilimcilari dogru paydaydi. 2021-2023'te
(CDC Data Brief 561) 30 gunluk supplement verisi COVID nedeniyle MEC sonrasi
**telefon diyet mulakatinda** toplandi. Sonuclar:

- Agirlik: **Dietary Day 1 agirligi (`WTDRD1`)** - telefon yanitsizligini ve
  haftanin gununu duzeltir. `WTINT2YR` kullanilmaz.
- Payda: DSQTOT_L'de DSDCOUNT dolu olanlar (n=6.754; CDC ile ayni). DSQTOT_L'de 8.860
  satir var ama 2.106'sinda DSDCOUNT bos = supplement verisi yok. Telefon mulakatini
  tamamlamayanlarin supplement verisi YOKTUR.
  Bunlar "kullanmiyor" degil "veri yok"tur ve kullanim oraninin paydasindan
  cikarilir.
- Uygulama: `int_demo_all_cycles.supplement_weight` ve `has_supplement_data`.
  Eski cycle'larda `supplement_weight = interview_weight`, `has_supplement_data = true`.
- Eski (hatali) hesap: 4.017 / 11.933 = %33,7 (agirlikli %34,3). CDC'nin
  yetiskin (>=20 yas) tahmini %60,2. Karsilastirma icin
  `mart_usage_trend_weighted.kullanim_yuzdesi_agirlikli_20plus`.
