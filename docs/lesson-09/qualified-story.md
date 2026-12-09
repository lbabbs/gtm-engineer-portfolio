# Qualified AI SDR: inbound free trial form fill lead follow-up redesign (Okta, 2025): STAR outline

Labels as in `numbers.md`. Focus: one program (inbound free trial form fills). Other Qualified programs get one line at most.

## STAR outline

**Situation** (context)
- Okta set out to move inbound lead follow-up from human BDRs to Qualified's AI SDR, starting late 2024 / early 2025. New technology, little team experience, so every program ran as a pilot and expanded only after it proved out and leadership signed off
- Legacy free trial flow: a workforce identity or customer identity free trial form fill added the lead to a Salesforce campaign, and an Outreach trigger enrolled them in a fixed 5-step sequence sent from the Salesforce owner's mailbox (usually the mapped SDR). Every lead got the same emails; one sequence per product line; a lead could be enrolled only once
- Legacy baseline from Outreach: about 10% reply rate, about 45% of replies positive, so about 4.5% of leads replied with interest (estimated)
- Volume: about 5,000 free trial sign-ups a month in Commercial AMER (estimated)
- Many form fills were not real buying intent (people looking for support, form mistakes) but still went to humans

**Task**
- Redesign free trial follow-up so an AI SDR writes a personalized 5-email chain per lead, using account, contact and activity context, and prove whether it beats the legacy Outreach sequence

**Action:** I owned the campaign design, prompts and content in Qualified. I turned our SDR playbook into prompt instructions that used each lead's own data, then trained the AI by reviewing hundreds of emails against a clear bar: reads like a human wrote it, every line has a purpose, under 200 words, one clear call to action. I ran the pilot with weekly reviews with the SDR leader. When the AI fumbled replies, I recommended handing every reply to a human, and leadership adopted it.

**Result:** Reply rate rose from about 10% to 12%, and positive replies from about 45% to 50% of replies, so about a third more interested replies per lead, with every email personalized (estimated, early pilot). I presented the data, and we expanded the program to more segments and regions.

**Limits:** It took a long ramp-up and hours of review every week to get the emails good enough for real prospects.

**Today I'd build it as:** a formal evaluation setup: a written rubric and a fixed test set scored automatically, so prompt changes could be checked in minutes instead of by hours of manual review.

**Supporting facts (for follow-up questions)**
- Who else was involved: marketing ops built the Salesforce routing and lead flow into Qualified, and QA'd my campaigns. Everything inside Qualified was mine
- Context sources: Qualified's own AI plus Salesforce fields enriched by 6sense and Clay, web activity, prior engagement (form fills, ad interactions, email activity)
- Hundreds of generated emails reviewed across campaigns; quality bar: human-sounding, every line has a purpose, under ~200 words, clear reason and one call to action, no invented claims or off phrasing
- Emails sent as Ollie (Okta) and Alex (Auth0), labeled as an AI SDR persona so the human takeover on reply made sense
- Junk form fills: keyword filter on the free-text reason field misrouted real buyers who mentioned "support"; never reliable. Lesson: needs intent classification, not keywords

**Also (one line):** moved contact-sales follow-up and outbound marketing event invites (previously sent manually by SDRs per event) to Qualified.

## Ownership

| Piece | Who | Status | How you'd prove it |
|---|---|---|---|
| Qualified platform and its AI | Qualified (vendor) | Others owned | |
| Salesforce to Qualified connection, lead routing, free trial Salesforce campaign | Marketing ops | Others owned | |
| Contact enrichment (6sense, Clay) | Marketing ops | Others owned | |
| Qualified campaign design and build | Me | Built | |
| Prompt, context rules, cadence, persona and industry voice | Me | Built | |
| AI SDR training: SDR standards encoded in prompts, test-review-feedback loop per campaign, hundreds of emails reviewed | Me | Ran | |
| Campaign QA | Marketing ops | Others owned | |
| Weekly reviews with the SDR leader (presented performance, changes, launches) and sign-off requests | Me | Ran | |
| Reply handoff decision (AI to human on reply) | Me (recommended; leadership approved) | Ran | |
| Reply handoff configuration (Salesforce owner mapping) | Marketing ops | Others owned | |
| Junk form-fill keyword filter (in Qualified) | Me | Built; piloted, not reliable | |
| Pilot performance analysis: weekly findings to my team and managers, issue escalation, SDR feedback | Me (shared readout with the team; leadership took it up the chain) | Ran | |
| Expansion decision | Team decision after I presented the data | Others owned / Ran | |
| Human follow-up after replies | SDRs and BDRs | Others owned | |

## Numbers
See `numbers.md`.
