# Lesson 15 trace: Source of truth and Flow

Program v12.3, Module 3. Synthetic data, seed 11. Salesforce Developer Edition org, hosted n8n.

Evidence required: field ownership one-pager, a working Flow, and a re-import that creates no duplicate accounts.
- Ownership contract: [ownership-contract.md](ownership-contract.md)
- Workflow and test file: [labs/salesforce-sync](../../labs/salesforce-sync/)
- Screenshots: `screenshots/`

## Build log
| Step | Status | Notes |
|---|---|---|
| 1. Source of truth, explained | | |
| 2. Ownership contract | | |
| 3. Flow: Size Band from Employees | | |
| 4. Connect n8n to Salesforce | | |
| 5. Dry run on the seed | | |
| 6. Live run, then re-run | | |
| 7. Re-import test and failure drill | | |
| 8. Export, explain check, cleanup | | |

## Expected results (check yours against these)
Assumes the contract makes Employees a source-owned field and Owner/SDR create only. If the Step 2 checkpoint lands differently, these numbers change and I'll update this table.

**Before you start:** the Lesson 12 update test left 3 accounts different from the seed: ACC-0001 Beacon Labs 16,035 employees (seed 15,035), ACC-0002 Crescent Retail 1,240 (240), ACC-0003 Beacon Systems 7,036 (6,036).

| Run | File | Mode | In A only (new) | Different | Same | In B only | Accounts after |
|---|---|---|---|---|---|---|---|
| R1 | seed, 50 rows | dry | 0 | 3 (ACC-0001/2/3, employees) | 47 | 0 | 50, nothing modified |
| R2 | seed | live | 0 | 3 updated | 47 | 0 | 50 |
| R3 | seed | live again | 0 | 0 | 50 | 0 | 50, nothing modified |
| R4 | accounts-rerun.csv, 4 rows (3 after Remove Duplicates) | dry | 1 (ACC-0051) | 1 (ACC-0004) | 1 (ACC-0002) | 48 | 50 |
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
| T1 | Ownership contract | One page. Every field has an owner, a write rule and a reason. Owner, lifecycle and enrichment fields covered. Conflict rule written. | |
| T2 | Flow | Active. ACC-0002 Employees 240 to 2,500 sets Enterprise; back to 240 sets Mid-Market. | |
| T3 | Dry run writes nothing | R1 and R4 counts match; account count and latest LastModifiedDate unchanged after each. | |
| T4 | No duplicates on re-import | R3 and R6 write nothing; counts stay 50 and 51. ACC-0051 exists once. | |
| T5 | Flow and n8n together | ACC-0004 and ACC-0051 get Size Band from the Flow. | |
| T6 | Failure drill | ACC-0004 keeps the Salesforce owner after R5. | |
| T7 | Explain from memory | Source of truth, write rules, Flow vs n8n, how you stop duplicate accounts. | |
| T8 | Workflow export | `labs/salesforce-sync/n8n/l15-account-upsert.json` committed, no secrets. | |

## Checkpoint answers
(your words, then the model answer)

## What broke
