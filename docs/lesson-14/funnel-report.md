# Northstar inbound funnel report

Synthetic data (seed 11), Supabase Postgres. Window: inbound events Aug 3 to Nov 30, 2026. Query: F2 in [funnel.sql](../../labs/northstar-sql/funnel.sql). Written by Lukas.

## Question
For each inbound source, how many leads became meetings, and how many meetings became opportunities?

## Definitions
- **Lead:** one unique inbound event (`inbound_events.event_id`). Duplicate deliveries count once.
- **Meeting:** a row in `meetings` linked to that event by `event_id`. Held and no-show both count.
- **Opportunity:** a row in `opportunities` linked to that meeting by `source_meeting_id`.

## Results
(Paste your F2 result here as a table.)

## What it shows
(3 findings in your own words. One sentence each, with the number that proves it.)
1.
2.
3.

## Limits
(What this funnel can't tell you. At least 2.)
-
-
