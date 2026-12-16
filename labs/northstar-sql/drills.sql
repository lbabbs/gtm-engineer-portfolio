-- Daily 15-minute SQL drill on the Northstar seed (started Lesson 14, keeps going).
-- Written by hand by Lukas. One drill a day, in order. Timer on: 15 minutes, no AI autocomplete, no copying.
-- Write the query under its prompt, run it in Supabase, compare to the check, then log it in drill-log.md.
-- When all 12 pass, ask Claude for the next set.

-- D01 (GROUP BY): people per persona, most first.              Check: 5 rows, Security Leader 64 on top.

select persona, count(*)
from people 
group by persona
order by count(persona) desc
;

-- D02 (GROUP BY two columns): accounts per region and size band. Check: 10 rows.

select region, size_band, count(*)
from accounts
group by region, size_band
order by region, size_band
;

-- D03 (JOIN + WHERE): signals expiring before 2026-12-31, with the account name. Check: 45 rows.

-- D04 (LEFT JOIN + IS NULL): accounts that have never had a meeting. Check: 25 rows.

-- D05 (AVG, ROUND): average employee count by industry, rounded, biggest first. Check: Life Sciences 8250 on top.

-- D06 (JOIN + WHERE + GROUP BY): opted-in people per account region, most first. Check: AMER-West 34 on top.

-- D07 (JOIN to users): meetings booked per SDR name, most first. Check: Bea Collins 10 on top.

-- D08 (HAVING): accounts with more than one domain. Check: 19 rows.

-- D09 (JOIN + WHERE + SUM): open pipeline (not Closed Won) by AE name. Check: Hana Mori 695000 on top.

-- D10 (date_trunc): unique inbound events per month. Hint: date_trunc('month', occurred_at). Check: 4 rows, Sept 36.

-- D11 (AVG + HAVING): signal types with average confidence 0.70 or higher. Check: 3 rows.

-- D12 (LEFT JOIN on email): unique inbound events whose person_ref matches no person.
--      Run it once with a plain = and once with lower(trim()) on both sides.  Check: 23 plain, 16 normalized.

