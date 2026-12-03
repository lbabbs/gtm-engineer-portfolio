# Lesson 06: Safe writeback trace (Lab 2, in progress)

Workflow: `L06 safe writeback` (duplicate of the L04/L05 workflow, L05 evidence left untouched)
Flow so far: Webhook → Edit Fields → If → (true) Upsert contact → [Search task → No task yet? → Create task: in progress] / (false) Response 400
Test URL: https://lbabbs.app.n8n.cloud/webhook-test/l06-demo-request
HubSpot portal: 248104418 (test account the service key belongs to)
Date run: 2026-11-30

## Keys used in this workflow

| Key | Type | Used for | Where it lives |
|---|---|---|---|
| `external_id` | Identity key (who) | One person = one contact | Custom contact property `external_id`, unique values required |
| `event_id` | Event key (what happened) | One event = one task | Inside the task subject: `L06 follow-up {event_id}` |

Why the task key lives in the subject: this HubSpot account does not offer custom task properties, so the fallback is a deterministic subject built only from `event_id`. Search and create both read `task_subject` from Edit Fields so the text always matches.

## Step 0: Reject events with a missing event_id (carry-forward from L05 valid-05 / exec 34)

| Test | Payload | Exec ID | If branch | Result |
|---|---|---|---|---|
| A | event_id missing | 46 | false | pass |
| B | event_id = "" | 47 | false | pass |
| C | valid event, event_id = l06-test-c | 48 | true | pass |

Edit Fields changes:
- `event_id` = `{{ ($json.body.event_id ?? '').trim() }}`. The L05 fallback to `$execution.id` is gone, so a missing ID can no longer be replaced by a different value on every run.
- `person_id` (built from email) replaced with `external_id` = `{{ ($json.body.external_id ?? '').trim() }}`. Email is a weak identity key.
- New field `task_subject` = `L06 follow-up {{ ($json.body.event_id ?? '').trim() }}`

If node conditions (all joined with AND):
1. `$json.email` matches regex `^[^\s@]+@[^\s@]+\.[^\s@]+$`
2. `$json.name` is not empty
3. `$json.intent` matches regex `^(demo|pricing|trial)$`
4. raw `$('Webhook').item.json.body.event_id` exists (catches a missing field)
5. cleaned `$json.event_id` is not empty (catches "" and spaces only)
6. `$json.external_id` exists
7. `$json.external_id` is not empty

Reject response updated to list every rule (event_id, external_id, email, name, intent) and to return the cleaned `event_id`. Retest with test A still to do.

### Bugs found and fixed in Edit Fields
- `event_id` returned `L06 follow-up l06-test-c`: the subject prefix had been put in the event_id field. The reject response showed `"event_id":"L06 follow-up "`.
- Prefix then removed from the wrong field: `event_id` and `task_subject` were swapped.
- `event_id` returned `" l06-test-c"` with a leading space. The space sat outside `{{ }}`, so `.trim()` could not remove it. Text outside `{{ }}` is literal.
- Lesson: the key must be exactly the same string every time. One extra space makes a different key and breaks duplicate detection.

### Test URL note
Tests B and C first returned 404 "webhook not registered". The test URL accepts one call per click of Execute workflow. Same front-door failure as in L05.

## Step 1: HubSpot prep

- Contact property `External ID` (`external_id`, single-line text, unique values required) created in portal 248104418.
- First attempt was made in the wrong HubSpot account (see Step 2, error 2).
- Custom task properties: not offered in the account checked. That check was also in the wrong account, so recheck in 248104418. L06 keeps the subject-line fallback either way.

## Step 2: Upsert contact

The L05 node `contacts/search` (read-only lookup) was converted to `Upsert contact`:
- POST `https://api.hubapi.com/crm/v3/objects/contacts/batch/upsert`
- Auth: Header Auth, `HubSpot Service Key (Test)`
- `idProperty: external_id`, maps email, firstname, lastname from Edit Fields
- Replaces L05's search then create pattern for contacts with one call, so there is no gap between check and write.

| Run | Event | Result |
|---|---|---|
| Error 1 | l06-test-c | 403: service key missing `crm.objects.contacts.write`. Fixed by adding that scope only (sensitive scopes not added). |
| Error 2 | l06-test-c | 400: `external_id` not accepted as a unique property. Cause: property had been created in a different HubSpot account. Fixed by creating it in portal 248104418. |
| Run 1 | l06-test-c | Created contact (output not captured; creation proven by run 2 timestamps) |
| Run 2 (replay) | l06-test-c | `new: false`, contact id `610194448109`, `createdAt` 2026-12-01T02:38:29.664Z, `updatedAt` 2026-12-01T02:38:30.618Z, `external_id` = l06-ext-test. Same contact updated, not duplicated. pass |

Runs were done with Execute step on the node, so they have no execution IDs. Timestamps are UTC (6:38 PM PT on Nov 30).
Evidence: `step2-upsert-run2.png`

## Steps 3 to 5: built and verified for one event
- Step 3: `Search Task` (`tasks/search`, `hs_task_subject` EQ `task_subject`, limit 1). First run: `total: 0`.
- Step 4: If `No task yet?` (`$json.total` equals 0). true → Create Task, false → Respond 200 Accepted (skip, still reply).
- Step 5: `Create Task` (`POST /crm/v3/objects/tasks`), subject = `task_subject`, associated to the contact from `Upsert Contact` (associationTypeId 204).

### Finding: duplicate task (total: 2)
- Replay of test C returned Search Task `total: 2`: two tasks titled `L06 follow-up l06-test-c` on Maria.
- The two tasks were created 4 minutes apart, so this was not search index lag (lag is seconds).
- Likely cause: Create Task was run directly with Execute step a second time. Execute step runs only that node, so it skips Search Task and the If check upstream. Manual testing bypassed the duplicate guard.
- The replay itself behaved correctly: 2 is not 0, so it went to false and created nothing.
- Fix: deleted one task in HubSpot. Rule going forward: after the first test, test write nodes through the full workflow, never with Execute step.
- Evidence: `step5-replay-skip.png`
- Replay after cleanup (test C via test URL, 10:50 PM PT): No task yet? → false (1 item) → Respond 200 Accepted. Create Task did not run. Maria has exactly 1 task. pass

## Step 6: Reply reports what happened
Respond 200 Accepted body now returns `event_id`, `external_id`, `contact_id`, `contact_new` and `task_action` (`created` if Create Task ran in this execution, else `skipped_exists`). Each reply works as a log line.
Test C replay (10:53 PM PT): `{"status":"accepted","event_id":"l06-test-c","external_id":"l06-ext-test","contact_id":"610194448109","contact_new":false,"task_action":"skipped_exists"}` pass
Evidence: `step6-reply.png`

## Step 7: Test data
`labs/n8n-demo-webhook/events-l06.json`: 20 events (l06-evt-001 to 020), 18 people. Events 19 and 20 reuse the external_id and email of events 1 and 2 (same person, new submission).

## Step 8: Replay (production URL, L06 replayer, 1 event per 1.5 s)

| Pass | Time (PT) | Events | contact_new true | Contact IDs | task_action | HubSpot contacts | HubSpot tasks | Result |
|---|---|---|---|---|---|---|---|---|
| Pass 1 | 11:11 PM | 20 accepted | 18 (events 19, 20 false) | evt-019 → 610307991265 (same as evt-001), evt-020 → 610289710779 (same as evt-002) | 20 tasks created (search `l06-evt` = 20) | 22 total, unfiltered (18 new + 4 earlier test contacts) | 23 total, unfiltered | pass |
| Pass 2 (replay) | 11:14 PM | 20 accepted | 0 (all false) | identical to pass 1 for all 20 events | 0 new tasks (count unchanged) | 0 new (all 20 contact IDs identical to pass 1) | 23 total (unchanged) | pass |

Pass 2 ran 3 minutes after pass 1, well past the search index lag.

Task check (11:19 PM PT): HubSpot Tasks search `l06-evt` = **20 tasks**, each associated to the right contact (e.g. Maria Lopez, James Chen, Priya Patel). The 3 other tasks in the account are earlier test tasks (including Maria's `l06-test-c`).

**Required evidence met: replay of 20 events created zero duplicate contacts and zero duplicate tasks.**
Before (11:09 PM PT): contacts with External ID containing `l06-ext-0` = 0.
Evidence: `before-contacts.png`, `replay-pass1.png`, `replay-pass1-hubspot.png`, `replay-pass2.png`, `tasks-l06-evt-20.png`
Workflow exports: `labs/n8n-demo-webhook/l06-safe-writeback.json`, `labs/n8n-demo-webhook/l06-replayer.json`

## Failures collected for L07
| Step | Failure | Who produced it | Fix |
|---|---|---|---|
| Step 0 | 404 webhook not registered | n8n front door (test URL used up) | Click Execute workflow before each call |
| Step 2 | 403 missing scope | HubSpot (token valid, not allowed) | Add `crm.objects.contacts.write` |
| Step 2 | 400 property not unique | HubSpot (validation error) | Create the property in the right portal with unique values |
| Step 5 | Duplicate task created | Me: Execute step on Create Task skipped the search guard | Delete duplicate, test writes through the full workflow |

L07 follow-up: these were joined by the 4 injected failures (401, malformed JSON, duplicate race, timeout) in [docs/lesson-07/failures.md](../lesson-07/failures.md).

401 vs 403: 401 = "who are you?" (bad or missing token). 403 = "you are not allowed to do this" (valid token, missing scope).

## Concept notes (Part 1)
- Same person, new submission (evt-019, ext-001): upsert updates Maria, search finds no task for evt-019, a task is created. End state: 1 contact, 2 tasks.
- Contacts are not keyed on email because people change emails and use more than one.
- If tasks were keyed on external_id, Maria's second form fill would find her first task and skip, so the rep never hears about it. One person can have many tasks, so the task key must identify the submission.
- Search before create has a gap, and HubSpot search lags a few seconds behind writes. Two copies of the same event arriving seconds apart can both create. Space out replays now; unique key or processed-events ledger later (L07/L08).
- Whiteboards 1 to 4: `whiteboard/board-1.png` to `board-4.png`.

## Open items
- [ ] Retest test A to confirm the new reject message
- [ ] T4 check: Maria (l06-ext-001) and James (l06-ext-002) each show 2 tasks
- [ ] Recheck custom task properties in portal 248104418
- [ ] Optional carry-forward: Exec IDs for invalid-02, invalid-03 and restored-valid-01 in `docs/lesson-05/trace.md`
- [ ] n8n trial ends about Dec 6: decide on Starter
