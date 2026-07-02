# Current Status And Next Build Plan

Дата: 2026-06-29

## Имаме ли пълен списък с всички фестивали?

Не.

Имаме:

- 30 фестивала/събития от стария database.
- 50 festival research targets в `23_music_festival_research_queue.csv`.
- 5 фестивала със започнато ново sponsor extraction:
  - Midalidare Rock;
  - SPICE Music Festival;
  - A to JazZ;
  - Bansko Jazz Fest;
  - SoAlive.

## Имаме ли кой е бил sponsor/partner и какво е правил?

Частично.

Имаме:

- 50 sponsor/partner реда от стария файл.
- 72 нови structured sponsor/partner реда в `26_structured_festival_sponsor_partner_intelligence_v1.csv`.
- Всеки нов ред има:
  - festival;
  - year;
  - company;
  - category;
  - observed participation;
  - package analog for Folk Fusion;
  - source URL;
  - confidence;
  - prospect relevance.

Общо текущо sponsor/partner покритие:

- 122 реда, ако комбинираме старите 50 и новите 72.

## Имаме ли над 200 контакта?

Не.

Имаме:

- 327 contact targets в `27_contact_targets_for_200_contact_build.csv`.
- 8 verified routing contacts в `28_verified_contact_database_v0.csv`.
- 0-няколко named contacts, които са само hypotheses от Excel и още не са публично валидирани.

Остават:

- минимум 192 контакта за валидиране, ако целта е 200 verified contact rows.

## Какво започнах да правя

1. Извадих старите festival/event rows.
2. Извадих старите sponsor/partner rows.
3. Направих research queue с 50 фестивала.
4. Извадих 72 нови sponsor/partner rows от официални страници.
5. Направих contact target queue с 327 slots.
6. Направих verified contact database v0 с 8 routing contacts.

## Следващите 10 конкретни задачи

1. Да се извлече Hills of Rock partners/sponsors от official site.
2. Да се извлече SPICE partner page докрай и да се класифицират всички linked partners.
3. Да се извлече A to JazZ partner page докрай.
4. Да се извлече Bansko Jazz sponsors/partners/media/hotels pages докрай.
5. Да се извлече Sofia Summer Fest sponsors/partners.
6. Да се извлече SoAlive partnerships page.
7. Да се merge-нат старите 50 sponsor rows + новите 72 rows в един master sponsor intelligence CSV.
8. Да се започне contact enrichment за Tier A company list.
9. Да се започне organizer contact enrichment за топ 20 фестивала.
10. Да се достигнат първите 50 verified contacts преди да гоним 200.

