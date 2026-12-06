# Mini 1: Demo request to HubSpot, safe writeback

A demo request form submission becomes one HubSpot contact and one SDR follow-up task, no matter how many times the event is delivered. Failures are rejected or held for human review, never duplicated.

**Stack:** n8n Cloud, HubSpot (developer test account), Supabase. Sandbox-tested.

## Packet
| Item | Link |
|---|---|
| Diagram | [diagram.png](../lesson-08/diagram.png) |
| Runbook | [runbook.md](../lesson-08/runbook.md) |
| Demo | [demo.mp4](../lesson-08/demo.mp4) (6 min 44 s walkthrough) |
| Tests and evidence | [trace.md](../lesson-08/trace.md) |
| Workflows | [l08-safe-writeback.json](../../labs/n8n-demo-webhook/l08-safe-writeback.json), [l08-replayer.json](../../labs/n8n-demo-webhook/l08-replayer.json), [l07-error-handler.json](../../labs/n8n-demo-webhook/l07-error-handler.json) |

## How it stays duplicate-free
- **Contacts:** upsert on `external_id`, a unique property HubSpot enforces.
- **Tasks:** a Supabase ledger (`processed_events`) with a primary key on `event_id`, claimed after the upsert and right before Create Task.
- **Unknown outcomes** (timeouts, open claims) go to `review_queue` for a person to check HubSpot, then complete or release the claim.

## Results
| Test | Result |
|---|---|
| 20 events, replayed twice | 18 contacts, 20 tasks. Pass 2: 20 `skipped_ledger` |
| Same-instant race | 1 task (L07 baseline: 2) |
| Timeout after claim | Repeats held in review; recovered to exactly 1 task |
| Missing email | 400, nothing written |
| Expired token | Queued, no claim left behind; replay created 1 task |
| Runbook cold read | A fresh reader resolved a stuck claim from the runbook alone |

## Built over
L04 webhook and validation, L05 trace and logging, L06 upsert and search-before-create, L07 failure lab and review queue, L08 ledger, replay gate and packet.
