# Okta deck v1: outline (v2)

Outreach sequence automation case study. 7 slides plus 1 backup, about 10 minutes spoken.
Each slide has **Spoken** (what I say) and **On-slide detail** (smaller text people can read; I don't walk through it).
Facts and numbers from `docs/lesson-09/` (`outreach-story.md`, `numbers.md`, `model-answers.md`) and `docs/mini-01/`. Every number carries its label. Plain language, no internal IDs, names or screenshots.

Still out (disproven or undefendable, not just trimmed): the tool logging to the Google Sheet, the current tool returning a link, "5-10 hours a week saved", "about 20% of meetings", "about 200 requests", Cloud Functions/Gemini as built.
Parked: annual refresh projection (revisit later if it fits the story).

---

## Slide 1: Title (1 min)
**Action title:** I cut Outreach sequence builds from about 30 minutes to 10 by automating them through the Outreach API, then got it adopted by the team building Okta's internal AI platform.
- Spoken: headline, then "built and proven in production; I left Okta before rollout"
- On-slide detail: Lukas Babbs, Marketing Automation Specialist, Revenue Operations, Okta (2026). Self-initiated project. Status: built and proven in production; left Okta before rollout.

## Slide 2: The problem in numbers (1 min)
**Action title:** Every sequence request waited in one small team's queue.
- Spoken: ~150 requests a month, 2-week SLA, ~30 minutes each by hand, bursts around events
- Big numbers (context, estimated unless noted): ~150 requests a month globally | 2-week SLA (stated team policy) | ~30 min per hand build | 2-4 builders
- On-slide detail:
  - AMER: up to ~40 requests a month (estimated)
  - ~400 SDRs and BDRs, plus AEs, could request sequences; requesters also included field and product marketers (estimated)
  - Builders: me for AMER; others for EMEA and APJ
  - ~1,000 live sequences, tracked by pasting each link into a shared sheet by hand (estimated)
  - Requests arrived in bursts around events and launches; requesters had little visibility into status

## Slide 3: Before (1 min)
**Action title:** Building a sequence was 30 minutes of the same clicks every time.
- Spoken: walk the flow, then the insight (90% fit three formats)
- Flow: Request (form or direct ask) -> Copy review -> Hand build in Outreach -> Link pasted into the tracking sheet -> Turn on
- Callout: ~90% of requests fit one of three formats: 3, 4 or 5 emails (estimated). Same shape every time; only the copy changed.
- On-slide detail:
  - Standard 3-email shape (7 steps): Day 1 email + call + LinkedIn request; Day 3 reply email + call; Day 5 reply email + call
  - Each hand build: create the sequence, every step and template, link them, set owner, schedule, sending rules and sharing
  - Copy reviewed for messaging and duplicates with an SDR manager before the build
  - Why automate a 20-minute step under a 2-week SLA: bursts forced other projects to be dropped, the work was repetitive, and it was the foundation for automating copy and review later

## Slide 4: Architecture, what I built (2 min)
**Action title:** A Python script builds the full sequence through the Outreach API in one run.
- Spoken: trigger, input, auth, API calls, output, manual step; point out the failure path and the ownership colors
- Diagram, left to right:
  1. Trigger: drag a text file onto a Mac app (one per format)
  2. Input: sequence name, subject line, email copy
  3. Auth: logs in to Outreach on its own every run (OAuth, token refreshed and saved)
  4. API calls: create sequence -> for each step: create step, create template, link them -> set sharing
  5. Output: a shared, ready-to-launch sequence, a success notification and a run log
  6. Manual: QA in Outreach, then turn it on
- Dashed failure path: script stops, error written to the log, "Build failed" notification; a partial sequence stays in Outreach
- Ownership legend: Built by me / Ran by me / Others owned (email copy from the requesting team)
- On-slide detail:
  - 3 formats: 3, 4 or 5 emails = 7, 8 or 10 steps = 16, 19 or 23 API calls
  - Each call uses the ID Outreach returned from the one before
  - Sets owner, standard sending rules, business-hours schedule and reply threading automatically
  - Checks the email count before any API call, so a bad file builds nothing
  - Built using Claude over about 12 versions; tested every call by hand in Postman against the sandbox first, then moved to production
  - Confirmed the LinkedIn step type with Outreach support; turning a sequence on can't be done through the API, so it stayed a manual click

## Slide 5: After and results (1.5 min)
**Action title:** Proven in production, then sponsored for Okta's internal AI platform.
- Spoken: 30 to 10 minutes, real requests, then the director story (the high point), then the 45-hour projection
- Before vs after: ~30 min -> ~10 min per build (estimated)
- Highlight panel:
  - I pitched it to our director of Marketing AI strategy
  - He sponsored integrating it into his team's internal AI platform for sales and marketing
  - He assigned engineers to move it to the cloud so any team could request and build sequences
  - I handed off the full script and was working with his engineers when I left
- Projected at rollout: ~45 build hours a month globally (projected)
- On-slide detail:
  - Used on a handful of real requests in Outreach production
  - AMER: ~12 build hours a month (projected)
  - Math: ~150 requests (global) or up to ~40 (AMER) x 90% that fit x 20 minutes saved
  - Where the remaining 10 minutes went: preparing the copy and checking the finished sequence; I had started a second script to format copy automatically

## Slide 6: Limits and what testing taught me (1 min)
**Action title:** It worked, but it depended on me and couldn't protect itself.
- Spoken: laptop only, a person in the loop, rerun duplicates; "these gaps became my design brief"
- Main points:
  - Ran on my laptop only
  - A person started every build and turned every sequence on
  - Rerunning a build created a second sequence (happened in testing)
  - Some mistakes only showed up in Outreach itself: wrong account, wrong owner, formatting
- On-slide detail:
  - Why laptop only: running it in the cloud needed Google Cloud permissions my account didn't have. I scoped that during the build and solved it through the director's sponsorship: his engineering team was providing the cloud access when I left. My own cloud version with an upload form was tested but never deployed (prototype)
  - Fail fast: stopped on the first error and logged Outreach's error message; no automatic retry or rollback; partial sequences cleaned up by hand
  - Google Docs plain-text export dropped hyperlinks; tags not set; the tracking sheet still updated by hand

## Slide 7: How I'd build it today (2.5 min)
**Action title:** Today I'd build it as a request-to-sequence workflow with approval, duplicate protection and alerts.
- Spoken: walk the boxes, stress approval before the build and the duplicate check, then the Mini 1 proof
- Diagram, left to right:
  1. Request form submits with a unique request ID
  2. Orchestrator (n8n) validates: required fields, 3, 4 or 5 emails; bad requests go back to the requester
  3. Approval before the build: SDR manager or ops approves in Slack
  4. Duplicate check: request ID looked up in a ledger; already built means return the existing link
  5. Build through the Outreach API; sequence ID saved to the ledger right away
  6. Log and notify: ledger row updated, link sent to the requester, tracker updated automatically
  7. Dashed failure path: review queue plus an ops alert; a retry checks the ledger first
  8. Still manual: turning the sequence on
- What it fixes: no duplicates, no unapproved copy in Outreach, requesters see status, no laptop dependency
- Proof line: same pattern I built and tested in my lead-to-CRM project: 20 events replayed with zero duplicates (sandbox-tested)
- On-slide detail:
  - Mini 1 parts reused: webhook and validation, ledger keyed on a unique ID (Supabase), error workflow, review queue for unknown outcomes
  - Mini 1 results (sandbox): second replay of 20 events skipped all 20; a timeout recovered to exactly one record; an expired token was queued and replayed cleanly
  - Fits the AI platform plan: AI drafts the copy, a person approves, this workflow builds and logs

## Slide 8: Backup, ownership (Q&A only)
**Action title:** What I built, what I ran, and what others owned.
| Piece | Status |
|---|---|
| Build script (3 formats), Outreach API mapping, auth, Mac app trigger, run log | Built (me, using Claude) |
| API discovery: hand-testing every call, LinkedIn step type with Outreach support | Built (me) |
| Production use on real requests | Ran (me) |
| Request triage, copy and duplicate review (with an SDR manager) | Ran (me) |
| QA and turning sequences on | Ran (me) |
| Pitch and director sponsorship; script handoff | Ran (me) |
| Email copy | Others owned (requesting team) |
| Cloud version with an upload form | Prototype (tested, never deployed) |
| Copy formatter script | In progress when I left |
| AI platform integration and cloud hosting | Director's engineers; in progress when I left |
| Team rollout | Not reached |

---
Spoken time: about 10 minutes (1 + 1 + 1 + 2 + 1.5 + 1 + 2.5).
