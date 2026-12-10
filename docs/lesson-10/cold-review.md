# Lesson 10: cold review of Okta deck v1

Run Dec 9, 2026 by a fresh agent with no project context, prompted as a skeptical GTM Engineering hiring manager. Input: the 8 slide screenshots and slide HTML (with speaker notes). 32 findings, 10 follow-up questions, verdict.

Status key: Open / Fix / Keep (with reason) / Needs Lukas

## Findings

| # | Slide | Sev | Finding | Status |
|---|---|---|---|---|
| 1 | S1 | High | "Got it adopted by the team building Okta's internal AI platform" conflicts with S8 ("in progress", "Not reached"): sponsorship and handoff, not adoption | Fixed: "sponsored for integration" |
| 2 | S1, S5 | High | "Proven in production" unsupported: no count of production builds or time in use | Fixed: "used in production" |
| 3 | S5 | High | AMER saving labeled projected though the candidate ran it in AMER | Fixed: "if every AMER request ran through it" |
| 4 | S6 | Med | Cloud access "solved through the director" but still in progress at departure | Fixed: "found a path through the director" |
| 5 | S8 | Med | "Pitch, director sponsorship and script handoff: Ran (me)" folds the director's decision into the candidate's row | Fixed: row split |
| 6 | S5 | Med | "High point" box is mostly the director's actions and future state ("so any team could") | Fixed: "Next step: scaling it" |
| 7 | S7 | Med | "What it fixes" states outcomes of a system that doesn't exist | Fixed: "What this design prevents" |
| 8 | S7 | Med | "Proof" overstates a sandbox project; "Mini 1" unexplained | Fixed: training reference removed; described as a lead-to-CRM workflow |
| 9 | S4, S8 | Med | "Built using Claude": deck doesn't show what the candidate understood or decided | Open |
| 10 | S8 | Low | "API discovery... Built (me)": investigation, not a build | Fixed: Ran |
| 11 | S3 | Low | "Laid the foundation for automating copy and review later": nothing built on it | Open |
| 12 | S1 | Low | "Self-initiated" with no supporting detail | Open |
| 13 | S5 | High | ~45 hrs/month is the biggest number and the most hypothetical; assumes other regions adopt with the same times | Keep: labeled projected, math shown |
| 14 | S1, S3, S5 | High | ~30 to ~10 minutes has no method; it's recalled, and the slide should say so where the number appears | Open |
| 15 | S3 vs S5 | High | 30-minute baseline excludes copy work, but the 10 minutes includes preparing copy: before and after measure different work | Fixed: baseline excludes copy; 10 min defined |
| 16 | S3 | Med | "20-minute step" contradicts the 30-minute headline on the same slide | Fixed: 30-minute build |
| 17 | S3 | Med | ~90% fit has no basis; the other 10% isn't addressed | Open |
| 18 | S2 | Med | "2-4 builders" vague; why didn't other regions use it | Open |
| 19 | S2 | Med | 2-week SLA never tied to an outcome | Open |
| 20 | S2 | Low | ~1,000 sequences and ~400 requesters don't connect to the outcome | Open |
| 21 | S7 | Low | 20 replayed events is a small sample for "proof" | Open |
| 22 | Arc | High | Problem is the queue and visibility; result is builder minutes. Nothing shows turnaround improved | Fixed: turnaround ~5 to ~2 working days, estimated, on S5 |
| 23 | Arc | High | No timeline: when built, how long in production, how many sequences built | Fixed: built Jul-Aug 2026, ~5 requests in first 2 weeks (S5 detail) |
| 24 | S7 | Med | Slide does too much for a 10-minute slot | Keep: detail by request |
| 25 | S4 | Med | Too dense; engineering details | Keep: detail by request |
| 26 | S4, S6, S7 | Med | Undefined jargon: OAuth, reply threading, Postman, n8n, ID-keyed ledger, fail fast/rollback | Keep: detail by request; simplify when spoken |
| 27 | S6 | Med | Four paragraphs of small text; notes name three limits, slide shows four | Keep: card 4 trimmed |
| 28 | S6 | Med | Google Docs first appears here; "wrong owner" conflicts with S4 "sets owner automatically" | Fixed: Google Doc export on S4; config errors on S6 |
| 29 | Pacing | Med | Seven content slides, three dense; results slide has the least evidence | Open |
| 30 | S1 | Low | Four-line headline front-loads the adoption claim | Fixed with #1 |
| 31 | S5 | Low | "The high point" frames a sponsorship pitch as the peak of an engineering case study | Fixed with #6 |
| 32 | S7 | Low | "Fits the AI platform plan" adds new scope; why n8n if engineers were moving it to Google Cloud | Open |

## Hardest follow-up questions
1. How many sequences did the script build in production, over what dates, and how many were AMER requests you'd have hand-built anyway?
2. How did you measure 30 and 10 minutes? Does the 30 include copy prep?
3. If it ran in AMER production, why is the AMER saving projected?
4. Did requester turnaround change at all? How do you know?
5. Walk me through the refresh-token handling and what happens when a call fails between creating a step and linking its template. What did you write or decide yourself?
6. Where were the OAuth credentials stored? Did security or IT know a script was writing to production Outreach?
7. Why didn't EMEA and APJ builders use it before you left?
8. "Adopted": what has shipped? Would the director confirm your role?
9. Who built the 10% outside the three formats? Why not make the step pattern configurable?
10. Your redesign's only evidence is a 20-event sandbox test. What breaks first at 150 requests a month, and how would you know?

## Verdict (reviewer)
Shows a real, self-started API automation with honest limits and a clear ownership table: enough to earn a technical deep-dive round. Would not survive a skeptical panel as presented, because impact rests on one remembered estimate and a 45-hour projection. Biggest risk is credibility: "adopted" and "proven in production" on the cover are contradicted by the backup slide.

## Decisions (Dec 9)
- Keep references to leaving Okta out of the deck; rollout status stays honest ("Not reached", projections labeled).
- No training-program names (Mini 1) on slides; describe the lead-to-CRM workflow in plain terms.
