# Northstar in SQL (Lessons 13-14)

Synthetic Northstar data (seed 11) loaded into Supabase Postgres, plus the queries I write by hand.

| File | What it is | Who writes it |
|---|---|---|
| `build_seed_sql.py` | Reads the 8 CSVs in `labs/northstar-data/data/` and writes `seed.sql` | Claude (Delegate) |
| `seed.sql` | Drops and recreates the 8 Northstar tables, inserts every row, turns on row level security | Generated, never hand-edited |
| `queries.sql` | 10 SQL queries (+1 bonus), each with a one-line purpose | Me |
| `queries.soql` | 3 read-only SOQL queries against the Salesforce org | Me |
| `funnel.sql` | Lesson 14: joins, GROUP BY and the inbound funnel (leads to meetings to opportunities by source) | Me |
| `drills.sql` | Daily 15-minute drill prompts, each with a check value | Prompts: Claude. Answers: me |
| `drill-log.md` | One row per drill: date, minutes, result, what tripped me | Me |

## Load the data
1. `python3 labs/northstar-sql/build_seed_sql.py` (prints the row counts)
2. `pbcopy < labs/northstar-sql/seed.sql` copies it to the clipboard.
3. Supabase → SQL Editor → New query → paste → Run. The last result shows the row counts.

Safe to re-run: it only drops and recreates these 8 tables (`users`, `accounts`, `account_domains`, `people`, `inbound_events`, `meetings`, `signals`, `opportunities`). Tables from earlier lessons, like `processed_events`, are untouched.

## Table design choices
- Real types: `employee_count` and `amount` are integers, times are `timestamptz`, `confidence` is numeric. Sorting text numbers would put 9,000 above 15,000.
- Primary keys are the Northstar IDs, the same values Salesforce holds as external IDs.
- `inbound_events` has no primary key on `event_id`. The feed contains duplicate deliveries, so it gets its own `row_id`. Lesson 8's ledger is how we'd dedupe them in a workflow.
- Foreign keys are loaded parents first, so a child row can't point at a missing parent.
- Row level security is on with no policies: the SQL Editor (postgres role) can read everything, the public anon key can read nothing.
