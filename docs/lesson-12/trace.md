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
| 6. Import accounts | done | Job 750fj00000ya0oZ: Upsert on Northstar_Account_ID__c, 50 processed, 0 failed, 21 seconds. Sat queued about a minute first. Screenshot: screenshots/import-accounts-job.png |
| 7. Import contacts | done | Redone in 6 passes (sf_contacts_pass1-6.csv), 0 failed on every Account and Contact job. Contacts updated in place: count stayed 206. Last job: 750fj00000ya4qZ, 12 processed, 0 failed (screenshots/import-contacts-pass6-job.png) | Contact job 750fj00000yaRX0: Upsert on Northstar_Person_ID__c, 206 processed, 0 failed. Side account job 750fj00000yZilB: 206 processed, 204 failed (see What broke). Accounts still 50. |
| 8. Re-import test | done | Run 1 matched all 3 (Created=false) but updated nothing ("Update existing Account information" unchecked). Run 2 with the box checked: Beacon Labs Employees 15,035 to 16,035 |

## Acceptance tests
| # | Test | Expected | Result |
|---|---|---|---|
| T1 | Account count | 50 | Pass: 50 |
| T2 | Contact count | 206 | Pass: 206, also after the 6-pass re-import (upsert updated, didn't duplicate) |
| T3 | Every account has Northstar Account ID, every contact has Northstar Person ID | 0 blanks | Pass (self-checked: list views sorted both ways, no blanks) |
| T4 | Contacts linked to an account | 206 of 206 | Pass: no blank Account Name sorting either way |
| T5 | PER-0001 Maya Ito is on Beacon Labs (ACC-0001) | yes | Pass. Beacon Labs shows 4 contacts |
| T6 | Update test | 0 created, 3 updated, still 50 accounts, ACC-0001 has 16,035 employees | Pass on run 2: matched on external ID (Created=false), Beacon Labs now 16,035 |
| T7 | Uniqueness: try to save a 2nd account with ACC-0001 | blocked as duplicate value | Pass (self-checked: acc-0001 in lowercase refused as duplicate; test record cancelled) |
| T8 | Explain check, no notes | external ID vs record ID vs unique; why match on ID not name | Pass with corrections (Q3 and Q4 on second try; see below) |

## What broke and the fix
- **Contact import's account job: 204 of 206 rows failed.** In an Accounts and Contacts import, the wizard also upserts the account columns, one account row per contact row. The request file (screenshots/import-contacts-account-job-request.png) shows ACC-0001 sent 4 times, ACC-0002 5 times and so on. The error text wasn't captured; the likely cause is that Salesforce rejects an upsert batch that names the same external ID more than once. Impact: none on data. The 50 accounts already existed, the account count stayed 50, and the Contact job itself passed 206 of 206. - **Result: contacts came in with no account.** The wizard links a contact through the account part of the same row, so when that row's account upsert failed, the contact was created unlinked. Fix: prepare_import.py now writes sf_contacts_pass1-6.csv, each account at most once per file (no account has more than 6 contacts). Re-importing matches on Northstar Person ID, so it updates the 206 existing contacts and the count must stay 206.
- **Update test changed nothing.** First run of sf_accounts_update_test.csv: 3 processed, 0 failed, result Success=true, Created=false (matched on Northstar Account ID, no new records), and the request did send NumberOfEmployees=16035. Beacon Labs still showed 15,035 after a reload. Cause: in the Accounts and Contacts import, the wizard's **"Update existing Account information"** checkbox was left unchecked. Unchecked, the wizard matches existing accounts but doesn't change any of their fields. Fix: re-run with that box checked. Lesson: "Success" in a result file means the row was accepted, not that the field changed. Verify the value on the record.
- Lesson: load parents first in their own pass, then load children that only reference the parent's external ID instead of re-upserting the parent on every row. With Data Loader or the API, a contact row can point at Account.Northstar_Account_ID__c without touching the account.

## How this scales in a real business (interview answer)
The 6-pass split is a workaround for one tool: the wizard re-upserts the parent account on every contact row, and a batch can't name the same external ID twice. Real teams don't load this way:
- **Bulk loads** (Data Loader, Bulk API, integration tools): two passes. Upsert accounts on Northstar_Account_ID__c, then upsert contacts on Northstar_Person_ID__c with a column `Account.Northstar_Account_ID__c` that references the parent by external ID without touching it. Two passes no matter how many contacts per account.
- **Real-time** (n8n, form handlers): upsert one record at a time through the API on the external ID, setting Account by its external ID. Built in the flagship projects.
Either way, the external ID fields built in this lesson are what make it safe to re-run.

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

**Step 9 explain check (T8)**
1. IDs. Mine: "Unique field: there can only be one value in the system. External ID: the unique ID that tracks an account or contact in Salesforce and outside of it. Salesforce record ID: the unique ID assigned to records in Salesforce." Fix: an external ID is another system's ID stored in a field marked External ID so imports can match on it; Unique is a separate rule (no two records share the value) and doesn't have to be an ID. Northstar Account ID has both.
2. Why match on Northstar IDs. Mine: "Names and emails are not unique but the Northstar ID is." Fix: in this data they are unique; the real reason is that names and emails change, and the ID never does.
3. Signals and events (second try). Mine: "They will live in Salesforce under their own table. Inbound events point to an event ID linked to a meeting ID linked to an account ID. Or the emails are matched to existing contacts, and that is matched to an account. If one does not exist we create the contact and then match or create the account." Fixes: in this program they land in SQL (Supabase) first, Lessons 13-14; custom objects in Salesforce are an option later. Signals carry account_id directly. Inbound events carry only a raw email: normalize it, match a contact by email, or match the domain through account_domains (aliases included) to the account. The event, meeting, opportunity chain is the funnel, not how an event finds its account. A new person at a known account gets a contact; a domain with no account goes to a review queue or lead, never auto-creates an account (Lesson 11 policy).
4. "Success but nothing changed" (second try). Mine: "The upload was successful but the box allowing Salesforce to update account information was not checked. So it successfully upserted but did not change account info." Correct. Success plus Created=false means the row matched an existing record; the unchecked "Update existing Account information" box meant no fields were written. Check the value on the record, not just the result file.
