# Lesson 12 trace: Salesforce setup and seed import

Program v12.3, Module 3. Synthetic data, Salesforce Developer Edition (sandbox-tested).

## Org
- Org created: 2026-12-10 (Developer Edition with Agentforce and Data Cloud)
- My Domain: orgfarm-b329e5c6a0-dev-ed.develop.my.salesforce.com
- Expires after 45 days without a login, so log in at least monthly

## Build log
| Step | Status | Notes |
|---|---|---|
| 1. Developer Edition org | done | Developer Edition, logged in |
| 2. Object Manager tour | done | Fields & Relationships, Page Layouts, Record Types on Account and Contact |
| 3. Account fields and picklist values | done | 6 custom fields; Northstar Account ID is Text(20) External ID, Unique case-insensitive. Industry values Financial Services, Life Sciences, Consumer Goods added. Screenshots in screenshots/account-fields-*.png |
| 4. Contact fields | done | Northstar Person ID is Text(20) External ID, Unique case-insensitive; Persona and Consent Status picklists. Screenshots in screenshots/contact-fields-*.png |
| 5. Prepare import files | done | prepare_import.py wrote 50 accounts, 206 contacts, 3 update-test rows |
| 6. Import accounts | | |
| 7. Import contacts | | |
| 8. Re-import test | | |

## Acceptance tests
| # | Test | Expected | Result |
|---|---|---|---|
| T1 | Account count | 50 | |
| T2 | Contact count | 206 | |
| T3 | Every account has Northstar Account ID, every contact has Northstar Person ID | 0 blanks | |
| T4 | Contacts linked to an account | 206 of 206 | |
| T5 | PER-0001 Maya Ito is on Beacon Labs (ACC-0001) | yes | |
| T6 | Update test | 0 created, 3 updated, still 50 accounts, ACC-0001 has 16,035 employees | |
| T7 | Uniqueness: try to save a 2nd account with ACC-0001 | blocked as duplicate value | |
| T8 | Explain check, no notes | external ID vs record ID vs unique; why match on ID not name | |

## What broke and the fix
(filled in as we go)

## Explain answers
**Step 2 checkpoint** (first try: didn't know either; passed on the re-check)
- Record types: "I would change the settings in record types so that customer and partner accounts show differently." Model: one record type per kind of account, each with its own page layout and picklist values. Same object, different behavior.
- Lookup vs text: "It wouldn't be able to properly match the contact to the correct account." Model: a lookup stores the account's record ID, so renames flow through, typos can't link to nothing, and reports can join. A text copy goes stale on rename and links to nothing. It's the Lesson 11 foreign key.

**Step 3 checkpoint: why Canonical Domain is Unique but not External ID**
- Mine: "Companies can rebrand their name format, but the external ID will still be the same if that happens."
- Model: the domain is an attribute that can change (rebrand, acquisition) and one company can have several domains, so it's a poor permanent key. Northstar Account ID never changes, so imports match on it. Unique still stops two accounts from claiming the same canonical domain, which protects inbound matching.

**Step 4 checkpoint: why not match contacts on Email**
- Mine: "Because people can change their email alias but stay at the same company."
- Model: email is an attribute, not an identity. It changes at the same company (name change, domain rebrand), arrives in different capitalization (7 variants in the Lesson 11 inbound data), can be mistyped, and can be a shared inbox. Email is how inbound gets matched to a person; the Northstar Person ID is what imports and syncs match on.
