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
-- Purpose: List rows in accounts table for accounts that are in enterprize size band and located in EMEA.
SELECT *
FROM accounts 
WHERE size_band = 'Enterprise' AND region = 'EMEA'
;

-- Q3 (ORDER BY, LIMIT): the 5 largest accounts by employee count, biggest first.
-- Purpose: Lists the rows for accounts table, filted by the accounts with the largest employees size, highest to lowest
SELECT *
FROM accounts
ORDER BY employee_count desc
LIMIT 5
;


-- Q4 (COUNT, WHERE): how many people we're allowed to email (consent_status opted_in).
-- Purpose: Lists the people in the people table that have a consent status = opted_in as a number count
SELECT consent_status
FROM people
WHERE consent_status = 'opted_in'
COUNT

-- Q5 (COUNT, ILIKE): how many people have "security" anywhere in their title, any capitalization.
-- Purpose:


-- Q6 (COUNT vs COUNT DISTINCT): total inbound event rows vs unique event IDs, in one query.
-- Purpose:


-- Q7 (WHERE on one ID): every row for event EVT-00049.
-- Purpose:


-- Q8 (IS NULL): meetings with no inbound event behind them. Show meeting_id, source, booked_by.
-- Purpose:


-- Q9 (timestamps, ORDER BY): signals still live on 2026-12-10, soonest to expire first.
-- Purpose:


-- Q10 (not equal, ORDER BY): open opportunities (anything but Closed Won), largest amount first.
-- Purpose:


-- Bonus (functions): inbound events whose person_ref isn't all lowercase.
-- Purpose:

