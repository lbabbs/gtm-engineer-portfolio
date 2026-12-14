# Lesson 14 trace: SQL joins and a funnel

Program v12.3, Module 3. Synthetic data, seed 11. Supabase Postgres.

Evidence required: funnel query with results, and a drill log.
- Queries: [labs/northstar-sql/funnel.sql](../../labs/northstar-sql/funnel.sql)
- Funnel report: [funnel-report.md](funnel-report.md)
- Drill: [labs/northstar-sql/drills.sql](../../labs/northstar-sql/drills.sql), log in [drill-log.md](../../labs/northstar-sql/drill-log.md)

## Build log
| Step | Status | Notes |
|---|---|---|
| 1. Whiteboard the join keys | Done | Both links correct: `inbound_events.event_id = meetings.event_id`, `meetings.meeting_id = opportunities.source_meeting_id`. Sketch: [join-keys-sketch.jpg](join-keys-sketch.jpg), clean diagram: [join-keys.md](join-keys.md) |
| 2. INNER vs LEFT JOIN (J1-J3) | Done | J1 23 rows, J2 33 rows / 10 NULL, J3 12 rows. Fixed J1 purpose line; J3 now joins accounts on `o.account_id` (account comes from the table that owns it). |
| 3. GROUP BY and HAVING (G1-G3) | Done | G1 6/16/10, G2 6 groups sorted by source and status, G3 7 accounts x 2. Purpose lines added. Checkpoint passed. |
| 4. The funnel (F1-F2) | Done | F1 exact match. F2 rates match: 43.2/43.8, 75.0/50.0, 0.0/empty x2. First F2 draft had 6 errors (commas, `x` for multiply, unquoted alias, ROUND without decimals, 100.0 after integer division, NULLIF around the result); all fixed. NULLIF only needed on meetings, since leads can't be 0 for a source that has a row. F1 purpose line reworded to counts. |
| 5. Outbound and meetings onward (F3) | Done | 16/11/7/700000, 6/4/3/640000, 10/5/2/370000. Purpose line fixed. DISTINCT on opps and held (`count(distinct *)` first, which Postgres rejects; fixed to `count(distinct m.meeting_id)`). Checkpoint passed. |
| 6. Funnel report write-up | Done | 3 findings with numbers (content download volume with zero meetings, contact_us rates on 8 leads, outbound only visible in F3), 3 limits (stage not closed, sample size, no cost data). Claude fixed typos and the template line. |
| 7. First drill (D01) | Done | 6 minutes. First run sorted by persona name (top row matched by luck, last two rows swapped); fixed to sort by count. Logged in drill-log.md. |
| 8. Explain check | Done | Q1 pass with a fix, Q2 pass on retry, Q3 pass. |

## Expected results (check yours against these)
Checked by Claude on a local Postgres 16 load of the same seed.sql.

| Query | Expected |
|---|---|
| J1 | 23 rows. Only 22 meetings have an event: one appears twice. Find out which and why (Step 2 checkpoint). |
| J2 | 33 rows, 10 of them with an empty (NULL) event source |
| J3 | 12 rows, Vector Foods 400000 on top, every meeting status = held |
| G1 | contact_us 6, demo_request 16, outbound 10 |
| G2 | 6 rows: contact_us held 4 / no_show 2, demo_request 11 / 5, outbound 5 / 5 |
| G3 | 7 accounts, each with 2 meetings |
| F1 | see the funnel table below |
| F2 | same rows plus rates below. Two rates are empty (NULL), not an error |
| F3 | contact_us 6 / 4 / 3 / 640000, demo_request 16 / 11 / 7 / 700000, outbound 10 / 5 / 2 / 370000 |

**F1 / F2 funnel (inbound only)**

| source | leads | meetings | opps | lead to meeting % | meeting to opp % |
|---|---|---|---|---|---|
| content_download | 55 | 0 | 0 | 0.0 | (empty) |
| demo_request | 37 | 16 | 7 | 43.2 | 43.8 |
| webinar | 20 | 0 | 0 | 0.0 | (empty) |
| contact_us | 8 | 6 | 3 | 75.0 | 50.0 |

Totals: 120 unique leads, 22 meetings, 10 opportunities.

**If you see these instead, here's why:**
- contact_us 9 leads and 7 meetings: you counted rows, not unique IDs. A duplicate delivery got joined twice.
- content_download and webinar missing: you used an INNER JOIN, which drops leads with no meeting.
- Rates of 0, 43, 75 with no decimals, or all 0: integer division. Multiply by 100.0, not 100.
- outbound missing from F1: correct. It has no inbound event. That's what F3 is for.

## Checkpoint answers
**Step 1**
- Q1, content download with no meeting: only `inbound_events`. Correct.
- Q2, outbound meeting: `meetings` (I said this), plus `opportunities` if it converted (2 of 10 did). Never `inbound_events`. Mostly correct.
- Q3, what a query `FROM inbound_events` can see: didn't know. Answer: it sees the content download but never the outbound meeting. FROM decides which rows exist in the result. A JOIN only attaches rows that match a row already there, and the outbound meeting's empty `event_id` matches nothing. That's why F3 starts `FROM meetings`.
- Follow-up, can `FROM meetings` see the content download with no meeting: no. Correct.

**Step 2**
- J1 checkpoint, why 23 rows for 22 meetings: "when the right table has two matching rows the left row appears twice." Rule correct. Specifics: MTG-0021 links to EVT-00087, which is in `inbound_events` twice (webhook redelivery), so the join emits MTG-0021 twice. Counting rows would show contact_us 7 meetings instead of 6; `COUNT(DISTINCT m.meeting_id)` fixes it.

**Step 3**
- G3 checkpoint, why not `WHERE COUNT(*) > 1`: "WHERE comes before GROUP BY, so the rows aren't grouped yet; HAVING looks at the data after grouping." Correct. Add-on: WHERE filters individual rows going into the groups (e.g. only held meetings); HAVING filters the groups. Run order: FROM/JOIN, WHERE, GROUP BY, HAVING, SELECT, ORDER BY.

**Step 4**
- F2 checkpoint, why meeting-to-opp % is empty for content_download and webinar: didn't know. Answer: not a bug. Meetings = 0, NULLIF turns that 0 into NULL, and any math with NULL is NULL, so the cell is empty. Empty is more honest than 0.0%: 0.0% claims meetings happened and none converted; empty means there were no meetings to convert, so the problem is earlier in the funnel.
- Without NULLIF: Postgres stops with `ERROR: division by zero` and returns no rows for any source, not just the bad one.

**Step 5**
- F3 checkpoint, "Outbound produced nothing, cut the SDR budget": (1) F2 starts FROM inbound_events, so meetings with no inbound event never enter the query; (2) outbound produced 10 meetings, 2 opps, $370,000 pipeline; (3) the conclusion doesn't hold, outbound produces pipeline, though the least of the three. Correct.
- Stronger version: outbound's meeting-to-opp rate is 20% (2 of 10) vs 44-50% for inbound, so the issue is meeting quality, not zero output. It's 22% of total pipeline ($370k of $1.71M). A budget call needs cost per meeting by source, which this data doesn't have.

**Step 8 (explain check, from memory)**
- Q1 INNER vs LEFT: pass with a fix. LEFT keeps every row from the first table; used LEFT on both funnel joins so unmatched events and meetings stay. Fix: a join matches rows on equal key values, not columns, and it isn't one-to-one (one row can match several, which is fan-out).
- Q2 why COUNT(DISTINCT): didn't know. Answer: EVT-00087 is in inbound_events twice, so MTG-0021 joins twice; COUNT(*) would give contact_us 9 leads and 7 meetings instead of 8 and 6. COUNT(DISTINCT id) counts each lead, meeting and opp once. Retry: "the funnel is right at 8; duplicate records like the event ID get multiplied by joins (fan-out), so COUNT(DISTINCT) counts each once." Pass on retry. Precision: DISTINCT doesn't remove rows, it counts each unique ID once; the 9th lead comes from the duplicate in inbound_events itself, and the join turns 6 meetings into 7.
- Q3 outbound: pass. F1/F2 start FROM inbound_events; outbound meetings have no event_id so they never join in; F3 starts FROM meetings.

## Acceptance tests
| # | Test | Pass condition | Result |
|---|---|---|---|
| T1 | J1-J3 and G1-G3 written by hand, each with a purpose line, each matches Expected | 6 of 6 || Pass: 6 of 6 after purpose-line and ordering fixes |
| T2 | F1 matches the funnel table, starting FROM inbound_events | all 4 sources, 120 / 22 / 10 || Pass: exact match, first try |
| T3 | F2 rates match to one decimal, no divide-by-zero error | match || Pass on second draft: 43.2/43.8, 75.0/50.0, 0.0/empty |
| T4 | F3 matches, including outbound | match || Pass: outbound 10 / 5 / 2 / $370,000; all counts DISTINCT |
| T5 | Funnel report written: results table plus 3 findings in your words | funnel-report.md filled || Pass: 3 findings with numbers, 3 limits |
| T6 | Drill log started: at least today's drill logged with minutes and result | 1+ row || Pass: D01, 6 minutes |
| T7 | Explain from memory: INNER vs LEFT, why COUNT(DISTINCT) in the funnel, why outbound isn't in F1 | 3 of 3 || Pass on retry: Q1 and Q3 first try, Q2 on retry |

## What broke
- Step 1 checkpoint: didn't know what a query FROM inbound_events can see. Learned: FROM decides which rows exist; a JOIN only attaches matching rows.
- J1 purpose line said "all meetings" for an INNER JOIN that drops the 10 outbound meetings.
- J3 joined accounts through the meeting (`m.account_id`) after a LEFT JOIN, which would silently drop an opportunity with no meeting. Fixed to `o.account_id`: take each field from the table that owns it.
- G1-G3 first pass: no purpose lines, no ORDER BY on G2 (rows came back in random order), missing `;` on G3.
- F2 first draft had 6 errors: missing commas, `x` instead of `*`, unquoted alias with spaces and %, ROUND without decimals, 100.0 applied after integer division (gives 0), NULLIF around the result instead of the denominator (division by zero error).
- F2 checkpoint: didn't know why the rate was empty. Learned: NULLIF turns a zero denominator into NULL; empty means no meetings to convert, not 0%.
- F3: purpose line claimed opps and pipeline came only from held meetings (no filter on those columns). Tried `count(distinct *)`, which Postgres rejects; DISTINCT needs a column.
- F3 edit not saved the first time, so the check read the old file.
- Funnel report first draft: findings without numbers, "24 source categories" (there are 4), typos.
- D01: sorted by persona name instead of count; the top row matched by luck. Same filtering/sorting confusion as Lesson 13. Habit: check the whole result, not the top row.
- Explain check Q2: couldn't explain COUNT(DISTINCT) from memory; passed on retry.
- Auto mode blocked Claude from editing CLAUDE.md; the drill line has to be added by hand.
