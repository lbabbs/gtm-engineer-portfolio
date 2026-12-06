# Lesson 8: Replay gate, runbook, Mini 1 (Lab 9 part 2)

Workflow: `L08 safe writeback` (n8n Cloud, production URL `/webhook/l08-demo-request`)
Error workflow: `L07 Error Handler`
Supabase tables: `processed_events` (new), `review_queue`, `error_log`

Goal: replay 20 events with zero duplicate contacts or tasks, close the L07 same-instant race with a processed-events ledger, and package Mini 1 (diagram, runbook, demo, tests).

## Step 0: Housekeeping

| Item | Result | Decision |
|---|---|---|
| Task properties recheck in 248104418 | Not available in UI: Settings > Properties > Select an object, search "task" returns no results (account `gtm-training-sandbox`) | Subject line (`L06 follow-up {event_id}`) stays the task key. `processed_events` ledger enforces uniqueness. Carry-forward closed |
| n8n Starter decision (trial ends ~Dec 6) | Pending | Decide by Dec 5 |
| Optional L05 exec IDs | Skipped unless time allows | |

Evidence: `screenshots/task-properties-check.png`

Side note: HubSpot requires 2FA on this account from Dec 23, 2026. Set it up before then.

## Checkpoint 1 (concepts)
1. Why did the contact hold but the task didn't in the L07 race?
2. Why claim after Upsert Contact instead of first?
3. Claim exists but Create Task timed out: why review, not skip?

Answers:
1. **Contact vs task.** The upsert looks and writes in one step, so it finds the existing contact and updates it instead of creating a new one. HubSpot enforces "only one" through the unique `external_id`. For the task, my workflow's search enforced "only one." Both searches ran at the same time, both found no task (the search index lags), and both went on to Create Task, so I got 2 tasks.
2. **Claim after Upsert Contact.** First answer: so a bad token fails at Upsert Contact before we spend a claim. Corrected: if the claim came first and Upsert Contact then failed, a `claimed` row would be left for an event that wrote nothing. The replay would hit "claimed but not completed" and go to review instead of replaying cleanly. Upsert is safe to repeat and doesn't need protecting. Claim right before the step that isn't safe to repeat (Create Task).
3. **Timeout after claim.** n8n gave up before HubSpot replied, so the outcome is unknown: either the task was created or it wasn't. Running Create Task again could make a duplicate if the task exists. Skipping could lose the lead if it doesn't. So the event goes to the review queue, a person checks HubSpot, and then either marks the ledger row `completed` (task exists) or releases the claim and replays once (no task).

## Step 1: processed_events table
- Created with SQL (primary key on `event_id`, status check, grant to service_role). The key icon on `event_id` confirms the primary key.
- Uniqueness test: two `test-1` rows were accepted (claimed_at 23:55:30 and 23:55:54 UTC). Suspected cause: the two values weren't identical (for example, a trailing space typed in Table Editor). Length check not run. The primary key was proven by behavior later: every repeat in the replay gate and both races hit the key and was ignored.

Evidence: `screenshots/step1-two-test-1-rows.png`

## Steps 2-4: Claim, Claimed?, Mark Completed, already-claimed branch
Workflow duplicated from `L06 safe writeback` as `L08 safe writeback`, webhook path `l08-demo-request`.

Path: Upsert Contact -> **Claim Event** -> **Claimed?**
- true (row inserted, this run owns the event) -> Search Task -> No Task Yet? -> Create Task -> **Mark Completed** -> Respond 200 Accepted
- No Task Yet? false (task already existed) -> **Mark Completed 2** (task_id from Search Task) -> Respond 200 Accepted
- false (event already in ledger) -> **Get Claim** -> **Already Completed?**
  - true -> **Response Skipped** (200, `skipped_ledger`)
  - false -> **Queue: Claim Open** -> **Write review_queue (claim)** -> **Respond In Review** (202, `in_review`) -> Stop and Error

| Node | Setting | Why |
|---|---|---|
| Claim Event | POST `/rest/v1/processed_events?on_conflict=event_id`, header `Prefer: resolution=ignore-duplicates,return=representation`, full response on, On Error: Stop Workflow | New event returns 1 row, repeat returns []. Supabase down = no task (fail closed) |
| Claimed? | `$json.body.length` equals 1 | 1 = this run owns the event |
| Queue: Claim Open | failure_type `claim_open`, failed_node `Claim Event`, write_outcome `unknown`, error_message names the original exec | Reviewer opens the original run first |
| Respond In Review | 202 before Stop and Error | Caller gets a clean reply, run still fires the alarm |

Evidence: `screenshots/step4-canvas.png`

Step 4 path tests:
| Path | Event | Expected | Actual |
|---|---|---|---|
| 1 New | l08-step4-001 | created, ledger completed | 200 `created`, contact 612228122342 `contact_new: true`. Pass |
| 2 Completed repeat | l08-step4-001 | 200 skipped_ledger | 200 `skipped_ledger`, task_id 433709905630. Pass |
| 3 Open claim (manual row, exec `manual-test`) | l08-step4-open | 202 in_review + queue row | 202 `in_review`, reason `claimed_not_completed`. Queue row: failure_type `claim_open`, failed_node `Claim Event`, error_message names `manual-test`. Pass |
| 3 Recovery | l08-step4-open | HubSpot 0 tasks, delete row, replay created, replay skipped_ledger | 200 `created`, then 200 `skipped_ledger` (task_id 433738479309). Pass |

HubSpot after all paths: Step4 Test contact has exactly 2 tasks (`L06 follow-up l08-step4-001`, `L06 follow-up l08-step4-open`). Zero duplicates.

Evidence: `screenshots/step4-terminal.png`, `screenshots/step4-queue-row.png`, `screenshots/step4-hubspot-tasks.png`

Step 4 concept notes (reviewed with instructor):
- Deleting the ledger row was right because HubSpot had 0 tasks for that event, so nothing was done and releasing the claim lets one clean replay run. It would be wrong if HubSpot already had the task: deleting the row would let the replay create a duplicate. Then the fix is to set the row to `completed` with that task's ID.
- Respond In Review comes before Stop and Error because Stop and Error ends the run. Placed first, the caller would get a generic 500 "Error in workflow" and might resend. Placed after, the caller gets a clear 202 and the run is still marked failed, so the Error Handler logs it.

## Step 5: Replay gate (20 events x 2)
| Pass | Events | Contacts expected | Tasks expected | Contacts actual | Tasks actual | task_action | Result |
|---|---|---|---|---|---|---|---|
| Before | none | 0 | 0 | 0 | 0 (search `l08-evt`, 6:33 PM) | | Pass |
| Pass 1 | 20 (18 people) | 18 | 20 | 18 | 20 | 18 `contact_new: true`, 2 `false` (evt-019, evt-020 = Maria, James); 20 `created` | Pass |
| Pass 2 (replay) | same 20 | 18 | 20 | 18 | 20 | 20 `contact_new: false`, 20 `skipped_ledger` | Pass |
| Ledger check | | | | | | completed = 20 | Pass |

Counts after each pass and the ledger check were confirmed in n8n, HubSpot and Supabase (not screenshotted).

> Required evidence met: 20 events replayed, zero duplicate contacts, zero duplicate tasks, every repeat blocked by the ledger.

Every contact_id in Pass 2 matches Pass 1, and evt-019/evt-020 return the same IDs as evt-001/evt-002 (612615087851, 612674939627). Upsert updated, never created.

Evidence: `screenshots/before-tasks.png`, `screenshots/replay-pass1.png`, `screenshots/replay-pass2.png`, `screenshots/replay-pass2-task-ids.png` (20 `skipped_ledger`, each with a distinct task_id)

Step 5 concept notes (reviewed with instructor):
- `skipped_exists` (L06) means HubSpot's search found the task. `skipped_ledger` (L08) means the database refused a second claim, so the search and Create Task never ran. The reply value proves which guard stopped the repeat.
- No 60-second wait: the ledger is a Postgres table that is consistent the moment a row is written. HubSpot's search index lags a few seconds behind writes, which is why L06 needed the wait and why the L07 race duplicated.

## Step 6: Race rerun (L07 test that duplicated)
Two copies of the same event sent at the same instant (`curl ... &`, twice).

| Run | Copy A | Copy B | Tasks created | Result |
|---|---|---|---|---|
| L07 baseline (l07-race-001) | 200 created | 200 created | 2 | Fail (duplicate) |
| l08-race-001 | 202 `in_review` | 200 `created`, contact 612705305274 `contact_new: true` | 1 | Pass |
| l08-race-002 | 202 `in_review` | 200 `created`, contact 612669603574 `contact_new: true` | 1 | Pass |

- Both runs: the second copy reached Claim Event while the first was still running, so its insert was ignored, Get Claim found `status = claimed`, and it went to review with a 202. No second `created` in either run.
- Task count taken from the replies (one `created` per event). HubSpot not checked separately.
- Queue rows for both `in_review` copies: resolve as "Duplicate copy during race. Original completed (created reply in same pair). No replay."

Evidence: `screenshots/race-rerun.png`

## Step 7: Timeout after claim, Mini 1 tests

### 7a. Timeout after claim (l08-timeout-001)
Create Task timeout set to 150 ms.

| # | Reply | What happened |
|---|---|---|
| 1 | 500 Error in workflow | Claimed, Create Task timed out, queued (Queue: Create Task) |
| 2-3 | 202 in_review | Ledger row `claimed`, so repeats went to review, no second create |
| 4 | 500 Error in workflow | Claim released, but the 150 ms timeout was still live, so Create Task timed out again and re-claimed |
| 5-7 | 202 in_review | Row `claimed` again, repeats held in review |

HubSpot: Timeout Test L08 has 0 tasks after all 7 sends. Even with a recovery misstep, every repeat went to review and nothing duplicated.

Recovery (HubSpot had 0 tasks, so release the claim): Timeout option deleted from Create Task, published, ledger row deleted.
- Replay 1: 200 `created`, contact 612673920715
- Replay 2: 200 `skipped_ledger`, task_id 433765001974
- End state: 1 task. Queue rows for l08-timeout-001 resolved.

Evidence: `screenshots/timeout-attempts.png`, `screenshots/timeout-recovered.png`

### 7b. Missing email (l08-noemail-001)
- 400 `rejected`: "Need event_id, external_id, valid email address, non-empty name, and intent of demo, pricing, or trial". Rejected by the If node before Upsert Contact or the claim, so no contact and no ledger row.

### 7c. Expired token (l08-badtoken-001)
- Bad HubSpot credential on Upsert Contact: 500 Error in workflow, queued from Upsert Contact.
- Real credential restored, replayed once: 200 `created`, contact 612698309369 `contact_new: true`.
- The replay returned `created`, not `in_review`, which proves no ledger row was left behind. The claim sits after the upsert, so a failure there never claims the event. Safe to replay without a HubSpot check: nothing was written.

Evidence: `screenshots/noemail-badtoken.png`

## T7: Runbook cold read
A fresh Claude agent with only `runbook.md` and `diagram.png` answered "A row in processed_events is stuck at claimed. What do I do?" correctly: confirm with the stuck-claims query, find the queue row, check HubSpot first, complete the claim if the task exists, otherwise fix the cause, release the claim and replay once, then resolve the queue row.

Gaps it found, fixed in the runbook: no HubSpot search steps, no SQL for complete and release, "release" never defined, no curl template, no reason for the 5-minute threshold, no path for a stuck claim with no queue row, claim-open logging to error_log not stated.

## Acceptance tests
| # | Test | Pass condition | Exec ID | Result |
|---|---|---|---|---|
| T1 | Pass 1, 20 events | 18 contacts, 20 tasks, 20 ledger rows completed | replayer run 1 | Pass |
| T2 | Pass 2 replay | 20 skipped_ledger, counts unchanged | replayer run 2 | Pass |
| T3 | Same-instant race | HubSpot shows 1 task | l08-race-001, l08-race-002 | Pass (1 created + 1 in_review each) |
| T4 | Timeout after claim | Repeat in_review; after recovery 1 task | l08-timeout-001 | Pass |
| T5 | Missing email | 400, no contact, no ledger row | l08-noemail-001 | Pass |
| T6 | Expired token | Queued, no ledger row; replay gives 1 task | l08-badtoken-001 | Pass (replay `created`, not `in_review`) |
| T7 | Runbook cold read | Fresh reader resolves "row stuck at claimed" | fresh agent, runbook + diagram only | Pass: check HubSpot first, complete if task exists, release and replay once if not |
| T8 | Teach-back | Mini 1 end to end in 2 min, no notes | self-graded | Done (per Lukas) |

## Failures and fixes
| Step | Failure | Cause | Fix |
|---|---|---|---|
| Step 7a | Replay after releasing the claim timed out again (500) | Timeout option still on Create Task (not removed or not published) | Remove the Timeout option, Publish, release the claim again |
| Step 1 | Two `test-1` rows accepted despite primary key | Likely a hidden space in one value | Not re-tested; key proven by replay and race behavior. Lesson: the key must be the exact same string, which is why Edit Fields trims event_id |

## Mini 1 packet
- Diagram: `diagram.png` (source `diagram.svg`)
- Runbook: `runbook.md` (passed T7 cold read)
- Demo: `demo.mp4` (6 min 44 s walkthrough with narration: diagram, Pass 2 replay with 20 `skipped_ledger`, same-instant race `l08-demo-001` with 1 created + 1 in_review, review_queue)
- Tests: T1 to T8 above

## Open items
- [x] Recheck custom task properties in portal 248104418
- [x] Same-instant race duplicates tasks (closed by processed_events ledger, T3)
- [x] Runbook line: queue write failure leaves the event only in n8n Executions (7 days)
- [ ] n8n trial ends ~Dec 6: upgrade to Starter or move to self-hosted Community Edition (workflows exported)
- [x] Demo recorded (`demo.mp4`). Optional: cut a 1-minute version to match the Lab 9 spec
- [ ] Confirm review_queue timestamp column name for the runbook open-rows query
- [ ] Optional: claim-age check so race copies skip review (runbook known limit)
- [ ] Optional: L05 exec IDs (invalid-02, invalid-03, restored-valid-01)
