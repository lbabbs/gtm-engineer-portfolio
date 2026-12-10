# Lesson 10: Okta deck v1

Started: 2026-12-08
Module 2: Safe writes, failures and your Okta story

**Goal:** Turn the Lesson 9 Outreach one-pager into a 7-8 slide case-study deck (problem in numbers, architecture, before and after, how I'd build it today), present it in a 10-minute recording, and update the resume so it tells the same story with the same labeled numbers.

**Required evidence:** Okta deck v1, a 10-minute recording, the updated resume.

**Source of truth for facts and numbers:** `docs/lesson-09/` (`outreach-story.md`, `numbers.md`, ownership table, `system-sketch.png`). Not the program PDF's Lesson 9 figures.

**Stays out:** about 20% of meetings, 5-10 hours a week saved, Google Sheet log, Gemini/Cloud Functions as Built, the 8% Qualified meeting rate, the Oktane pipeline estimate.

Files:
- `trace.md`: this log
- `deck-outline.md`: action titles and bullets per slide
- `okta-deck-v1.pdf`: exported deck
- `today-design.png` (+ source): the rebuild-today diagram
- `recording-link.md`: unlisted deck recording and teach-back links
- `resume-changes.md`: each resume change and its source

## Step 0: Setup
- [x] Created `docs/lesson-10/` and this trace
- [ ] Interview-coach playbook facts synced to Lesson 9
- [x] HubSpot 2FA set up (carry-forward from Lesson 8; closed Dec 9)

## Condensed lesson (Dec 8)
Lukas chose to condense: skip to the outline and deck. Claude drafts `deck-outline.md`; deck built after Lukas approves. Teach-back and whiteboard steps deferred.

## Step 1: Teach-back (2 min, no notes)
Prompt: "What did you build at Okta, what did others own, and how would you build it today?"

Time stopped:
Stall points:
Numbers fumbled:

## Step 2: Today design (whiteboard)
(to fill: diagram saved as `today-design.png`, mapped to Mini 1 nodes)

### Checkpoint 1
1. Why is the approval before the build and not after?
2. A rep double-clicks submit. What stops a second sequence?
3. The build fails on call 9 of 19. What does the requester see, what does ops see, and what does a retry do?
4. What does this design fix that the original tool could not, in one sentence?

Answers: (to fill)

## Step 3: Deck outline
Drafted Dec 8 in `deck-outline.md` (7 slides + 1 backup). v2 adds on-slide detail (AMER volume, ~400 requesters, build details, Mini 1 results). Approved Dec 8 with changes: refresh projection parked, requesters standardized to ~400, Google Cloud block reframed as scoped and solved through the director's sponsorship (also updated in lesson-09 numbers, outreach-story, model-answers).

## Step 4: Slides
Built Dec 8 as a Claude Slides artifact: https://claude.ai/artifact/BPdFVvfBcVZZXFg3WM4BZp (8 slides, speaker notes on each). Layout checked in a local render: no overflow. Final v1 saved Dec 9: `okta-deck-v1.pdf` (rendered from the live deck with fallback fonts; the deck's own PDF export uses the exact fonts) and `deck-source/` (deck.json, deck.css, slides).

Cold review run Dec 9 (fresh agent, no context): 32 findings, 10 questions. Logged in `cold-review.md`; triage pending with Lukas.

## Step 5: 10-minute plan
(to fill: time budget per slide, rehearsal time)

## Step 6: Recording
Deferred (Dec 9): Lukas is prioritizing training progress over interviews; he expects to present a different project by the time he interviews actively. Record when interviewing starts.

## Step 7: Recording review
- Ownership language:
- Labels spoken:
- Stays-out list respected:
- Step 1 stall points resolved:
- Total time:

## Step 8: Resume
`resume-changes.md` (Dec 9): 7 bullets and Skills, each traced to lesson-09 sources. Applied: rebuilt as an editable Word file (only a PDF existed), saved privately in `notes/resume/` with a PDF export.

Resume review Dec 9 (3 fresh agents): updated v2 beat the original 7.5 to 5 head-to-head; both scored 6/10 solo on shared positioning gaps. See `resume-review.md`.

### Checkpoint 2
New Outreach and A/B bullets sent for review: (to fill)

## Acceptance tests
| # | Test | Result |
|---|---|---|
| A1 | Deck structure | Pass: 7 slides + backup, problem in numbers, before, architecture, results, limits, today |
| A2 | Ownership | Pass: ownership legend on slide 4, backup table split Built/Ran/Others owned/Prototype |
| A3 | Numbers | Pass: every number labeled and traced to lesson-09/numbers.md; stays-out list respected |
| A4 | Today design | Pass: request ID, validation, approval before build, ledger check, failure path |
| A5 | Explain | Not run (whiteboard checkpoint skipped in condensed lesson) |
| A6 | Recording | Deferred: recording |
| A7 | Teach-back | Deferred: teach-back |
| A8 | Resume | Pass: Outreach bullet matches deck; A/B ~3,000 per arm, ~3% to ~6-7%, no 3x; 20%/40% gone; old Qualified volume gone |
| A9 | Public safety | Pass: no colleague names, internal IDs or screenshots; resume (phone number) kept in gitignored notes/ |

## Status
Done Dec 9. 10-min recording and teach-back deferred by decision, not failed.
