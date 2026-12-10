# L11 trace: Northstar data model

Program v12.3, Module 3, Lesson 11. Started 2026-12-09.

Required evidence:
- [ ] Data model diagram (`docs/lesson-11/data-model.md`, Mermaid)
- [ ] Data dictionary (`docs/lesson-11/data-dictionary.md`)
- [x] Seeded CSV files (`labs/northstar-data/data/*.csv`)

## Step log
### Step 1: generator and seed data (Delegate) - done
- Claude wrote `labs/northstar-data/generate_northstar.py` (standard library only, seed 11, as-of 2026-12-01).
- Output: 8 CSVs in `labs/northstar-data/data/`, row counts and edge cases in `labs/northstar-data/README.md`.
- Behavior check: `--check` builds the data twice and compares file hashes. Result: PASS in the cloud workspace and on the Mac (same file hashes on both).
- Scope note: the assignment names 5 objects. Added `users` (owner IDs need something to point to), `account_domains` (alias domains), and `meetings` (needed for the L14 funnel: leads to meetings to opportunities).

### Step 2: read the CSVs (Operate) - pending
### Step 3: explain IDs and why signals are separate (Explain) - pending
### Step 4: draw the model (Explain) - pending
### Step 5: data dictionary - pending
### Step 6: acceptance tests - pending
