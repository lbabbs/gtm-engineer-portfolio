# Northstar inbound funnel report

Synthetic data (seed 11), Supabase Postgres. Window: inbound events Aug 3 to Nov 30, 2026. Query: F2 in [funnel.sql](../../labs/northstar-sql/funnel.sql). Written by Lukas.

## Question
For each inbound source, how many leads became meetings, and how many meetings became opportunities?

## Definitions
- **Lead:** one unique inbound event (`inbound_events.event_id`). Duplicate deliveries count once.
- **Meeting:** a row in `meetings` linked to that event by `event_id`. Held and no-show both count.
- **Opportunity:** a row in `opportunities` linked to that meeting by `source_meeting_id`.

## Results
| source           | leads | meetings | opps | Lead to meeting % | Meeting to opp % |
| ---------------- | ----- | -------- | ---- | ----------------- | ---------------- |
| content_download | 55    | 0        | 0    | 0.0               | null             |
| demo_request     | 37    | 16       | 7    | 43.2              | 43.8             |
| webinar          | 20    | 0        | 0    | 0.0               | null             |
| contact_us       | 8     | 6        | 3    | 75.0              | 50.0             |

## What it shows
(3 findings in your own words. One sentence each, with the number that proves it.)
1. Content download brought in the most leads, but it booked zero meetings and had zero opportunities attributed to it.
2. Contact Us has the highest lead to meeting and meeting to opportunity conversion rate with a lead to meeting conversion rate at 75% and a meeting to opportunity conversion rate at 50%.
3. This does not include any median source from cold outbound since these are only results from inbound events

## Limits
(What this funnel can't tell you. At least 2.)
- This does not tell us whether the opportunities have been closed and turned into closed one only that they have been created
- There is not a huge sample size of data in this table, so the conversion percentages are not fully trustworthy and would be more accurate if we had higher amounts of data to use for the calculations.
