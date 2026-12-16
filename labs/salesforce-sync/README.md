# salesforce-sync (Lesson 15)

An n8n workflow that upserts Northstar accounts into Salesforce on Northstar Account ID, writing only the fields the [ownership contract](../../docs/lesson-15/ownership-contract.md) gives to the source. Synthetic data only.

## How it runs
1. **Config** sets `dry_run` (true or false) and `source_url` (a raw GitHub CSV link).
2. **HTTP Request** and **Extract From File** read the CSV.
3. **Remove Duplicates** keeps one row per account ID, so a file that repeats an account can't create it twice.
4. **Edit Fields** renames columns to Salesforce API names.
5. **Salesforce Search** reads the current accounts with SOQL.
6. **Compare Datasets** sorts every account into: new (in the file only), changed, same, or in Salesforce only.
7. **Dry run:** stops here and writes nothing. **Live:** creates the new ones and updates the changed ones. "Same" and "Salesforce only" are never written, and nothing is ever deleted.

## Source files
| File | Rows | Use |
|---|---|---|
| `labs/northstar-data/data/accounts.csv` | 50 | Full seed. Run 1 and the no-duplicates re-run. |
| `test-data/accounts-rerun.csv` | 4 | Re-import test: ACC-0002 unchanged, ACC-0004 employees 2513 to 1850, ACC-0051 new and listed twice. |

Raw links for the Config node (the file must be pushed to GitHub first):
- `https://raw.githubusercontent.com/lbabbs/gtm-engineer-portfolio/main/labs/northstar-data/data/accounts.csv`
- `https://raw.githubusercontent.com/lbabbs/gtm-engineer-portfolio/main/labs/salesforce-sync/test-data/accounts-rerun.csv`

## Files
| Path | What | Written by |
|---|---|---|
| `n8n/l15-account-upsert.json` | Workflow export, no credentials | Me (built in n8n) |
| `test-data/accounts-rerun.csv` | Re-import test file | Claude |

Always dry-run a new source file first. Never hand-edit the seed CSVs.

## Status (Lesson 15)
Built and tested: dry run writes nothing (R1, R4), live runs are idempotent (R3, R6), a duplicate row creates one account, and a Salesforce owner change survives updates. Results in [docs/lesson-15/trace.md](../../docs/lesson-15/trace.md). Known limit: accounts created in Salesforce without a Northstar Account ID are invisible to the sync (domain-check review queue planned for Project A).
