# L11: Northstar data model

Synthetic data for the fictional Northstar Cloud Security. Source: `labs/northstar-data/` (seed 11).

Hand-drawn versions: [v1](data-model-sketch-v1.png) (10 of 12 links) and [v2](data-model-sketch-v2.png) (all 12, plus the match step). The diagram below is the clean version of v2, using the real column names.

```mermaid
erDiagram
    USERS ||--o{ ACCOUNTS : "owner_id (AE)"
    USERS ||--o{ ACCOUNTS : "sdr_id"
    ACCOUNTS ||--|{ ACCOUNT_DOMAINS : "account_id"
    ACCOUNTS ||--o{ PEOPLE : "account_id"
    ACCOUNTS ||--o{ SIGNALS : "account_id"
    ACCOUNTS ||--o{ MEETINGS : "account_id"
    PEOPLE ||--o{ MEETINGS : "person_id"
    USERS ||--o{ MEETINGS : "booked_by"
    INBOUND_EVENTS |o--o{ MEETINGS : "event_id (blank if outbound)"
    ACCOUNTS ||--o{ OPPORTUNITIES : "account_id"
    MEETINGS ||--o{ OPPORTUNITIES : "source_meeting_id"
    USERS ||--o{ OPPORTUNITIES : "ae_id"
    INBOUND_EVENTS }o..o| PEOPLE : "matched later by email"

    USERS {
        string user_id PK
        string name
        string role
    }
    ACCOUNTS {
        string account_id PK
        string canonical_domain
        string owner_id FK
        string sdr_id FK
    }
    ACCOUNT_DOMAINS {
        string domain PK
        string account_id FK
        bool is_canonical
    }
    PEOPLE {
        string person_id PK
        string account_id FK
        string email
        string consent_status
    }
    SIGNALS {
        string signal_id PK
        string account_id FK
        string type
        datetime expires_at
    }
    INBOUND_EVENTS {
        string event_id PK "idempotency key, set by the sender"
        string person_ref "raw email as submitted"
        string source
    }
    MEETINGS {
        string meeting_id PK
        string account_id FK
        string person_id FK
        string booked_by FK
        string event_id FK
    }
    OPPORTUNITIES {
        string opp_id PK
        string account_id FK
        string ae_id FK
        string source_meeting_id FK
    }
```

Only IDs and a few key fields are shown. Every field is in the [data dictionary](data-dictionary.md).

## How to read it
A solid line means one table stores the other table's ID. The crow's foot (many) is on the side that stores it. A dotted line means the link doesn't exist in the data yet: a process creates it.

| Line | In plain English |
|---|---|
| accounts → users (`owner_id`, `sdr_id`) | Each account has one AE owner and one SDR. One rep covers many accounts. |
| account_domains → accounts | An account has one canonical domain and can have aliases. A new domain never means a new account. |
| people → accounts | One account, many contacts. |
| signals → accounts | One account, many dated signals. Signals expire, and the account doesn't change. |
| meetings → accounts, people, users | Who the meeting is with, at which company, and which SDR booked it. |
| meetings → inbound_events (`event_id`) | The form fill that led to the meeting. Blank for outbound meetings. |
| opportunities → accounts, meetings, users | The deal, the meeting it came from, and the AE who owns it. |
| inbound_events ⋯ people | No ID yet. The event holds the raw email, and a matching step (lowercase, trim, check aliases) links it to a person or creates a new one. |

## The three rules this model enforces
1. **One stable ID per thing.** Names, emails and domains change, and IDs don't.
2. **Things that happen many times get their own table** (signals, events, meetings), linked back by ID, never stored as columns on the account.
3. **Outside data comes in raw and gets matched.** That way a replay (same `event_id`) is skipped and an unknown person doesn't create a duplicate account.

## Funnel path (used in L14)
inbound_events ← meetings (`event_id`) ← opportunities (`source_meeting_id`)
Example: OPP-0001 → MTG-0002 → EVT-00042.
