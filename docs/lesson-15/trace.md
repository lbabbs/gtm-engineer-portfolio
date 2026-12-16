# Lesson 15 trace: Source of truth and Flow

Program v12.3, Module 3. Synthetic data, seed 11. Salesforce Developer Edition org, hosted n8n.

Evidence required: field ownership one-pager, a working Flow, and a re-import that creates no duplicate accounts.
- Ownership contract: [ownership-contract.md](ownership-contract.md)
- Workflow and test file: [labs/salesforce-sync](../../labs/salesforce-sync/)
- Screenshots: `screenshots/`

## Build log
| Step | Status | Notes |
|---|---|---|
| 1. Source of truth, explained | Done | Q1 pass with a fix, Q2 pass, Q3 pass on retry (lookups store the record ID, not the name) |
| 2. Ownership contract | Done, Size Band Why pending | Three drafts. Fixed: Employees to Always, Type to Never, Region to Always (company data, matches its Why), Name Why no longer creates a new account on rename, conflict rule and never-does lines added, process step moved to change process. Claude fixed typos, swapped Industry columns and one owner name per system. Agreed rules match the expected results: Employees Always, Owner/SDR create only, Size Band and Type never written |
| 3. Flow: Size Band from Employees | Done | Before-save (Fast Field Updates) record-triggered Flow on Account, created or updated, entry formula `OR(ISNEW(), ISCHANGED({!$Record.NumberOfEmployees}))`. Decision Is Enterprise? (Employees >= 2000) to Assignment Size Band = Enterprise, default Mid-Market. Active, V1. ACC-0002 test: 2,500 set Enterprise, 240 set Mid-Market (self-checked). Screenshot: screenshots/flow-active-canvas.png |
| 4. Connect n8n to Salesforce | Done | External Client App `n8n Northstar Sync`, n8n Cloud credential (lbabbs.app.n8n.cloud). First Connect failed with `invalid_client_id`; worked after waiting for the new app to activate. Test SOQL returned 1 item: Beacon Labs, ACC-0001. Screenshot: screenshots/n8n-salesforce-test-query.png |
| 5. Dry run on the seed | Done | Baseline before R1 (Salesforce web console): COUNT() = 50, MAX(LastModifiedDate) = 2026-12-14T21:39:33Z (1:39 PM PT, the Flow test on Crescent Retail). Screenshot: screenshots/r1-before-count-lastmodified.png. First try ran both queries in one file; SOQL runs one query at a time. Wiring fixes before the run: Salesforce Search wasn't connected to Input B, Remove Duplicates was missing. R1: 50 in from each side, In A only 0, Same 48, Different 2, In B only 0 (screenshots/r1-dry-run-canvas.png). 48/2 instead of 47/3 because the Flow test reset ACC-0002 to 240. After R1: COUNT() 50, MAX(LastModifiedDate) still 2026-12-14T21:39:33Z, so the dry run wrote nothing (screenshots/r1-after-count-lastmodified.png). Different output: ACC-0001 Beacon Labs and ACC-0003 Beacon Systems, carrying the source values (Use Input A Version). Compare config confirmed: match Northstar_Account_ID__c both sides, skip Id, attributes, Owner, SDR, Fuzzy Compare on (screenshots/r1-different-output.png). Checkpoint done. |
| 6. Live run, then re-run | Done | Added Live? (update) and Live? (create) If nodes on `dry_run` is false, each into a Salesforce Create or Update (upsert) on Northstar_Account_ID__c. Update path writes Name, Industry, Employees, Canonical Domain, Region; create path adds Owner and SDR. R2 live: ACC-0001 15035, ACC-0003 6036, Size Band Enterprise on both (Flow), Owner unchanged USR-08 / USR-06, LastModifiedDate 2026-12-15T21:59:24Z (screenshots/r2-acc-0001-0003-after-live.png). R3 live again: MAX(LastModifiedDate) still 2026-12-15T21:59:24Z, the second of the R2 updates, so R3 wrote nothing, creates included (a new record would also move the max) (screenshots/r3-max-lastmodified.png). |
| 7. Re-import test and failure drill | Done (finished in Step 8 reruns) | Lukas pushed the L15 commits; test file reachable at the raw link. ACC-0004 owner set to USR-06 in Salesforce (MAX(LastModifiedDate) 2026-12-15T22:39:39Z). First R5 attempt wrote nothing (see What broke). R5 after fixing Config: Extract 4 items, Remove Duplicates kept 3, Compare In A only 1, Same 1, Different 1, In B only 48; Create Account 1 item, Update source fields 1 item (screenshots/r5-live-canvas.png). R4 (dry run on the test file) was skipped: the test file went straight to a live run. R4 evidence moves to Step 8 cleanup. Record checks and R6 pending. |
| 8. Export, explain check, cleanup | In progress | ACC-0051 deleted in Salesforce before the R5 record checks and R6 ran. After delete: COUNT() 50, MAX(LastModifiedDate) 2026-12-15T22:59:21Z, the R5 update to ACC-0004 (screenshots/step8-after-delete-acc-0051.png). Plan: check ACC-0004, then R4 dry run on the test file, R5b live (recreate ACC-0051), R6 live again, then reset with the seed. ACC-0004 after R5: 1850, Mid-Market, USR-06 (screenshots/t6-acc-0004-owner-kept.png). R4 dry run: Extract 4, Remove Duplicates kept 3, In A only 1 (stopped at Live? (create) false), Same 2, Different 0, In B only 48, no item reached a write node (screenshots/r4-dry-run-canvas.png). After R4: COUNT() 50, MAX(LastModifiedDate) still 2026-12-15T22:59:21Z (screenshots/r4-after-count-lastmodified.png). R5b live: Create Account 1 item, Update source fields none (screenshots/r5b-live-canvas.png); ACC-0051 one row, Quarry Logistics, Enterprise, USR-06, USR-01; COUNT() 51; MAX(LastModifiedDate) 2026-12-16T21:38:22Z (screenshots/r5b-acc-0051-count-lastmodified.png). The Recycle Bin copy did not block the create. R6 live again: Salesforce Search 51, Compare In A only 0, Same 3, Different 0, In B only 48, nothing reached a write node (screenshots/r6-live-again-canvas.png); COUNT() 51, MAX(LastModifiedDate) still 2026-12-16T21:38:22Z (screenshots/r6-after-count-lastmodified.png). Cleanup, export and explain check pending. |

## Expected results (check yours against these)
Assumes the contract makes Employees a source-owned field and Owner/SDR create only. If the Step 2 checkpoint lands differently, these numbers change and I'll update this table.

**Before you start:** the Lesson 12 update test left 3 accounts different from the seed: ACC-0001 Beacon Labs 16,035 employees (seed 15,035), ACC-0002 Crescent Retail 1,240 (240), ACC-0003 Beacon Systems 7,036 (6,036). The Step 3 Flow test ended by setting Crescent Retail to 240, which matches the seed again, so R1 and R2 expect 2 Different, not 3 (updated after R1).

| Run | File | Mode | In A only (new) | Different | Same | In B only | Accounts after |
|---|---|---|---|---|---|---|---|
| R1 | seed, 50 rows | dry | 0 | 2 (ACC-0001, 0003, employees) | 48 | 0 | 50, nothing modified |
| R2 | seed | live | 0 | 2 updated | 48 | 0 | 50 |
| R3 | seed | live again | 0 | 0 | 50 | 0 | 50, nothing modified |
| R4 | accounts-rerun.csv, 4 rows (3 after Remove Duplicates), skipped in Step 7, rerun in Step 8 after deleting ACC-0051 | dry | 1 (ACC-0051) | 1 (ACC-0004) | 1 (ACC-0002) | 48 | 50 |
| R5 | accounts-rerun.csv | live | 1 created | 1 updated | 1 | 48 | 51 |
| R6 | accounts-rerun.csv | live again | 0 | 0 | 3 | 48 | 51 |

**Record checks after R5:**
- ACC-0004 Ridge Systems: Employees 1,850, Size Band Mid-Market (set by the Flow, not n8n), Northstar Owner ID still the value you set in Salesforce (USR-06), not the file's USR-07.
- ACC-0051 Quarry Logistics: exactly one record, Size Band Enterprise (Flow), Northstar Owner ID USR-06.

**If you see these instead, here's why:**
- R5 makes two ACC-0051 records: impossible while the external ID is Unique. If you instead see an error on the second row, Remove Duplicates is missing or matches the wrong field.
- R1 shows 50 Different: Fuzzy Compare is off (CSV "240" vs Salesforce 240), or `Id` and `attributes` aren't in Fields to Skip Comparing.
- R1 shows 50 In A only and 50 In B only: the match fields don't line up (file column vs Salesforce API name).
- ACC-0004 owner flipped back to USR-07: the update path writes the owner field. Remove it from that Salesforce node.
- Size Band didn't change on ACC-0004: the Flow isn't active, or its entry condition doesn't fire on updates.

## Acceptance tests
| # | Test | Pass condition | Result |
|---|---|---|---|
| T1 | Ownership contract | One page. Every field has an owner, a write rule and a reason. Owner, lifecycle and enrichment fields covered. Conflict rule written. | Pass. Size Band Why explains why the Flow owns it; sharper version for interviews: if the sync also wrote it, two writers could disagree and the band would flip between runs |
| T2 | Flow | Active. ACC-0002 Employees 240 to 2,500 sets Enterprise; back to 240 sets Mid-Market. | Pass (self-checked, screenshots/flow-active-canvas.png) |
| T3 | Dry run writes nothing | R1 and R4 counts match; account count and latest LastModifiedDate unchanged after each. | Pass. R1: 50 and 21:39:33Z before and after. R4: 50 and 2026-12-15T22:59:21Z before and after, with ACC-0051 stopped at the If node |
| T4 | No duplicates on re-import | R3 and R6 write nothing; counts stay 50 and 51. ACC-0051 exists once. | Pass. R3: latest LastModifiedDate unchanged after the second seed run. R6: second test-file run wrote nothing, count stayed 51, ACC-0051 exists once |
| T5 | Flow and n8n together | ACC-0004 and ACC-0051 get Size Band from the Flow. | Pass: ACC-0004 Mid-Market after n8n set 1850; ACC-0051 created by n8n without a Size Band and the Flow set Enterprise |
| T6 | Failure drill | ACC-0004 keeps the Salesforce owner after R5. | Pass: Employees 1850 and Size Band Mid-Market from the sync and Flow, Owner still USR-06 |
| T7 | Explain from memory | Source of truth, write rules, Flow vs n8n, how you stop duplicate accounts. | |
| T8 | Workflow export | `labs/salesforce-sync/n8n/l15-account-upsert.json` committed, no secrets. | Pass: 12 nodes; credentials appear only as an n8n reference (id and name), no tokens or keys; saved with dry_run true and the seed URL |

## Checkpoint answers
(your words, then the model answer)

**Step 1**
- Q1, why "Salesforce is the source of truth" isn't usable. Mine: data comes from several sources, so you don't know which is most accurate or current, and many people edit Salesforce without you knowing where their changes come from. Pass with a fix. Model: source of truth is decided per field, not per system. "Salesforce" doesn't tell a sync what to do when the source and a rep disagree on Employees vs Owner. Some fields are owned by the source or enrichment, others by people in Salesforce.
- Q2, rep reassigns ACC-0004, sync runs with the old owner. Mine: under Always the rep's change is overwritten; under Create only the owner is written only at creation, so the rep's reassignment stays. Pass.
- Q3, write rule for Account Name. Mine: Always, because if someone misspells the name in Salesforce, the lookup from contacts breaks. Rule is defensible; reasoning is wrong. A Contact's Account lookup stores the account's record ID, not its name (Lesson 12 checkpoint), so renaming or misspelling an account breaks no links, and the name is never the match key, so it can't create a duplicate either. The real cost of the wrong rule: Always reverts a rep's correction every night if the source is stale; Create only or Never means a rebrand in the source never reaches Salesforce. Pick based on who maintains names.
- Q3 retry, source renames ACC-0016 Lumen Media to Lumen Studios. Mine: contacts show the new name because the lookup stores the record ID; I'd pick Always for Name, with the risk that a stale source makes Salesforce wrong and a rep's fix is blocked or overwritten. Pass. Small fix: nothing is copied to the contacts. They point at the account record and display its current name.

**Step 3**
- Q1, why Size Band is a Flow, not n8n. Mine: the update is triggered by Employees changing inside Salesforce, so no other system needs to be involved. Pass with a fix. Model: the Flow runs on every save, whoever makes it: a rep in the UI, the Data Import Wizard, n8n or any other integration. An n8n step would only catch changes that pass through n8n, so a rep's edit would leave the band stale. It also runs inside the save itself, so the band is never out of step with Employees.
- Q2, a job never to put in a Flow. Mine: never use a Flow on a field that isn't Salesforce-owned in the contract. A good ownership rule (a Flow writing a source-owned field gets overwritten by the next sync), but not the job asked for. Retry: didn't know. Model: enrichment, e.g. on a new account, call ZoomInfo or Clay for employee count and write it back. In a Flow, a slow or down vendor holds up or fails the rep's save, there's no retry or replay, and no log of which call failed. n8n runs it outside the save with retries, an error queue and run history (Lessons 7-8). Same for this lesson's source-to-Salesforce sync. Quick check, 3 of 3: Closed Won sets account Type (Flow), nightly Google Sheet signals to Salesforce (n8n), Region change assigns SDR from a Salesforce lookup table (Flow).

**Step 5**
- Q1, why 2 accounts differ. Asked instead of answering; explained. Field: NumberOfEmployees. Salesforce ACC-0001 16,035 vs source 15,035, ACC-0003 7,036 vs 6,036. Cause: the Lesson 12 update test added 1,000 employees to ACC-0001/2/3 in Salesforce only; the Step 3 Flow test reset ACC-0002 to 240, so 2 remain. Also clarified: R1 was a dry run and wrote nothing (count and LastModifiedDate unchanged). The live run in Step 6 is what will write the source values.
- Q2, should a live run overwrite them. Explained with Q1: yes, the contract's Employees row is Northstar source, Always, and the +1,000 was a fake test value.
- Q3, why never delete "In B only". Mine: the contract says the sync never deletes records that were never in the file. Pass with a fix: that's the rule, the reason is that a missing row isn't a delete signal. Files are often partial (the Step 7 file has 4 rows, so 48 accounts would be wiped), Salesforce holds accounts the source never had (reps, list uploads, other tools), and a broken or empty download would look like "delete everything".

**Step 6**
- Q, why the create path uses Create or Update (upsert), not Create. Mine: because source fields are overwritten on existing accounts (Always), the node has to update as well as create. Not quite: that describes the update path. The create path only gets "In A only" accounts, which Compare says don't exist. Model: Compare's answer is a snapshot taken seconds before the write and can be stale. A second run overlapping this one, a rep creating the account, or an n8n retry after a timeout where the first create actually succeeded can all create it in between. Plain Create would then try to make a second copy (here blocked by the Unique ID with an error; in an org without it, a duplicate). Upsert on the external ID makes the write itself safe: exists means update, missing means create. Compare decides what to send; the external ID guarantees no duplicate. Same check-then-act race as Lesson 7. Retry: Compare's answer is a snapshot, so another run can act between this run starting and finishing; upsert turns that into an update instead of an error in this org or a duplicate in another, a failsafe. Pass.

**Step 7**
- Restated the test file run in his own words: ACC-0051 is new and gets created; ACC-0002 and ACC-0004 already match on compared fields, so Same; Salesforce has 50, 2 are in the file, the other 48 are In B only; 51 accounts after the live run. Correct.
- Q2, what stops two ACC-0051s. Mine: the upsert step. Fix: Remove Duplicates drops the second row before Compare, so only one item ever reaches a write node. Upsert is the second net: without Remove Duplicates, both rows would hit Create account in turn, the first would create and the second would update the same record, so still no duplicate, but a wasted write, and if the two rows disagreed on Owner the second would overwrite it, because the create path writes Owner. Two layers: dedupe the batch, then upsert on the external ID.
- Q1, which owner won on ACC-0004. Mine: USR-06, the manual change in Salesforce; the Northstar Owner ID row decides it. Pass with a fix: name the rule too. That row is Owner = Salesforce, write rule Create only, so the sync sets Owner when it creates an account and never again; the update path doesn't send it and Compare skips it. Record check after R5 pending (step 1 of the rerun plan).

**Step 8: explain check (T7), from memory**
- Q1 source of truth. Mine: the owner of a specific field, deciding where its data comes from; decided per field because fields have different sources, updated at different times, and conflicts need a clear owner. Pass. Sharper: the system whose value wins when two systems disagree on that field.
- Q2 write rules. Mine: Always = Account Name, Create only = Northstar SDR ID, Fill if blank = not used, Never = Type. Pass. Fill if blank example: Website (source fills gaps, a rep's correction wins).
- Q3 Flow vs n8n. Mine: Flow when the data lives entirely in Salesforce and must run on every save; n8n when data lives outside Salesforce. Pass with a fix: examples were asked for (Flow: Size Band from Employees; n8n: this source-to-Salesforce sync, or vendor enrichment), and n8n also brings retries, error queues, run history and schedules.
- Q4 stopping duplicate accounts. Mine: Remove Duplicates plus create-or-update nodes so duplicates that reach the write nodes update instead of create. Partial: missing the foundation, a stable external ID (Northstar Account ID) that Salesforce enforces as Unique, and matching only on it, never on name or domain. Retry pending.

## Known limits
- **Accounts created in Salesforce without a Northstar Account ID** (a rep, a list upload, another system). The sync can't see them (its SOQL filters on the ID), so if the source later sends the same company, the upsert finds no match and creates it. Partial safety net: Canonical Domain is Unique, so the create fails if the other account has the same domain filled in. Proper fix (Project A): before creating, look for an existing account by domain (aliases in account_domains), send a hit to a review queue, and once a person confirms, stamp the Northstar ID onto that account so future runs update it. Domain is a candidate for review, never the automatic match key.

## What broke
- **Step 4, first Connect: `invalid_client_id`.** Salesforce's login page didn't recognize the Client ID n8n sent. Likely causes, in order: the new External Client App hadn't finished activating (takes 2-10 minutes), the Consumer Key was pasted with a space or cut off, or the Consumer Secret went in the Client ID field. Fix: waited for the app to activate, then Connect worked. Nothing was wrong with the setup. Lesson: a brand-new External Client App can be rejected for several minutes; wait before changing anything.
- **Step 7, first R5 attempt wrote nothing.** After the run: COUNT() 50, MAX(LastModifiedDate) still 22:39:39Z (the owner edit), ACC-0004 still 2,513 / Enterprise / USR-06, no ACC-0051 (screenshots/r5-first-try-nothing-written.png). The test file was on GitHub, so the likely causes are Config: `source_url` still pointing at the seed (all 50 Same) or `dry_run` still true. Fix: corrected Config, and the next run wrote as expected.
