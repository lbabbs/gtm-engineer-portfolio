-- Lesson 13: SQL basics on Northstar (Supabase). Synthetic data, seed 11.
-- Written by hand by Lukas. Each query: a one-line purpose, then the SQL.
-- Check each result against docs/lesson-13/trace.md (Expected results).
-- Run one query at a time in the Supabase SQL Editor (highlight it, then Run).

-- Q1 (SELECT): every account's name, industry and region.
-- Purpose:


-- Q2 (WHERE, AND): Enterprise accounts in EMEA.
-- Purpose:


-- Q3 (ORDER BY, LIMIT): the 5 largest accounts by employee count, biggest first.
-- Purpose:


-- Q4 (COUNT, WHERE): how many people we're allowed to email (consent_status opted_in).
-- Purpose:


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

