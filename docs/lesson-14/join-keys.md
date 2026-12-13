# Lesson 14 join keys

How the three funnel tables connect. Clean version of my hand sketch ([join-keys-sketch.jpg](join-keys-sketch.jpg)). Synthetic Northstar data, seed 11.

```mermaid
erDiagram
  INBOUND_EVENTS ||--o{ MEETINGS : "event_id"
  MEETINGS ||--o{ OPPORTUNITIES : "meeting_id = source_meeting_id"
  INBOUND_EVENTS {
    bigint row_id PK "one row per delivery"
    text event_id "can repeat (redeliveries)"
    text source
    timestamptz occurred_at
    text person_ref
  }
  MEETINGS {
    text meeting_id PK
    text event_id FK "empty for outbound"
    text account_id FK
    text person_id FK
    text booked_by FK
    text source
    text status
  }
  OPPORTUNITIES {
    text opp_id PK
    text source_meeting_id FK
    text account_id FK
    text ae_id FK
    text source
    text stage
    integer amount
  }
```

## The two joins
| Join | ON clause |
|---|---|
| Events to meetings | `meetings.event_id = inbound_events.event_id` |
| Meetings to opportunities | `opportunities.source_meeting_id = meetings.meeting_id` |

The key lives in the later table (the child): each meeting stores its event's ID, and each opportunity stores its meeting's ID.
