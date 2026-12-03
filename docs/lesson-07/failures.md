# Lesson 7: Failure lab (Lab 3)

Workflow: `L06 safe writeback` (n8n Cloud, production URL `/webhook/l06-demo-request`)
Error workflow: `L07 Error Handler` (Error Trigger -> Edit Fields -> Supabase `error_log`)
Review queue: Supabase table `review_queue`

## Safety layer

| Node | Retry On Fail | On Error |
|---|---|---|
| Upsert Contact | ON, 3 tries, 2000 ms | Continue (error output) -> Queue: Upsert Contact |
| Search Task | ON, 3 tries, 2000 ms | Continue (error output) -> Queue: Search Task |
| Create Task | OFF (create is not safe to retry) | Continue (error output) -> Queue: Create Task |
| Parse JSON | OFF | Continue (error output) -> Queue: Parse JSON -> Respond 400 Malformed |

All queue branches -> Write review_queue -> Stop and Error (marks the run failed so `L07 Error Handler` fires).

Screenshot: `Screenshots/part2-canvas.png`. Happy path after the build: `Screenshots/happy-path.png` (l07-happy-001, `task_action: created`).

## Failures captured

| # | Failure | How injected | Failed node | Input (event_id) | Response | Retried? | Queued? | Error workflow fired? | Result |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Bad token (401) | L05 bad HubSpot credential on Upsert Contact | Upsert Contact | l07-bad-token-001 to 003 | Caller: `{"message":"Error in workflow"}`. HubSpot: `401 - {"status":"error","message":"Authentication credentials not found..."}` | Yes, 3 tries (proved by timing) | Yes. Exec 115, 117 (http_code null, before mapping), 120 (http_code 401 + message) | Yes | Pass |
| 1b | Queue write blocked (unplanned) | Supabase tables created without API grants | Write review_queue | l07-bad-token-001 (first run, 18:51) | Supabase 403, code 42501, permission denied for table review_queue | No | No | Fired, but its error_log write also hit 403 | Fixed with GRANT. Event only recoverable from the n8n execution |
| 2a | Malformed JSON, sent as JSON | Missing `}`, Content-Type application/json | None: n8n webhook server, before any node | l07-bad-json-001, 002 | 422 Failed to parse request body (hint gives the character position). No execution | No | No | No | Rejected at the edge. Raw Body does not change this. Sender owns the fix. Explains L05 carry-forward #3 |
| 2b | Malformed JSON, sent as text | Missing `}`, Content-Type text/plain | Parse JSON | l07-bad-json-003 | 400 `{"status":"rejected","reason":"malformed_json"}` | No | Yes, failure_type malformed_json, exec 122 | Yes | Pass. Row's error_message holds placeholder text (mapping not done), fix open |
| 3a | Duplicate, sequential | Re-sent l07-happy-004 | None | l07-happy-004 | 200 `task_action: skipped_exists` | n/a | No | No | Pass: search-before-create worked |
| 3b | Duplicate, same instant | Two parallel curls | None (both runs green) | l07-race-001 | 200 `created` twice. Contact 612384411380: `contact_new` true then false | n/a | No | No | 1 contact (upsert held), 2 tasks (search lag). No alert caught it. Carry-forward #4 confirmed, fix in L08 |
| 4 | Timeout | Create Task timeout 150 ms (normal 554 ms) | Create Task | l07-timeout-001 | Caller: HTTP 500 `{"message":"Error in workflow"}`. Node: `timeout of 150ms exceeded`, code ECONNABORTED (no HTTP status) | No (retry off) | Yes, write_outcome unknown, exec 130 | Yes | HubSpot showed 0 tasks on re-check: Branch A, safe to replay |
| (prior) | Rate limit (429) | Captured in L03 and L05 | | | | | | | Not repeated |

## Evidence: retries proved by timing

| Run | curl total |
|---|---|
| Happy path (l07-happy-002) | 1.58 to 1.68 s |
| Bad token (l07-bad-token-001 to 003) | 6.21 to 6.39 s |

About 4.7 s extra = 2 waits of 2 s between 3 tries, plus the extra requests.

## Regression checks

- After Raw Body + Parse JSON: l07-happy-004 -> 200 `created`; payload with no event_id -> 400 from Response 400 Rejected (not malformed_json). Pass (`Screenshots/badjson-regression.png`).
- After timeout reset: l07-happy-005 -> 200 `created`. Pass (`Screenshots/race-timeout-reset-curl.png`).

## Findings

- A handled error counts as a successful run, so Stop and Error is what makes the error workflow fire.
- The error workflow cannot be the queue: its payload has no original event. The queue branch holds the event, the error workflow is the alarm.
- If the queue write itself fails, failed events survive only in n8n Executions (7-day retention on this plan).
- Uniqueness the CRM enforces (contact upsert on external_id) held under a race. A search you run first (task search-before-create) did not.
- A timeout on a create means outcome unknown. Check HubSpot before replaying; never auto-retry the create.
- The error workflow ran 6 times: 5 succeeded (exec 115, 117, 120, 122, 130), 1 failed (18:51, the Supabase 403). Its rows always say last_node Stop and Error and message "Event sent to review_queue", because Stop and Error is the node that failed the run. The real cause lives in review_queue; join the two tables on execution_id.
- A timeout has no HTTP status, so http_code holds the network error code (ECONNABORTED) instead.
- Map error fields from a real error sample (Debug in editor). The status code was at `$json.details.httpCode`, not where it was guessed.

## Screenshots in this folder

| File | Shows |
|---|---|
| Screenshots/part2-canvas.png | Queue branch wiring |
| Screenshots/happy-path.png | Happy path after the build |
| Screenshots/401-curl.png | Bad token curl reply |
| Screenshots/401-execution.png | Bad token execution |
| Screenshots/queue-write-403.png | Unplanned Supabase 403 on Write review_queue |
| Screenshots/queue-error-field-mapping.png | http_code and error_message mapped from the real error |
| Screenshots/401-timing-and-badjson-curl.png | Retry timings, 422s, text/plain 400 |
| Screenshots/badjson-before.png | 422 before the fix |
| Screenshots/badjson-422-after-rawbody.png | Still 422 with Raw Body on (edge rejection) |
| Screenshots/badjson-execution.png | text/plain malformed JSON through Parse JSON error branch |
| Screenshots/badjson-regression.png | happy-004 created, no-ID 400 Rejected |
| Screenshots/dup-race.png | Race: two tasks on one contact |
| Screenshots/timeout-execution.png | Create Task timeout to queue |
| Screenshots/race-timeout-reset-curl.png | Sequential replay, race, timeout 500, happy-005 after reset |
| Screenshots/review-queue-rows.png | All 5 queue rows |
| Screenshots/error-log-rows.png | All 5 error_log rows |
| Screenshots/error-workflow.png | L07 Error Handler executions (required evidence) |
| Screenshots/recovery-curl.png | Replays: timeout-001 and bad-token-001 to 003 |
| Screenshots/timeout-replay-hubspot.png | Second timeout replay skipped; Timeout Test has 1 task |
| Screenshots/bad-token-hubspot.png | Bad Token contact: 3 tasks |
| Screenshots/race-cleaned-hubspot.png | Race Test after cleanup: 1 task |
| Screenshots/review-queue-resolved.png | All queue rows resolved or discarded |

## Recovery (Part 4)

| Queue row (exec) | Event | Action | Result | Status |
|---|---|---|---|---|
| 130 | l07-timeout-001 | HubSpot checked (0 tasks), replayed twice | Replay 1: 200 `created`. Replay 2: 200 `skipped_exists`. HubSpot: exactly 1 task. Contact 612449266389 was created at 1:05 PM by the original run (`contact_new: false` on replay): a partial write, safe to replay because both steps are idempotent | resolved |
| 115, 117, 120 | l07-bad-token-001 to 003 | Token restored, replayed 3 s apart | 200 `created` x3, one contact 612449190639 (`contact_new` true, then false, false). HubSpot: exactly 3 tasks | resolved |
| 122 | unparsed (l07-bad-json-003) | Nothing to replay | Sender must fix and resend | discarded |
| (not queued) | l07-race-001 | Deleted 1 of 2 duplicate tasks manually in HubSpot | Race Test now has 1 task | n/a: no alert caught it |

Screenshots: `Screenshots/recovery-curl.png`, `Screenshots/timeout-replay-hubspot.png`, `Screenshots/bad-token-hubspot.png`, `Screenshots/race-cleaned-hubspot.png`, `Screenshots/review-queue-resolved.png`.

## Workflow exports

- `labs/n8n-demo-webhook/l07-safe-writeback.json` (17 nodes, no tokens)
- `labs/n8n-demo-webhook/l07-error-handler.json` (no tokens)

All open items closed. Queue: Parse JSON error_message cleared after exec 122; that row's placeholder text is a known artifact of the first run.
