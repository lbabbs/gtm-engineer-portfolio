# Runbook: Demo request to HubSpot (Mini 1)

## 1. What it does
- **What comes in:** a person fills out the demo request form on the company website.
- **What the SDR gets:** a new task in HubSpot, linked to a contact that is created or updated depending on whether the person already exists. The task shows their name, email, intent (demo, pricing or trial) and source.
- **Why it never duplicates:** every event is tracked in a ledger that guarantees a repeat of the same event never creates a second task. A new form fill from the same person is a new event, so it does create a new task. Anything that fails or can't be resolved automatically goes to a human reviewer.

- **Trigger:** POST to `https://lbabbs.app.n8n.cloud/webhook/l08-demo-request`
- **Workflow:** `L08 safe writeback` (n8n Cloud). Error workflow: `L07 Error Handler`
- **Writes:** HubSpot contact (upsert on `external_id`) and a follow-up task (subject `L06 follow-up {event_id}`), associated to the contact
- **Ledger:** Supabase `processed_events` (one row per event, primary key `event_id`)

## 2. How to run it
- **Normal use:** the sender posts one event. Required fields: `event_id`, `external_id`, valid `email`, `name`, `intent` (demo, pricing or trial).
- **Replay a batch:** n8n workflow `L08 replayer` (1 event every 1.5 s). Replays are safe: repeats return `skipped_ledger`.
- **Replay one event:** resend the original JSON from `review_queue.input_json`:
  ```
  curl -s -w "\nHTTP %{http_code}\n" -X POST https://lbabbs.app.n8n.cloud/webhook/l08-demo-request \
    -H "Content-Type: application/json" -d '<input_json>'
  ```

| Reply | Meaning | Action |
|---|---|---|
| 200 `created` | Contact upserted, task created, ledger `completed` | None |
| 200 `skipped_ledger` | Event already completed. Ledger blocked the repeat | None |
| 200 `skipped_exists` | Task found by search (pre-ledger task) | None |
| 202 `in_review` | Event claimed but never completed. Outcome unknown | Recover (section 4) |
| 400 `rejected` | Failed validation. Nothing written | Sender fixes and resends |
| 422 | Malformed JSON sent as application/json. Rejected by n8n before any node | Sender fixes and resends |
| 500 `Error in workflow` | A HubSpot step failed. Event queued | Recover (section 4) |

## 3. How to detect failure
Check these daily, or when the alarm fires:
1. **`error_log`** (Supabase): any new row = a run failed. Join to `review_queue` on `execution_id`.
2. **`review_queue`** open rows:
   ```sql
   select * from review_queue where status = 'open' order by created_at;
   ```
3. **Stuck claims** (claimed more than 5 minutes, never completed):
   ```sql
   select * from processed_events
   where status = 'claimed' and claimed_at < now() - interval '5 minutes';
   ```
   A normal run finishes in a few seconds, so a claim older than 5 minutes is not going to complete on its own.
4. **n8n Executions** filtered to Failed (kept 7 days).

## 4. How to recover
Rule: never hand-create a task. Every fix goes back through the workflow, and every queue row ends `resolved` or `discarded` with a note.

**Three actions used below**
- **Check HubSpot:** in portal 248104418, CRM > Tasks, search the subject `L06 follow-up {event_id}`.
- **Complete the claim** (task exists):
  ```sql
  update processed_events set status = 'completed', completed_at = now(), task_id = '<task id>'
  where event_id = '<event_id>';
  ```
- **Release the claim** (no task), which deletes the ledger row so the event can run again:
  ```sql
  delete from processed_events where event_id = '<event_id>';
  ```

| Failure | How you see it | Recovery |
|---|---|---|
| Bad or expired token (401) | 500, queue row `failed_node = Upsert Contact`, no ledger row | Fix the credential, publish, replay once. No HubSpot check needed: nothing was written and no claim exists |
| Malformed body | 400 `malformed_json` queue row, or a 422 with no execution | Discard the row. Sender must fix and resend |
| Timeout or unknown outcome on Create Task | 500, queue row `failed_node = Create Task`, `write_outcome = unknown`; ledger stuck at `claimed`; repeats return 202 | **Check HubSpot first.** Task exists: set the ledger row to `completed` with its task ID, don't replay. No task: fix the cause, publish, delete the ledger row, replay once (`created`), replay again (`skipped_ledger`) |
| Claim open (`claim_open`) | 202 `in_review`; `error_message` names the original execution; also logged to `error_log` | Open the original execution, then follow the timeout row above |
| Stuck claim with no queue row | Stuck-claims query finds it, nothing in `review_queue` | Check n8n Executions if within 7 days. Either way the decision is the same: check HubSpot, then complete or release |
| Duplicate copy during a race | 202 `in_review` while the other copy returned `created` | Confirm 1 task in HubSpot and the ledger row is `completed`. Resolve, no replay |
| Mark Completed failed after the task was created | Task exists, ledger stuck at `claimed` | Set the ledger row to `completed` with the task ID. Don't replay |
| Supabase down | Claim Event fails, run stops (fails closed). Contact may be upserted, no task | Wait for Supabase, then replay from n8n Executions. Upsert is safe to repeat |

Releasing a claim deletes the ledger's record that this event was already handled, so a replay looks like the first time through. If the task already exists, only Search Task stands between the replay and a duplicate, and it can miss (index lag or an edited subject). So when the task exists, mark the row `completed` instead of releasing it.

## 5. Known limits
- **If the queue write fails** (for example, missing Supabase grants), the failed event lives only in n8n Executions, which are kept for 7 days. Operator: open Executions, filter Failed, copy the input from the Webhook node, replay it, and note it in `review_queue` by hand.
- **Supabase down = no tasks.** By design (fail closed): a missing task can be recovered, a duplicate reaching a rep can't be taken back.
- **The task key lives in the subject line.** HubSpot doesn't offer custom task properties in this portal. If a rep edits the subject, the search guard misses it. The ledger still blocks repeats.
- **Search Task is a backup.** It catches tasks the ledger doesn't know about (pre-ledger events, released claims). The ledger is the main guard.
- **Race copies go to review.** A repeat that finds a `claimed` row can't tell an in-progress run from a stuck one, so it always goes to review. Safe, but it creates a review row for every race duplicate. Next improvement: check `claimed_at`, reply `in_progress` with no queue row when the claim is under about 60 seconds old, and leave older claims to review. A failed in-progress run is still caught by its own queue row or the stuck-claims query.
- **Sandbox-tested only:** HubSpot developer test account, Supabase free tier, n8n Cloud trial.

## 6. Proof it works (L08)
- 20 events replayed twice: 18 contacts, 20 tasks, Pass 2 = 20 `skipped_ledger`
- Same-instant race: 1 `created` + 1 `in_review` (L07 gave 2 tasks)
- Timeout, missing email, expired token: each ended in a 400, in review, or `created` once after recovery. Zero duplicates

Details: `docs/lesson-08/trace.md`
