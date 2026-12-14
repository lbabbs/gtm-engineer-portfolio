-- Lesson 14: JOIN, GROUP BY and the Northstar inbound funnel. Supabase Postgres. Synthetic data, seed 11.
-- Written by hand by Lukas. Each query: a one-line purpose, then the SQL.
-- Check each result against docs/lesson-14/trace.md (Expected results).
-- Run one query at a time in the Supabase SQL Editor (highlight it, then Run).
-- The join keys:  meetings.event_id -> inbound_events.event_id
--                 opportunities.source_meeting_id -> meetings.meeting_id

-- J1 (INNER JOIN): every meeting next to the inbound event behind it.
--    Show meeting_id, event_id, the event's source, occurred_at and booked_at.
-- Purpose: Joins meetings and inbound events tabnle so that we can see the inbound events associated and shows only the meetings that have an associated event_id.

select m.meeting_id, m.event_id, m.booked_at, e.occurred_at, e.source
from meetings m 
join inbound_events e on e.event_id = m.event_id
;

-- J2 (LEFT JOIN): every meeting, with its event's source if it has one. Same columns as J1.
-- Purpose: Same as above but it shows the rows in the meetings table that does not have an associated event id, AKA the meetings were sourced from Outbound.

select m.meeting_id, m.event_id, m.booked_at, e.occurred_at, e.source
from meetings m
left join inbound_events e on e.event_id = m.event_id
;

-- J3 (3 tables): every opportunity with its account name, stage, amount and the status of the meeting it came from.
--    Largest amount first.
-- Purpose: Pulls in all opportunities along with the account name, stage, amount, and status of meetings, sorted by largest opp amount.

select a.name, o.stage, o.amount, m.status
from opportunities o
left join meetings m on m.meeting_id = o.source_meeting_id
join accounts a on a.account_id = o.account_id
order by o.amount desc
;

-- G1 (GROUP BY): how many meetings each source produced.
-- Purpose: Shows the numnber of meetings each source produced.

select count(*), source
from meetings m
group by source
;

-- G2 (GROUP BY two columns): meetings by source and status (held / no_show).
-- Purpose: Shows how many meetings each source booked split between their status.

select count(*), source, status
from meetings 
group by source, status
order by source, status
;


-- G3 (HAVING): account names with more than one meeting.
-- Purpose: Shows the accounts with more than 1 meeting.

select a.name,count(*) 
from accounts a
join meetings m on m.account_id = a.account_id
group by a.name 
having count(*) > 1
;

-- F1 (the funnel): for each inbound source, unique leads, meetings and opportunities.
--    Start FROM inbound_events. Every inbound source must show, even ones with zero meetings.
-- Purpose: Full funnel break down showing the amount of unique leads > meetings > opps for each inbound source.

select i.source, count(distinct i.event_id) as leads, count(distinct m.meeting_id) as meetings, count(distinct o.opp_id) as opps
from inbound_events i 
left join meetings m on m.event_id = i.event_id
left join opportunities o on o.source_meeting_id = m.meeting_id
group by i.source
order by leads desc
;


-- F2 (funnel with rates): F1 plus lead-to-meeting % and meeting-to-opportunity %, one decimal.
-- Purpose: Full funnel break down showing the amount of unique leads > meetings > opps for each inbound source. Plus the conversion rate percentages.

select
  i.source,
  count(distinct i.event_id) as leads,
  count(distinct m.meeting_id) as meetings,
  count(distinct o.opp_id) as opps,
  round(100.0 * count(distinct m.meeting_id)/count(distinct i.event_id),1) as "Lead to meeting %",
  round(100.0 * count(distinct o.opp_id)/nullif(count(distinct m.meeting_id),0),1) as "Meeting to opp %"
from
  inbound_events i
  left join meetings m on m.event_id = i.event_id
  left join opportunities o on o.source_meeting_id = m.meeting_id
group by
  i.source
order by
  count(distinct i.event_id) desc;

-- F3 (meetings onward, all sources): meetings, held meetings, opportunities and pipeline $ per source,
--    including outbound.
-- Purpose: Shows number of meetings by source and then broken down by how many of those meetings were held and if any opportunities came from those held meetings and the amount of pipeline generated from those opportunities from held meetings.

select 
  m.source,
  count(distinct m.meeting_id) as meetings, 
  count(o.opp_id) as opps,
  sum(o.amount) as pipeline,
  count(*) filter (where m.status = 'held') as held
from meetings m
left join opportunities o on o.source_meeting_id = m.meeting_id
group by m.source
order by pipeline desc
;