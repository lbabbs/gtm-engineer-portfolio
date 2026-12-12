-- Lesson 13: SQL basics on Northstar (Supabase). Synthetic data, seed 11.
-- Written by hand by Lukas. Each query: a one-line purpose, then the SQL.
-- Check each result against docs/lesson-13/trace.md (Expected results).
-- Run one query at a time in the Supabase SQL Editor (highlight it, then Run).

-- Q1 (SELECT): every account's name, industry and region.
-- Purpose: Lists every account with its industry and region, for a quick view of the territory.
SELECT name, industry, region
FROM accounts
;


-- Q2 (WHERE, AND): Enterprise accounts in EMEA.
-- Purpose: Lists Enterprise accounts in EMEA, for territory planning.
SELECT name, size_band, region
FROM accounts 
WHERE size_band = 'Enterprise' AND region = 'EMEA'
;

-- Q3 (ORDER BY, LIMIT): the 5 largest accounts by employee count, biggest first.
-- Purpose: Lists the 5 accounts with the most employees, biggest first, to see the largest targets.
SELECT name, employee_count
FROM accounts
ORDER BY employee_count desc
LIMIT 5
;


-- Q4 (COUNT, WHERE): how many people we're allowed to email (consent_status opted_in).
-- Purpose: Counts the people we're allowed to email (opted in), to size an email campaign.
SELECT count (*)
FROM people
WHERE consent_status = 'opted_in'
;

-- Q5 (COUNT, ILIKE): how many people have "security" anywhere in their title, any capitalization.
-- Purpose: Counts people with "security" in their title. Misses CISOs, so persona is the better targeting filter.
SELECT count(*)
From people
Where title ILIKE '%security%'
;

-- Q6 (COUNT vs COUNT DISTINCT): total inbound event rows vs unique event IDs, in one query.
-- Purpose: Compares total event rows with unique event IDs. The gap is duplicate deliveries.
select Count(Distinct event_id) as unique_event_ids, count(*) as total_rows
from inbound_events
;


-- Q7 (WHERE on one ID): every row for event EVT-00049.
-- Purpose: Shows every delivery of EVT-00049, to check whether it's a true duplicate.
Select *
from inbound_events
Where event_id = 'EVT-00049'
;


-- Q8 (IS NULL): meetings with no inbound event behind them. Show meeting_id, source, booked_by.
-- Purpose: Lists meetings with no inbound event behind them, to see which were booked outbound.
select meeting_id, source, booked_by
from meetings
where event_id is NULL
;


-- Q9 (timestamps, ORDER BY): signals still live on 2026-12-10, soonest to expire first.
-- Purpose: Lists signals still live on 2026-12-10, soonest to expire first, so reps act before they go stale.
select *
from signals
where expires_at >= '2026-12-10'
order by expires_at asc
;



-- Q10 (not equal, ORDER BY): open opportunities (anything but Closed Won), largest amount first.
-- Purpose: Lists open opportunities (not Closed Won), largest amount first, to see the biggest deals in the pipeline.
select *
from opportunities
where stage <> 'Closed Won'
order by amount desc
;


-- Bonus (functions): inbound events whose person_ref isn't all lowercase.
-- Purpose: Lists inbound emails with capital letters, which won't match people.email without lower().
select person_ref
from inbound_events
where person_ref <> lower(person_ref)
;
