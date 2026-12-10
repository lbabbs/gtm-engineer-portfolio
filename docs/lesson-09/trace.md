# Lesson 9: Okta story, facts and ownership

Goal: one-page interview stories for the Outreach sequence automation (full STAR) and the Qualified AI SDR program (STAR outline), each with an ownership table and labeled numbers.

Files:
- `story-bank.md`: short entries for the font size A/B test, Oktane program, newsletter and enablement
- `outreach-story.md`: Outreach STAR one-pager, system facts, ownership table
- `qualified-story.md`: Qualified STAR outline, ownership table
- `numbers.md`: every number with source, label and method
- `cold-review.md`: skeptical hiring-manager review and fixes
- Private (gitignored): `notes/outreach-technical-summary.pdf` (build-chat technical summary, contains internal IDs), `notes/okta-facts-raw.md` (raw fact dump)

## Step 0: Housekeeping

| Item | Result | Decision |
|---|---|---|
| n8n trial ends ~Dec 6 | Pending | Starter or self-hosted; both workflows exported |
| Mini 1 demo link | Pending | Add to `docs/mini-01/README.md` |
| HubSpot 2FA | Done Dec 9 | Closed |

## Step 1: Files
Created `docs/lesson-09/` and the private `notes/` folder (added to `.gitignore`).

## Step 2: Source and fact resolution

**Source for the Outreach system facts:** the original August 2026 build chat with Claude. A technical summary was generated from that chat on Dec 5, 2026 and saved privately as `notes/outreach-technical-summary.pdf`. System facts are labeled "from build chat." Public docs use generic names for internal IDs, rulesets, schedules and real sequence names.

### Resolved by the build chat
| Earlier claim | Resolution |
|---|---|
| Script logs completed sequences to a Google Sheet | False for the tool. The only run record is a local log file overwritten each run. Nothing was logged to a Sheet automatically or by hand by this tool |
| Builds a fixed 7-step sequence | Three variants: 3, 4 and 5 emails (7, 8 and 10 steps; 16, 19 and 23 API calls) |
| Returns a link to the finished sequence | Prints the sequence ID and a Done line; Automator shows a macOS notification and writes the log. No link |
| A colleague owned part of the build | Script built by Lukas with Claude. Cloud Function version built and tested with mocks only, never deployed (GCP project creation blocked at the org level). Status: Piloted |
| Lesson 1 answer: "it returned nothing, I checked by name" | Superseded: final version prints the ID and notifies; checking in the Outreach UI is still needed for wrong-account, wrong-owner and formatting problems |

### Business facts (Lukas, Dec 6)
| Question | Answer | Effect on the story |
|---|---|---|
| 1. Adoption | Built and proved end to end in production, independently. Left Okta soon after, before team rollout | Impact numbers are **projected**, not observed. "Saved 5-10 hours a week" cut unless re-derived as a projection |
| 2. Time math | Open: minutes per manual build vs per scripted run | Needed for the projected build-time saving |
| 3. Queue and wait | Requests via form, direct asks or leadership; 2-week SLA; tool never rolled out, so the wait never changed | Say "built to cut the build step," not "cut the wait" |
| 4. Google Sheet | Existed outside the tool: builders pasted each sequence link by hand with team, segment, industry and persona tags. ~1,000 sequences live | Sheet is a manual process I ran, not part of the tool. Auto-logging was part of the Proposed next phase |
| 5. Copy and requesters | Requesters: SDRs, BDRs, AEs, field and product marketers. Copy from requester, SDR manager, copywriter or me; reviewed by me and an SDR manager | Ownership rows filled |
| 6. Version 12 in production | Proven end to end; paragraph spacing confirmation still open | Keep "confirmed: open" unless you remember |

New facts: 400-500 SDRs and BDRs plus AEs; 50-100 requests a month (replaces ~200, conflict); 2-4 builders across AMER, EMEA, APJ; annual fiscal-year refresh of ~100-200 hours, projected to 10-20% with the tool; Proposed integration with the Okta AI team's internal marketing app (AI-drafted copy, approval, script build, link returned, auto-logged to a tagged sheet), in progress when Lukas left.

### Follow-ups (Lukas, Dec 6)
| Question | Answer |
|---|---|
| Build time | ~30 min by hand (excluding copy review and rewrites) vs ~10 min scripted |
| Request volume | Fluctuated: ~100-150 a month globally, ~20-40 in AMER. Replaces ~200 and 50-100 |
| 2-week SLA | Stated team SLA; team aimed to finish faster |
| Origin | Lukas's own idea |

Projected saving: 20 min x 20-40 = ~7-13 hours a month (AMER); 20 min x 100-150 = ~33-50 hours a month (global).

### Final Outreach decisions (Dec 6)
- ~20% meetings figure: cut (source not defensible)
- Origin: Lukas noticed the problem, scoped it, built everything alone, then pitched it to the director of Marketing AI strategy, who sponsored integration into his internal AI marketing app and connected Lukas with his engineering team. Integration in progress when Lukas left

Outreach facts complete.

### Qualified: story choice and facts (Lukas, Dec 6)
Story: free trial follow-up redesign (legacy fixed Outreach sequence to Qualified AI SDR personalized chain). Event invites and contact sales get one line.

| Question | Answer |
|---|---|
| Timeline and rollout | Started late 2024 / early 2025. Pilot on SMB and commercial (1,000 employees or fewer) in AMER and EMEA; expand after proof and leadership sign-off. Did not fully replace Outreach |
| Inputs | Qualified's own AI plus Salesforce fields (enriched by 6sense and Clay), web activity, prior engagement |
| Lukas's work | Full Qualified campaign design and build, prompt, context rules, cadence, persona and industry voice, training by reviewing hundreds of emails, leadership sign-off, weekly SDR leader reviews. Marketing ops built routing and the Salesforce campaign and QA'd the build |
| Sender and handoff | Sent as Ollie (Okta) and Alex (Auth0); replies handed to a human SDR or BDR |
| Baseline | Legacy Outreach: ~60% open, 5-10% reply; also tracked clicks and positive replies |
| Volume | ~5,000 free trial sign-ups a month, Commercial AMER |
| Pivot | AI SDR first handled replies; answers were poor; changed to immediate human handoff |
| Status | Live A/B against the legacy Outreach sequence when Lukas left |
| Extra | Junk form fills (support seekers, mistakes); tried a smart filter in Qualified |

Resolved: earlier note "free trial stayed with humans" no longer applies; free trial ran as a pilot subset.

### Qualified follow-ups (Lukas, Dec 6)
| Question | Answer |
|---|---|
| Results | Early: AI SDR reply rates matched the legacy 5-10% and sometimes beat it, usually narrowly. Directional only |
| Old program numbers | Sidelined (25,000 / 15,000+ / 38 campaigns; 1.1% to 4.2% / 3x) |
| Junk filter | Keyword filter on free-text reason field; misrouted real buyers who mentioned "support"; never reliable |
| Reply handoff | Lukas's recommendation to leadership, adopted. AI persona emails labeled as AI to explain the human takeover |

### Qualified still open
- Interview metric set (in discussion)

## Step 3: System sketch
Hand-drawn, saved as `system-sketch.png` (cropped photo). All 7 boxes present and accurate to the build chat. Added QA of the built sequence under Manual step.

Review notes (Dec 7):
- Missing: dashed failure path (script stops, error in log, "Build failed" notification, partial sequence stays, rerun creates a new one)
- Wording: PATCH makes the sequence "shared" (visible to Okta reps), not "public"
- Outputs: add the run log and the failure notification, not only "Done"
- Optional: Auth box "new refresh token saved back each run"; Limits "no rollback"

## Checkpoint 1
1. What triggered a run, and what was the orchestrator?
2. If the call creating step 5 failed, what was left in Outreach, how would you have known, and what would a rerun do?
3. Name two limits of the tool and the reason for each.

Answers (reviewed against the build chat, Dec 6):
1. Manual trigger: drag a .txt onto an Automator app. No orchestrator; the script runs every call in order.
2. Sequence, steps 1-4, templates and links stay (inactive, private). Status check raises, log gets method/path/status/error body, exit 1, "Build failed" notification. Rerun builds a new full sequence beside the partial one (no idempotency key); partial deleted by hand.
3. Activation manual (`enabled` read-only via API). Local only (GCP project creation blocked; Mac must be on).
Teach-back recording: pending.

## Step 4-5: Ownership and numbers tables
See `outreach-story.md`, `qualified-story.md`, `numbers.md`.

## Checkpoint 2
1. Why does "150 requests a month" belong in the Situation, and why is "45 hours a month" labeled projected rather than saved?
2. Which number is weakest under questioning, and what would you say if pushed?

Answers: (to fill)

## Step 6: Outreach STAR
Final STAR approved by Lukas Dec 7 after rehearsing aloud; in `outreach-story.md`. Changes from his draft: Result reframed as projected (removed "saved 10-20 hours" and "reduced the SLA"), Action expanded with the hard parts, review moved before the build in the rebuild plan.

## Step 7: Qualified STAR
Tightened from Lukas's draft Dec 7: added personalization (the core change), "I recommended" for the reply handoff, pilot scope = commercial (1,000 employees or fewer, includes SMB) in AMER and EMEA, Result adds expansion to more segments based on pilot data (not org-wide). Pending Lukas's read-aloud approval.

## Step 8: Cold review
Run Dec 7 with a fresh agent (no project context). 19 findings: 7 fixed, 2 kept with reasons, 10 open for Lukas. See `cold-review.md`.

## Step 9: Teach-back
Model answers finalized in `model-answers.md` (Dec 8). Recording carried forward to Lesson 10; Lukas is practicing.

## Status
Lesson 9 signed off Dec 8.

## Acceptance tests
| # | Test | Pass condition | Result |
|---|---|---|---|
| A1 | Outreach page | One page: STAR, ownership table, every number labeled | |
| A2 | Qualified page | Same structure as an outline, both tables | |
| A3 | Ownership language | Every "I built" maps to a Built row; no vague "we" in Action | |
| A4 | Context vs impact | Volume, users, SLA appear only as context; hour savings labeled projected | |
| A5 | Pilot handling | Cloud Function absent or labeled Piloted | |
| A6 | Conflicts | Every Step 2 conflict resolved with one number and a source | |
| A7 | Cold review | Run, logged, findings resolved or kept with a reason | |
| A8 | Teach-back | Lab 9 answer in 2 min, no notes | |
| A9 | Public safety | No colleague names, internal IDs, internal screenshots or uncleared figures | |

## Carry forward to Lesson 10 (resume updates)
- Font size A/B: use about 3,000 sends per arm, reply rate about 3% to about 6-7%
- Remove "20% faster adoption" and "40% fewer errors"
- Outreach automation: projected framing, no "saved 5-10 hours a week"
- Qualified: sideline the 25,000 / 15,000+ volume and the old A/B figures

## Failures and fixes
| Step | Failure | Cause | Fix |
|---|---|---|---|
| 2 | Google Sheet log claimed in the program PDF and earlier notes | Sheet was never part of the tool | Removed from "what I built"; open question 4 |
| 2 | "Returns a link" claimed in earlier notes | Memory drift | Corrected from build chat |
| 2 | "Saved marketing ops 5-10 hours a week" in earlier story framing | Tool was never rolled out | Reframed as projected impact |
| 2 | ~200 requests a month vs 50-100 | Two different recollections | Resolved: ~150 global (standardized Dec 8), ~20-40 AMER |
| 2 | ~20% of meetings figure | No defensible source | Cut |
