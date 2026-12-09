# Lesson 9 cold review

Run Dec 7 by a fresh Claude agent with no project context, given only the two one-pagers and the skeptical hiring-manager prompt. Full report summarized below.

## Findings and decisions

| # | Finding | Page | Decision |
|---|---|---|---|
| 1 | LinkedIn step type: "worked through" vs table "via Outreach support" | Outreach | Fixed: confirmed with support; read-only activation found by testing |
| 2 | Cloud Function labeled "Piloted" though never deployed | Outreach | Fixed: Prototype |
| 3 | Pitch labeled "Built" | Outreach | Fixed: Ran (secured sponsorship) |
| 4 | Run log not mentioned in body | Outreach | Fixed in table; run log existed (build chat) |
| 5 | "I owned everything inside Qualified" conflicts with marketing ops QA | Qualified | Fixed wording |
| 6 | Training and handoff labeled "Built" | Qualified | Fixed: Ran; handoff config owner added as open row |
| 7 | Weekly reviews "Ran" someone's sign-off | Qualified | Fixed: weekly reviews I presented, sign-off requests |
| 8 | Did the tool build sequences for real requests, or only tests? | Outreach | Fixed: used on a handful of real requests in production |
| 9 | 2-week SLA vs 20-minute saving: was build the bottleneck? | Outreach | Answered: see prepared answers |
| 10 | Why does a scripted run take 10 minutes? | Outreach | Answered: copy transfer to the input file, formatting, QA; could be ~5 min; formatter script in progress |
| 11 | What was delivered to the director's engineers? | Outreach | Fixed: full script; engineers moving the runner to the cloud |
| 12 | 30 and 10 minutes: timed or recalled? | Outreach | Kept: recalled, labeled estimated |
| 13 | AI reply rate, n, window, reply definition; data behind expansion if A/B unfinished | Qualified | Answered: leadership was committed; parity was enough to expand. Exact n not available |
| 14 | Meetings, conversion, pipeline, BDR hours absent | Qualified | Open: ~8% of AI SDR leads booked meetings, but conflicts with 5-10% reply rate; reconcile before use |
| 15 | Who configured routing, who decided expansion, which segments | Qualified | Fixed: marketing ops configured; team decision after Lukas presented; more accounts, segments, regions |
| 16 | Placeholders on the page | Qualified | Fixed: enrichment = marketing ops, filter = Lukas, readout = shared, Lukas presented weekly |
| 17 | Confounds: AI persona vs SDR mailbox, weekly prompt changes, handoff change mid-pilot | Qualified | Kept: acknowledge in interview; this is why the eval rubric is the rebuild |
| 18 | Global volume known if Lukas built AMER only? | Outreach | Kept: global figure from team knowledge; label estimated |
| 19 | Projection assumes every request fits a template | Outreach | Fixed: ~90% fit; projection reduced to ~6-12 hrs AMER, ~45 global |

## Hardest follow-up questions
1. How many sequences did the tool build for real requests before you left? Walk one from request to activation.
2. With a 2-week SLA, why automate a 20-minute build step? Where did the other 13 days go?
3. Why does a scripted run take 10 minutes? Timed or recalled?
4. Explain the code: ID chaining, a failure on step 4, token refresh, reruns. What did Claude write that you couldn't?
5. What did you personally deliver to the director's engineers? What blocked the integration?
6. If the A/B readout was unfinished, what numbers justified expansion? Reply rate, n, dates, reply definition, same denominator?
7. What happened to meetings, trial-to-opportunity conversion, pipeline and BDR hours?
8. How do you separate your prompt work from the persona change, mid-pilot prompt edits and the handoff change? How would you check the eval rubric predicts reply rate?

## Prepared answers

**"Why automate a 20-minute step under a 2-week SLA?"** It wasn't the bottleneck day to day, but requests came in batches: quiet days, then a burst from one team or one event. Those bursts forced us to drop other projects to build by hand. The script made bursts cheap, removed repetitive work that kept ops off strategic projects, and was the base for the AI app that would also automate copy and review, where most of the wait was.

**"Why does a scripted run take 10 minutes?"** The API calls take seconds. The time is moving copy from the requester's Google Doc into the input format, checking it, and QA in Outreach afterward. With clean input it is closer to 5 minutes, which is why I started a formatter script to take a raw Doc export and structure it automatically.

**"What justified expanding before the A/B finished?"** The business had made a major investment in Qualified, so the question was how to make it work, not whether to do it. Parity with the legacy sequence, plus personalization for every lead, was enough to scale. My job in the pilot was to find what broke, like reply handling, and fix it before it scaled.

**"How do you separate your prompt work from other changes?"** I can't fully. The persona, weekly prompt edits and the handoff change all moved at once. That is why the rebuild is a fixed test set and rubric: it isolates prompt quality from everything else.
