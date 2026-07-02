# Festival Sponsorship Coverage Status

Дата: 2026-06-29

## Кратък отговор

Не, в момента НЕ разполагаме с пълен списък на всички фестивали в България, особено всички музикални фестивали, с всички техни спонсори, партньори, пакети и реално участие.

Имаме добра начална база, но тя е непълна.

## Какво имаме вече

От `Folk_Fusion_Prospect_Database.xlsx` са извадени:

| База | Файл | Брой редове |
|---|---|---:|
| Existing festival/event database | `19_existing_festival_event_database.csv` | 30 |
| Existing sponsor/partner database | `20_existing_festival_sponsor_partner_database.csv` | 50 |
| Festival-based prospect database | `21_existing_festival_based_prospect_database.csv` | 40 |

От master company database:

| Метрика | Брой |
|---|---:|
| Clean deduped компании | 117 |
| Tier A | 25 |
| Tier B | 44 |
| Tier C | 14 |
| Missing tier | 34 |
| Missing decision maker | 49 |
| Missing website | 26 |

## Какво НЕ имаме още

1. Нямаме 200+ валидирани контакта.
2. Нямаме пълно покритие на всички музикални фестивали.
3. Нямаме всички sponsors/partners по години за всеки фестивал.
4. Нямаме винаги ясно `как точно е участвал` партньорът:
   - лого;
   - бар/щанд;
   - sampling;
   - product exclusivity;
   - сцена;
   - зона;
   - payment partner;
   - hotel partner;
   - media partner;
   - food partner;
   - trade partner;
   - official partner.
5. Нямаме достатъчно публично потвърдени decision makers.
6. Нямаме contacts database с 200+ души, разпределени по tier.

## Какво трябва да направим

### Workstream A - Festival universe

Да създадем пълна карта на фестивалите:

- музикални фестивали;
- фолклорни фестивали;
- градски/културни фестивали;
- food & drink фестивали;
- wine/beer фестивали;
- youth/family фестивали;
- regional festivals;
- TV/media-relevant events.

### Workstream B - Sponsor intelligence

За всеки фестивал:

- sponsors;
- partners;
- media partners;
- food/beverage partners;
- payment partners;
- hotel partners;
- activation zones;
- trade booths;
- package-like participation;
- source URL;
- confidence.

### Workstream C - Prospect conversion

Всеки sponsor/partner се превръща в prospect row:

- company;
- category;
- historical festival participation;
- package analog;
- why they may buy Folk Fusion;
- recommended package;
- tier;
- decision maker;
- contact channel.

### Workstream D - 200+ contacts

Целта трябва да бъде:

- 200+ contacts;
- поне 75 Tier A/B contacts;
- поне 30 verified named decision makers;
- останалите могат да бъдат company routing contacts/contact forms, докато се валидират named DMs.

## Първи външни източници за разширяване

Използвани/маркирани за research:

- Festivali.eu - общ каталог с фестивали в България.
- Fest-bg.com - festival calendar, включително музикални събития.
- Music Festival Wizard - Bulgaria music festival guide.
- Licata.bg - големи концерти и фестивали в България 2024.
- A to JazZ official partners page.
- Bansko Jazz Fest official sponsors/partners pages.
- Midalidare Rock official partners/contact page.
- Sofia Summer Fest official site.
- SoAlive official site.
- European Association of Folklore Festivals.

## Следваща конкретна задача

Да се попълни `23_music_festival_research_queue.csv`, после фестивал по фестивал да се прави sponsor/partner extraction.

