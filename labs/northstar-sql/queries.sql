-- Lesson 13: SQL basics on Northstar (Supabase). Synthetic data, seed 11.
-- Written by hand by Lukas. Each query: a one-line purpose, then the SQL.
-- Check each result against docs/lesson-13/trace.md (Expected results).
-- Run one query at a time in the Supabase SQL Editor (highlight it, then Run).

-- Q1 (SELECT): every account's name, industry and region.
-- Purpose: Lists every account's name, along with their industry and region.
SELECT name, industry, region
FROM accounts
;


-- Q2 (WHERE, AND): Enterprise accounts in EMEA.
-- Purpose: List Enterprise accounts in EMEA for terriroty planning. 
SELECT name, size_band, region
FROM accounts 
WHERE size_band = 'Enterprise' AND region = 'EMEA'
;

-- Q3 (ORDER BY, LIMIT): the 5 largest accounts by employee count, biggest first.
-- Purpose: Lists the 5 accounts with the most employees, biggest first.
SELECT name, employee_count
FROM accounts
ORDER BY employee_count desc
LIMIT 5
;


-- Q4 (COUNT, WHERE): how many people we're allowed to email (consent_status opted_in).
-- Purpose: Lists the people in the people table that have a consent status = opted_in as a number count
SELECT count (*)
FROM people
WHERE consent_status = 'opted_in'
;

-- Q5 (COUNT, ILIKE): how many people have "security" anywhere in their title, any capitalization.
-- Purpose: Identify personas who work in security
SELECT count(*)
From people
Where title ILIKE '%security%'
;

-- Q6 (COUNT vs COUNT DISTINCT): total inbound event rows vs unique event IDs, in one query.
-- Purpose: Count unique and non unique form fills to catch duplicates
select Count(Distinct event_id) as unique_event_ids, count(*) as total_rows
from inbound_events
;


-- Q7 (WHERE on one ID): every row for event EVT-00049.
-- Purpose: Returns all rows with the exact event ID
Select *
from inbound_events
Where event_id = 'EVT-00049'
;


-- Q8 (IS NULL): meetings with no inbound event behind them. Show meeting_id, source, booked_by.
-- Purpose: Show meetings that did not come from an inbound event.
select meeting_id, source, booked_by
from meetings
where event_id is NULL
;


-- Q9 (timestamps, ORDER BY): signals still live on 2026-12-10, soonest to expire first.
-- Purpose: Show signals still live on a certain date sorted by expiration date.
select *
from signals
where expires_at >= '2026-12-10'
order by expires_at asc
;



-- Q10 (not equal, ORDER BY): open opportunities (anything but Closed Won), largest amount first.
-- Purpose: Show open opportunities with largest deal size displayed first.
select *
from opportunities
where stage <> 'Closed Won'
order by amount desc
;


-- Bonus (functions): inbound events whose person_ref isn't all lowercase.
-- Purpose: Show emails with letter capitalizations
select person_ref
from inbound_events
where person_ref <> lower(person_ref)
;
