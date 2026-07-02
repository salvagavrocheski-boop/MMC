# Claude Prompts And Research Briefs

## Master prompt rule

Не казваме на Claude "направи списък".

Казваме:

> Build a commercial intelligence asset that a real sales team can use tomorrow.

## Prompt: Consolidate and dedupe all companies

Use all uploaded Folk Fusion / Music Media Cluster spreadsheets and reports.

Create one master company database.

Do not create new methodology.

Preserve the existing ICP logic, scoring logic, package logic and commercial reasoning.

Tasks:

1. Extract every company from every file.
2. Remove duplicates.
3. Keep alternative names in a separate alias field.
4. Mark source file and source sheet.
5. Classify by ICP.
6. Score using the existing weighted scoring model.
7. Assign Tier A/B/C/Excluded.
8. Identify missing fields.
9. Identify weak prospects.
10. Produce a final table ready for contact enrichment.

Do not invent contact details.

## Prompt: Build Volume 2 FMCG/D2C Intelligence Report

Build Volume 2 of the Music Media Cluster Commercial Intelligence Library.

Topic: Fast Growing FMCG & D2C Brands.

Find companies that have high probability of buying:

- Brand Zone;
- Trade Partner;
- Official Partner;
- future TV/MMC services.

Prioritize companies with:

- sampling need;
- product demonstration need;
- retail expansion;
- new product launch;
- founder-led growth;
- active social media;
- regional expansion;
- TV potential.

For every company include:

- Company
- Website
- Location
- Products
- ICP type
- Growth signals
- Why now
- Marketing problem
- Recommended package
- Alternative package
- Discovery angle
- Likely decision maker
- Objections
- Score
- Tier
- Next best action
- Sources

Quality rule:

If a salesperson would not be excited to call the company, replace it.

## Prompt: Contact enrichment

For the provided Tier A company list, find contact data only from reliable public sources.

Do not invent emails, phones or LinkedIn profiles.

For each company return:

- company;
- website;
- decision maker name;
- exact title;
- LinkedIn profile URL if verified;
- company phone;
- public email/contact form;
- source URL;
- confidence;
- recommended outreach channel;
- next best action.

If a contact cannot be verified, write `Missing - needs manual research`.

