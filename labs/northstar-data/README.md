# Northstar seed data (synthetic)

Fictional company: Northstar Cloud Security. Every company, person, email and URL is made up (`.example` domains).

- Generator: `labs/northstar-data/generate_northstar.py`, seed `11`, as-of date `2026-12-01`
- Rebuild: `python3 labs/northstar-data/generate_northstar.py`
- Repeatability check: `python3 labs/northstar-data/generate_northstar.py --check` (must print `PASS`)

CSVs live in `labs/northstar-data/data/`. Lessons 12-15 import and query these exact files.

| File | Rows | One row is |
|---|---|---|
| users.csv | 10 | a Northstar employee who owns records (5 SDRs, 3 AEs, demand gen, marketing ops) |
| accounts.csv | 50 | a customer or prospect company |
| account_domains.csv | 69 | a web domain that belongs to an account (canonical or alias) |
| people.csv | 206 | a contact at an account |
| signals.csv | 83 | a dated buying signal about an account |
| inbound_events.csv | 123 | a raw inbound submission (form, webinar, content download) |
| meetings.csv | 32 | a booked meeting (inbound or outbound) |
| opportunities.csv | 12 | a sales deal |

## Edge cases built in on purpose
These are the problems later lessons have to handle. Do not "clean" them out.

- 3 replayed inbound events: the same `event_id` appears twice (EVT-00049, EVT-00087, EVT-00110)
- 7 inbound events with different capitalization of a known email
- 8 inbound events sent from an alias domain of a known account
- 8 inbound events from people not yet in people.csv
- 17 unsubscribed people
- 33 signals already expired as of 2026-12-01
- 9 accounts with no signals; some accounts have up to 5
