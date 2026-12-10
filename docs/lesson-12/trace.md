# Lesson 12 trace: Salesforce setup and seed import

Program v12.3, Module 3. Synthetic data, Salesforce Developer Edition (sandbox-tested).

## Org
- Org created: (date)
- My Domain: (xxxx-dev-ed.develop.my.salesforce.com)

## Build log
| Step | Status | Notes |
|---|---|---|
| 1. Developer Edition org | | |
| 2. Object Manager tour | | |
| 3. Account fields and picklist values | | |
| 4. Contact fields | | |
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
(your words go here)
