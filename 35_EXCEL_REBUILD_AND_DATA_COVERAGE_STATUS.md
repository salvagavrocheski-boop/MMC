# Excel Rebuild And Data Coverage Status

Дата: 2026-06-29

## Какво беше проблемът

Старите Excel файлове бяха неудобни за работа:

- смесени структури;
- шумни framework редове в таблиците;
- encoding/визуализация проблеми;
- липса на единен master workbook;
- липса на ясно отделени sheets за prospects, festivals, sponsors, contacts, scoring и status.

## Какво е пренаправено

Създадени са нови readable Excel workbook-и:

| Файл | Sheets | Предназначение |
|---|---:|---|
| `31_MMC_Folk_Fusion_MASTER_READABLE.xlsx` | 10 | Главен workbook с status, prospects, sponsors, festivals, contacts, scoring |
| `32_Prospects_and_Tiers_READABLE.xlsx` | 6 | Prospects, Tier A/B/C, scoring, review queue |
| `33_Festival_Sponsor_Intelligence_READABLE.xlsx` | 7 | Festival/event database, old sponsors, new structured sponsors, research queue |
| `34_Contacts_200_Target_READABLE.xlsx` | 5 | Contact targets, verified contacts, Tier A companies, high-relevance sponsors |

## Какво имаме като данни

| Категория | Текущо имаме | Достатъчно ли е? |
|---|---:|---|
| Clean prospects | 117 | Частично |
| Tier A prospects | 25 | Да, за първи batch |
| Tier B prospects | 44 | Да, за втори batch |
| Tier C prospects | 14 | Да, за nurture |
| Existing festival/event rows | 30 | Не е пълно |
| Festival research queue | 50 | Добра начална карта |
| Old sponsor/partner rows | 50 | Частично |
| New structured sponsor rows | 72 | Частично, но по-качествено |
| Merged sponsor intelligence rows | 122 | Частично |
| Contact target slots | 327 | Да, като план |
| Verified contacts | 8 | Не |

## Имаме ли всички фестивали за последните 18 месеца?

Не.

Имаме начална festival universe база и research queue, но не е exhaustively complete за последните 18 месеца.

За да кажем "всички", трябва да довършим:

- official festival calendars;
- music festival directories;
- municipal event calendars;
- official partner pages;
- social media sponsor announcements;
- archived 2025/2026 pages;
- press releases.

## Имаме ли всички sponsors/partners и какво точно са правили?

Частично.

За 5 фестивала вече имаме structured sponsor extraction:

- Midalidare Rock;
- SPICE Music Festival;
- A to JazZ;
- Bansko Jazz Fest;
- SoAlive.

За тях вече има package analogs като:

- Media Partner;
- Official Beverage Partner;
- Official Spirits Partner;
- Hotel Partner;
- Official Banking Partner;
- Payment Partner;
- Telecom / Experience Zone;
- Technology Partner;
- Beauty / Brand Zone;
- Sustainability Partner;
- Trade Partner.

Но не е готово за всички фестивали.

## Имаме ли 200+ контакта?

Не.

Имаме:

- 327 contact targets;
- 8 verified routing contacts.

Целта остава:

- 200 verified contact rows;
- поне 40 named Tier A decision makers;
- поне 75 Tier A/B useful contacts;
- organizer contacts за топ фестивалите.

## Следващо действие

1. Продължаваме festival sponsor extraction за:
   - Hills of Rock;
   - Sofia Summer Fest;
   - SPICE full partner classification;
   - A to JazZ full partner classification;
   - Bansko Jazz full sponsor/media/hotel classification;
   - SoAlive partner page.

2. Паралелно започваме contact enrichment:
   - Tier A companies first;
   - festival organizers second;
   - high-relevance sponsor companies third.

