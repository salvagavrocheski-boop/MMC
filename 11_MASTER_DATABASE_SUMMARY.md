# Master Database Summary

## Създадени файлове

- `11_all_extracted_company_records.csv`
  - Raw extraction от всички прочетени Excel workbook-и.
  - 410 реда.

- `12_master_company_database_v0_deduped.csv`
  - Първа deduped версия.
  - 165 реда.
  - Забележка: съдържа шум от framework редове и не трябва да се използва като финален working sheet.

- `13_clean_extracted_company_records.csv`
  - Почистена extraction версия.
  - 324 реда.

- `14_master_company_database_v1_clean_deduped.csv`
  - Основната работна версия в момента.
  - 117 clean deduped компании.

- `15_weak_unclear_and_alias_review.csv`
  - 69 реда за cleanup/review.
  - Включва липсващи tier/package/website, alias duplicates и brand/company split случаи.

- `16_master_scoring_sheet_v1.csv`
  - 117 реда.
  - Добавя weighted scoring columns и `NextResearchAction`.

## Текущи числа във v1

| Метрика | Брой |
|---|---:|
| Общо clean компании | 117 |
| Tier A | 25 |
| Tier B | 44 |
| Tier C | 14 |
| Missing tier | 34 |
| Missing website | 26 |
| Missing decision maker | 49 |
| Missing recommended package | 34 |

## Какво значи това

Вече имаме достатъчно добра основа за работа, но не е финална.

Най-важното:

- Tier A е достатъчно малък за първи outreach batch.
- Почти половината база още няма конкретен decision maker.
- Има alias duplicates, които трябва да се слеят ръчно.
- Някои записи имат brand-level и company-level дублиране, например `Carlsberg 1664 Blanc`, `1664 Blanc`, `Пиринско`, `Carlsberg България`.

## Следваща cleanup задача

Да се създаде `17_master_company_database_v2_alias_cleaned.csv`, където:

- brand aliases се свързват към parent company;
- Tier A се запазва;
- weak/no-tier records се класифицират;
- липсващите websites се допълват;
- липсващите decision makers се маркират за research.
