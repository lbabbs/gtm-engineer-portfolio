# Lesson 13 trace: SQL basics (Supabase) and SOQL (Salesforce)

Program v12.3, Module 3. Synthetic data, seed 11. Supabase Postgres and Salesforce Developer Edition (sandbox-tested).

Evidence required: 10 SQL and 3 SOQL queries, each with a one-line purpose.
Queries: [labs/northstar-sql/queries.sql](../../labs/northstar-sql/queries.sql), [labs/northstar-sql/queries.soql](../../labs/northstar-sql/queries.soql)

## Build log
| Step | Status | Notes |
|---|---|---|
| 1. Load seed into Supabase | done | seed.sql run in Supabase SQL Editor 2026-12-11, all 8 counts match |
| 2. Explore in Table Editor | done | Looked at accounts, people, inbound_events. Filtered EVT-00049: 2 rows |
| 3. SELECT and WHERE (Q1-Q2) | done | Q1 50 rows, Q2 Beacon Labs and Ridge Insurance. Both match Expected |
| 4. ORDER BY and LIMIT (Q3) | done | Falcon Media 15,098 first, Summit Bank 15,056 fifth. Matches Expected |
| 5. COUNT (Q4-Q6) | done | Q4 103, Q5 36, Q6 120 unique / 123 rows. All match Expected |
| 6. Messy data: duplicates, NULLs, dates (Q7-Q10) | done | Q7 2 identical rows (row_id 44 and 121), Q8 10, Q9 46, Q10 11 with OPP-0006 first, bonus 7. First drafts: Q9 filtered observed_at and used a wrong column name; Q10 used IS NOT and 'Close Won' |
| 7. SOQL in Web Console (S1-S3) | done | S1: Beacon Labs first at 16,035. Developer Console is gone from the gear menu; Salesforce replaced it with Web Console. S2: COUNT() showed 'No records found' but 'Query complete with 103 records returned'; COUNT(Id) shows expr0 = 103. S3: 34 records, all EMEA |
| 8. Compare SQL vs Salesforce | done | Salesforce 16,035 vs Supabase 15,035 for Beacon Labs. Drift from the Lesson 12 update test |

## Expected results (check yours against these)
Checked by Claude on a local Postgres 16 load of the same seed.sql.

| # | Expected |
|---|---|
| Load | users 10, accounts 50, account_domains 69, people 206, inbound_events 123, meetings 32, signals 83, opportunities 12 |
| Q1 | 50 rows |
| Q2 | 2 rows: Beacon Labs, Ridge Insurance |
| Q3 | Falcon Media 15,098 first; Summit Bank 15,056 fifth |
| Q4 | 103 |
| Q5 | 36 (CISO doesn't contain the word "security") |
| Q6 | 123 rows, 120 distinct |
| Q7 | 2 identical rows |
| Q8 | 10 rows, all source outbound |
| Q9 | 46 rows |
| Q10 | 11 rows, OPP-0006 at 400,000 first |
| Bonus | 7 rows |
| S1 | Beacon Labs first at 16,035 (not in SQL's top 5: see Step 8) |
| S2 | 103 |
| S3 | 34 rows |

## Checkpoint answers
(my own words)

**Step 1: why drop and reload is fine here but not in a real CRM**
- Mine: the seed lives in CSVs on my machine, so I can rebuild it right away. In a real CRM, users keep updating and adding information, so the source file no longer matches.
- Fix: in a real CRM, some data only exists in the CRM (an SDR's call note, an AE's stage change). Dropping and reloading from a file deletes it. An upsert only changes the fields in the file and leaves everything else on the record. Rule: drop and reload only when the file is the complete source and nothing writes to the table after the load.

**Step 2: why inbound_events has no primary key on event_id**
- Mine: event_id has duplicates, so it can't be the primary key, because a primary key must be unique. First thought there were no duplicates and that the Lesson 8 workflow prevented them; Filter on EVT-00049 showed 2 rows.
- Fix: a duplicate insert isn't a broken table; Postgres rejects the second row. The raw table keeps every delivery as evidence (what the sender actually sent, how often it duplicates, what to replay). Dedupe happens one step later, in the Lesson 8 ledger (processed_events), where event_id is the primary key.
- consent_status values: opted_in, unknown, unsubscribed. Pass.

**Step 3: what if Q2 used OR instead of AND**
- Mine: more rows, every Enterprise account plus every EMEA account: 31 instead of 2. Pass.
- Note: 25 Enterprise + 8 EMEA = 33, minus the 2 that are both = 31. OR counts each row once, even when both conditions are true.

**Step 4: what if employee_count were stored as text**
- Mine: the descending sort wouldn't work if the count were stored as a word.
- Fix: the digits are the same, only the type is text. The sort still runs with no error, but it compares character by character like a dictionary, so '9000' ranks above '15000' (9 beats 1). Silently wrong, which is worse than an error. Real types (integer, timestamptz) make sorting and comparing work.

**Step 5: what the Q6 gap of 3 means (123 rows, 120 unique event IDs)**
- Mine: 3 event IDs appeared twice. Pass.
- Note: strictly, the gap means 3 extra rows. That could also be one ID delivered 4 times; here it's 3 IDs twice each (EVT-00049, EVT-00087, EVT-00110). Lesson 14's GROUP BY shows which.

**Step 5: why Q5 misses the 28 CISOs**
- Mine: CISO is an abbreviation, so the title doesn't contain the word "security" and ILIKE skips it. Persona would be better for targeting. Pass.
- Note: persona = 'Security Leader' returns 64 people, the 36 VPs of Information Security plus the 28 CISOs. Free-text titles vary (CISO, Head of InfoSec, Security Lead); a normalized persona field turns them into one value you can filter on. The persona still has to be assigned and kept up to date from titles, usually by enrichment or a mapping rule.

**Step 6: Q8 source, and the email-match bonus**
- Q8, mine: all 10 are outbound, which is why there's no event ID. Pass. Note: an SDR booked them from outreach, with no form fill behind them. That's expected, not missing data, and in the funnel these count as outbound meetings, not inbound.
- Bonus, mine: a plain = lookup finds nothing because the capitals don't match exactly; normalize incoming emails with lower(). Pass. Note: add trim() for stray spaces. Keep person_ref raw in inbound_events (the evidence layer) and normalize at match time, or in a separate normalized column. A missed match is the dangerous part: the workflow may create a duplicate contact, or send it to review when it shouldn't.

**Step 7: why S1 and Q3 disagree about Beacon Labs**
- Mine: the Lesson 12 update test changed Beacon Labs to 16,035 in Salesforce, but nothing sends that change back to the seed file, which still says 15,035. Pass on the why.

**Step 8: which number to trust, and the rule**
- Mine: trust Salesforce's 16,035 because it's the most recent. Rule: lock down who can edit employee count to a few trusted sources, so every change in Salesforce comes from one of them.
- Fix: newest isn't the same as correct. 16,035 was a test edit typed by hand, so today I'd trust it only because I know where it came from. The rule is right: one owner per field (usually an enrichment tool for employee count), everyone else read-only. Then data flows one way, from the owner into Salesforce and from Salesforce into the warehouse, so Supabase stops drifting. Lesson 15 writes this down as the ownership contract.

**T5: what does it return (from memory)**
- Q9 with DESC: mine: shows signals that already expired, different rows. Miss: ORDER BY never changes which rows come back, only their order. Same 46 live signals, latest-expiring (May 2027) at the top. Same filter-vs-sort point as Q3.
- Q4 with COUNT(DISTINCT account_id): mine: collapses people at the same account into one, so it's how many accounts we can email. Pass. Precisely: accounts with at least one opted-in person; smaller than 103 (45).
- S3 without WHERE: mine: all 206 contacts with first name, last name, email, account name and region. Pass.

- Retry, Q3 with ASC: mine: the 5 smallest accounts instead, so different data. Pass. Why: LIMIT runs after the sort, so the sort decides which 5 survive (Meridian Media 154 first). Q9 has no LIMIT, so flipping it only reorders the same 46 rows.

## Acceptance tests
| # | Test | Expected | Result |
|---|---|---|---|
| T1 | Seed loaded, row counts match | 8 counts above | Pass: 10, 50, 69, 206, 123, 32, 83, 12 |
| T2 | Re-running seed.sql gives the same counts | same | Pass: second run, same 8 counts |
| T3 | 10 SQL queries, each with a purpose line, each matches Expected | 10 of 10 | Pass: 10 of 10, plus the bonus |
| T4 | 3 SOQL queries, each with a purpose line, each matches Expected | 3 of 3 | Pass: S1 Beacon Labs first at 16,035, S2 103, S3 34 |
| T5 | Explain what each query returns, from memory, for any 3 Claude picks | 3 of 3 | Pass on retry: Q4 distinct and S3 first try; Q9 DESC missed, Q3 ASC retry correct |
| T6 | Explain why S1 and Q3 disagree, and which system you'd trust for employee count today | answer in trace | Pass with a fix (see Checkpoint answers) |
| T7 | Explain why inbound_events has no primary key on event_id | answer in trace | Pass: answered in Step 2 (duplicate deliveries; raw table keeps evidence, ledger dedupes) |

## What broke
- Developer Console no longer in the gear menu: Salesforce replaced it with Web Console. Ran SOQL there with Execute SOQL Query.
- SOQL COUNT() shows 'No records found' in Web Console, but the log line says 103 records returned. COUNT(Id) shows expr0 = 103.
- Q9 first draft filtered on observed_at and used a column that doesn't exist (expires); Q10 used IS NOT and 'Close Won'. Fixed to expires_at >= and <> 'Closed Won'.
- Mixed up filtering and sorting twice (Q3 purpose line, Q9 DESC in T5). Rule: WHERE picks rows, ORDER BY orders them, LIMIT cuts after sorting.
- Copilot inline suggestions were autofilling queries; turned off for SQL.
- git lock files left by commits until file deletion was enabled for the repo folder in the linked shell.
