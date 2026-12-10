# L11: Northstar data dictionary

Every table and column in the synthetic Northstar dataset (`labs/northstar-data/data/`, seed 11). The diagram is in [data-model.md](data-model.md).

The summary line under each table name is Lukas's own explanation (the users line was worked through with Claude).

## Conventions
- **IDs** are prefixed by table (`ACC-`, `PER-`, `SIG-`, `EVT-`, `MTG-`, `OPP-`, `USR-`), assigned once and never reused or changed.
- **FK** means the column holds another table's ID. The target is shown in the "Points to" column.
- **Timestamps** are UTC in ISO 8601 (`2026-08-03T16:17:52Z`). The dataset's "today" is 2026-12-01.
- **Blank** means no value, not zero.
- **Synthetic:** every company, person, email and URL is fictional and uses `.example` domains.

## Tables at a glance
| Table | Rows | One row is | Primary key |
|---|---|---|---|
| users | 10 | a Northstar GTM team member | user_id |
| accounts | 50 | a company in the CRM | account_id |
| account_domains | 69 | a web domain owned by an account | domain |
| people | 206 | a contact at an account | person_id |
| signals | 83 | a dated buying signal about an account | signal_id |
| inbound_events | 123 | a raw inbound submission | event_id |
| meetings | 32 | a booked meeting | meeting_id |
| opportunities | 12 | a sales deal | opp_id |

---

## users
*One row is one user on the GTM team. It's its own table because accounts, meetings and opportunities all point at the same people. Storing each rep once, by ID, means a name or role change is one edit, and two reps with the same name never get mixed up.*

| Column | Type | Key | Points to | What it means | Values / example |
|---|---|---|---|---|---|
| user_id | text | PK | | Unique ID for a team member | `USR-01` to `USR-10` |
| name | text | | | Full name | Alex Rivera |
| role | text | | | Job on the GTM team | SDR, AE, Demand Gen, Marketing Ops |
| region | text | | | Territory covered. Blank for non-territory roles. | AMER-West, AMER-East, AMER-Central, EMEA, APAC, AMER, EMEA/APAC |

## accounts
*One row is one account (company) in the CRM. It's its own table because it's the hub: the one stable record that people, signals, meetings and opportunities all point to.*

| Column | Type | Key | Points to | What it means | Values / example |
|---|---|---|---|---|---|
| account_id | text | PK | | Unique ID for the company. Never changes, even if the name or domain does. | `ACC-0001` |
| name | text | | | Company name | Beacon Labs |
| canonical_domain | text | | | The company's main web domain. Its other domains live in account_domains. | beaconlabs.example |
| industry | text | | | Industry | Life Sciences, Healthcare, Financial Services, Technology, ... (10 values) |
| employee_count | integer | | | Number of employees | 15035 |
| size_band | text | | | Segment, derived from employee_count | Enterprise (2,000+), Mid-Market (under 2,000) |
| region | text | | | Sales region | AMER-West, AMER-East, AMER-Central, EMEA, APAC |
| owner_id | text | FK | users | The AE who owns the account | `USR-06` to `USR-08` |
| sdr_id | text | FK | users | The SDR who works the account, set by region | `USR-01` to `USR-05` |

## account_domains
*One row is one account domain in the CRM. It's its own table because each account can have more than one domain.*

| Column | Type | Key | Points to | What it means | Values / example |
|---|---|---|---|---|---|
| domain | text | PK | | A web domain. Each domain belongs to exactly one account. | beacon-systems.example |
| account_id | text | FK | accounts | The account that owns this domain | `ACC-0003` |
| is_canonical | boolean | | | `true` for the main domain, `false` for an alias (old brand, acquisition) | true, false |

How it's used: an incoming email's domain is looked up here to find the account. An alias resolves to the existing account and never creates a new one. 50 rows are canonical (one per account) and 19 are aliases.

## people
*One row is one contact at a company. It's its own table because one account has many contacts, and each has their own consent status.*

| Column | Type | Key | Points to | What it means | Values / example |
|---|---|---|---|---|---|
| person_id | text | PK | | Unique ID for a contact | `PER-0001` |
| account_id | text | FK | accounts | The company they work at | `ACC-0001` |
| first_name | text | | | First name | Maya |
| last_name | text | | | Last name | Ito |
| email | text | | | Work email, stored lowercase | maya.ito1@beaconlabs.example |
| title | text | | | Job title | CISO, VP Information Security, Director of IAM, IAM Engineer, Director of IT, GRC Manager, CIO |
| persona | text | | | Buyer group, mapped from title | Security Leader, Identity Owner, Identity Practitioner, IT Leader, Compliance |
| consent_status | text | | | Whether Northstar may contact them | opted_in, unknown, unsubscribed (never contact) |
| created_at | timestamp | | | When the contact was added | 2026-06-11T03:09:17Z |

## signals
*One row is one signal from an account. It's its own table because an account can have an unlimited number of signals associated with it.*

| Column | Type | Key | Points to | What it means | Values / example |
|---|---|---|---|---|---|
| signal_id | text | PK | | Unique ID for one observation | `SIG-0001` |
| account_id | text | FK | accounts | The account the signal is about | `ACC-0001` |
| type | text | | | Kind of buying signal | new_security_leader, identity_job_post, funding_round, acquisition, tech_stack_change |
| observed_at | timestamp | | | When the signal was seen | 2026-11-11T22:18:24Z |
| expires_at | timestamp | | | When it stops being useful. Set by type: job post 45 days, tech change 60, new leader 90, funding 120, acquisition 180. | 2027-03-11T22:18:24Z |
| source_url | text | | | Where the evidence came from (fictional) | https://news.example/beaconlabs/funding_round-1 |
| confidence | decimal | | | How sure we are the signal is real, 0 to 1 | 0.50 to 0.98 |

A signal is active if `expires_at` is after 2026-12-01. 33 of the 83 have already expired.

## inbound_events
*One row is one submission that came in with an email. It's its own table because there's an unlimited number of possible submissions.*

| Column | Type | Key | Points to | What it means | Values / example |
|---|---|---|---|---|---|
| event_id | text | idempotency key | | ID assigned by the sending system. A replay arrives with the same ID and must be skipped. | `EVT-00035` |
| occurred_at | timestamp | | | When the person submitted | 2026-08-03T16:17:52Z |
| source | text | | | Where it came from | demo_request, content_download, webinar, contact_us |
| person_ref | text | | (matched later to people) | The email exactly as submitted: raw, not cleaned | omar.reyes140@ironlabs.example |
| free_text | text | | | Optional message from the form. Can be blank. | Audit finding on access reviews |

Not a true primary key: `event_id` repeats on purpose for 3 replays (EVT-00049, EVT-00087, EVT-00110). There's no `person_id` or `account_id` yet, because a matching step adds those later (lowercase, trim, check alias domains). Built-in cases: 7 capitalization variants, 8 alias-domain emails, 8 unknown people.

## meetings
*One row is one meeting at an account. It's its own table because there can be an unlimited number of meetings at an account.*

| Column | Type | Key | Points to | What it means | Values / example |
|---|---|---|---|---|---|
| meeting_id | text | PK | | Unique ID for a booked meeting | `MTG-0001` |
| account_id | text | FK | accounts | The company the meeting is with | `ACC-0019` |
| person_id | text | FK | people | The contact attending | `PER-0079` |
| booked_by | text | FK | users | The SDR who booked it | `USR-01` |
| source | text | | | How the meeting started: the inbound source, or outbound | demo_request, contact_us, outbound |
| event_id | text | FK | inbound_events | The inbound submission that led to it. Blank for outbound. | `EVT-00024` |
| booked_at | timestamp | | | When the meeting was booked | 2026-08-08T01:23:52Z |
| status | text | | | What happened | held, no_show, scheduled (none in this seed) |

## opportunities
*One row is one opportunity at an account. It's its own table because there can be an unlimited number of opportunities at an account.*

| Column | Type | Key | Points to | What it means | Values / example |
|---|---|---|---|---|---|
| opp_id | text | PK | | Unique ID for a deal | `OPP-0001` |
| account_id | text | FK | accounts | The company buying | `ACC-0031` |
| stage | text | | | Where the deal is | Discovery, Evaluation, Proposal, Negotiation, Closed Won, Closed Lost |
| amount | integer | | | Deal value in USD | 45000, 80000, 120000, 250000, 400000 |
| ae_id | text | FK | users | The AE who owns the deal (the account's owner) | `USR-06` |
| source | text | | | Copied from the meeting it came from | demo_request, contact_us, outbound |
| source_meeting_id | text | FK | meetings | The held meeting that created the deal | `MTG-0002` |
| created_at | timestamp | | | When the deal was opened | 2026-08-26T06:42:15Z |
| next_step | text | | | The agreed next action. Blank once closed. | Technical deep dive |

Funnel path for L14: inbound_events ← meetings (`event_id`) ← opportunities (`source_meeting_id`).
