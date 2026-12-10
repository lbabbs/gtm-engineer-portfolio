# L11 trace: Northstar data model

Program v12.3, Module 3, Lesson 11. Started 2026-12-09.

Required evidence:
- [x] Data model diagram (`docs/lesson-11/data-model.md`, Mermaid)
- [x] Data dictionary (`docs/lesson-11/data-dictionary.md`)
- [x] Seeded CSV files (`labs/northstar-data/data/*.csv`)

## Step log
### Step 1: generator and seed data (Delegate) - done
- Claude wrote `labs/northstar-data/generate_northstar.py` (standard library only, seed 11, as-of 2026-12-01).
- Output: 8 CSVs in `labs/northstar-data/data/`, row counts and edge cases in `labs/northstar-data/README.md`.
- Behavior check: `--check` builds the data twice and compares file hashes. Result: PASS in the cloud workspace and on the Mac (same file hashes on both).
- Scope note: the assignment names 5 objects. Added `users` (owner IDs need something to point to), `account_domains` (alias domains), and `meetings` (needed for the L14 funnel: leads to meetings to opportunities).

Committed by Lukas as `8bb17cc` (13 files, includes the CLAUDE.md layout update).

### Step 2: read the CSVs (Operate) - done
- Traced PER-0001 to Beacon Labs to SDR USR-04 (Dana Okoye; last hop is users.csv).
- Spotted the replayed EVT-00049. Learned: the same `event_id` means a sender retry, so skip it; a person submitting twice gets two IDs.
- Traced OPP-0001 → MTG-0002 → EVT-00042 correctly.
- Needed help on: why events store a raw email, and why signals can't be account columns.

### Step 3: explain check (Explain) - done
- Signals: "more than 1 signal per account and signals can expire. One account, many signals."
- Raw email: "keep evidence of the initial form fill; matched by email and assigned a person ID later."
- Follow-up learned: emails are only standardized if something cleans them. Exact matches (Postgres `=`, n8n IF, Python `==`) are case-sensitive, so normalize at match time and keep the raw value.

### Step 4: draw the model (Explain) - done
- v1 sketch (Excalidraw): 10 of 12 links. Missed `meetings.booked_by` and `meetings.event_id`, and labeled `ae_id` as Owner_ID.
- v2 sketch: all 12 links plus the dotted inbound_events ⋯ people match step.
- Clean version: `data-model.md` (Mermaid), using real column names.
### Step 5: data dictionary - done
- Lukas wrote the "one row is / why its own table" line for every table. Revised account_domains (first draft copied the accounts reason) and inbound_events ("from a person" became "a submission with an email": the person isn't known yet).
- Users reason supplied by Claude: many tables point at the same rep, so store them once by ID (one edit on a change, no name mix-ups).
- Claude wrote the column tables from the generator: type, key, target table, meaning and allowed values for all 8 tables.
### Step 6: acceptance tests - pending
