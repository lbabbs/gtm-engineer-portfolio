-- Lesson 14: JOIN, GROUP BY and the Northstar inbound funnel. Supabase Postgres. Synthetic data, seed 11.
-- Written by hand by Lukas. Each query: a one-line purpose, then the SQL.
-- Check each result against docs/lesson-14/trace.md (Expected results).
-- Run one query at a time in the Supabase SQL Editor (highlight it, then Run).
-- The join keys:  meetings.event_id -> inbound_events.event_id
--                 opportunities.source_meeting_id -> meetings.meeting_id

-- J1 (INNER JOIN): every meeting next to the inbound event behind it.
--    Show meeting_id, event_id, the event's source, occurred_at and booked_at.
-- Purpose:


-- J2 (LEFT JOIN): every meeting, with its event's source if it has one. Same columns as J1.
-- Purpose:


-- J3 (3 tables): every opportunity with its account name, stage, amount and the status of the meeting it came from.
--    Largest amount first.
-- Purpose:


-- G1 (GROUP BY): how many meetings each source produced.
-- Purpose:


-- G2 (GROUP BY two columns): meetings by source and status (held / no_show).
-- Purpose:


-- G3 (HAVING): account names with more than one meeting.
-- Purpose:


-- F1 (the funnel): for each inbound source, unique leads, meetings and opportunities.
--    Start FROM inbound_events. Every inbound source must show, even ones with zero meetings.
-- Purpose:


-- F2 (funnel with rates): F1 plus lead-to-meeting % and meeting-to-opportunity %, one decimal.
-- Purpose:


-- F3 (meetings onward, all sources): meetings, held meetings, opportunities and pipeline $ per source,
--    including outbound.
-- Purpose:

