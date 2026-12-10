# Lesson 10: resume changes (draft v1)

Scope: Marketing Automation Specialist, Revenue Operations (Okta, Sep 2024 - Sep 2026) bullets and Skills. Every new number traces to `docs/lesson-09/numbers.md`. The resume file itself stays out of this public repo (it holds a phone number).

| # | Current bullet | Problem | Proposed bullet | Source |
|---|---|---|---|---|
| 1 | Built a workflow automation pipeline to programmatically generate Outreach sequences and templates via REST API, using Google Cloud Functions as middleware to connect Gemini Enterprise to the Outreach API, cutting manual buildout time | Describes the piloted version, not what was built | Built a Python tool using Claude that creates complete Outreach sequences through the Outreach API, cutting builds from ~30 to ~10 minutes and request turnaround from ~5 to ~2 days; secured sponsorship from the Director of Marketing AI Strategy to integrate it into Okta's internal AI platform | outreach-story.md, numbers.md |
| 2 | Defined and executed the GTM AI roadmap for an AI-powered personalization engine, owning strategy through rollout and adoption, and increasing inbound reply rates through speed-to-lead gains | Overclaims ownership (routing, rollout, expansion were others' or team decisions); speed-to-lead has no before/after | Redesigned inbound free trial follow-up so Qualified's AI SDR wrote a personalized 5-email chain for ~5,000 monthly sign-ups; owned campaign design, prompts and content, lifting interested replies from ~4.5% to ~6% of leads in the pilot and earning expansion to more segments and regions | qualified-story.md, numbers.md |
| 3 | Engineered AI SDR workflows on the Qualified platform, building personalization prompts across free-trial, contact-us, and post-webinar triggers at roughly 25,000 emails per month | 25,000/month volume sidelined in Lesson 9; channel list unverified | Moved contact-sales follow-up and outbound event invites from manual SDR sends to Qualified's AI SDR; recommended routing every reply to a human after reviewing AI responses, which leadership adopted | qualified-story.md |
| 4 | Ran a continuous A/B testing program across the SDR motion, including a formatting experiment over ~2,700 sends, and operationalized winning treatments that lifted reply rates 3x | Old figures (2,700, 3x); "continuous program" not supported | Designed and ran a font-size A/B test on inbound contact-us sequences (~3,000 sends per arm) that roughly doubled reply rates (~3% to ~6-7%); leadership made 12pt the standard for new inbound sequences | story-bank.md |
| 5 | Partnered directly with sales development leadership to prioritize tooling and process improvements, leading change management for a global MarTech consolidation that increased operational efficiency | Not reviewed in Lesson 9; no defensible result | Needs Lukas: keep as is, or replace with Oktane: Led Outreach invite sequences for Oktane, Okta's flagship conference, for two years, building ~10 sequences a year with event marketing and SDR leadership for ~20,000 contacts | story-bank.md |
| 6 | Developed and presented executive-level funnel dashboards, delivering strategic insight to leadership on platform performance and coverage decisions | Vague; no result | Ran a monthly Outreach performance newsletter for ~220 AMER reps and managers; used Gemini on Outreach exports to cut each issue from ~2 days to ~half a day | story-bank.md |
| 7 | Delivered a global enablement program for 200+ reps, accelerating tool adoption 20%, and authored the SOPs that reduced user errors 40% | 20% and 40% have no method | Trained ~120 new SDRs and BDRs on Outreach in ~6 in-person sessions and wrote the SOPs and documentation for the AMER org | story-bank.md |
| S | Skills: "Gemini Enterprise Agents" | Ties to the piloted project | "Gemini" (used for the newsletter work) | story-bank.md |

Proposed order: 1 (Outreach), 2 and 3 (Qualified), 4 (A/B), 5, 6, 7.

Status (Dec 9): applied. Row 5 replaced with the Oktane bullet; turnaround kept in row 1. Built as `notes/resume/Lukas_Babbs_Resume_2026_Updated_v2.docx` plus a PDF export (gitignored, not in the public repo). One page, original layout.

## Round 2 (Dec 9, after the three-agent review)
- Header: added "New York, NY" and github.com/lbabbs (contact info on two lines)
- Summary: repositioned as "GTM Engineer with 5+ years at Okta, from enterprise SDR to Revenue Operations..."; dropped the duplicate $15M line (still in the SDR role)
- Outreach bullet: "developed with Claude", "Outreach REST API with OAuth"
- Skills: "AI Agents" added; LeanData removed; SQL, Zapier and Clay kept (Lukas: used SQL and Zapier; Clay in active use in training)
- Additional Involvement: intramural club dates "(2022–2026)"
- Job locations stay "San Francisco, CA" (where the work happened)
- Deferred: a Projects section; full resume rebuild planned after the training program, adding portfolio projects (Clay, n8n, SQL, Salesforce)

## Round 3 (Dec 9, after the round 3 review)
- "SalesNavigator" changed to "LinkedIn Sales Navigator" (skills and SDR bullet)
- Font test bullet: "(10pt vs 12pt)"
- Summary: "Salesforce CRM"
- "ADDITIONAL INVOLVEMENT" made a full section heading
- San Francisco SPCA dates: "(2023–2026)"

## Round 4 (Dec 9)
- Removed ADDITIONAL INVOLVEMENT (SPCA volunteer, Okta intramural club)
- Added PROJECTS: "GTM Engineering Portfolio, self-directed, November 2026 – Present, github.com/lbabbs" with one bullet on the lead-to-CRM workflow (n8n, HubSpot, Supabase ledger, error workflow, review queue; 20 replayed events, zero duplicates, sandbox-tested)
- Skills (GTM Tech): added HubSpot, n8n, Supabase
- Job-scoring / interview-feedback pipeline left off: not finished yet (Lukas, Dec 9). Add when built.
- Still one page; wording tightened, not type size

## Round 5 (Dec 9)
- Projects entry renamed "Independent GTM and AI Projects"
- Added bullet: personal finance dashboard built with Claude (Nov 30 to Dec 3, 2026): live brokerage and credit data through MCP connectors, daily snapshots, 5-40 year net worth scenarios, AI-written weekday market brief emailed by a scheduled agent; used daily. Source: Lukas's technical summary (Claude wrote the code; Lukas owned direction, requirements, design and data). No balances, holdings or account names on the resume.
- To keep one page (wording only): summary shortened (dropped the Python tool / AI SDR clause, both covered in bullets); lead-to-CRM bullet tightened; Skills label "AI:"; "Speed-to-Lead"
- Skills: added MCP

## Round 6 (Dec 9, after round 4 review)
- Lead-to-CRM bullet: "(form webhook to one HubSpot contact and task)"
- Skills: added "LLMs"
- Projects date line: middle dots replaced with "|" for cleaner parsing
- Final for now: stop review rounds; track response rate vs the original resume

## Round 7 (Dec 9, after the external LLM review)
- Email, LinkedIn and GitHub are now clickable links (mailto and https) in both the Word file and the PDF
- n8n bullet: "upsert deduplication"; wording tightened to stay one page

## Where the resume lives
- Working copy: `notes/resume/` in this repo (gitignored)
- Lukas's copy: ~/Documents/Resumes/ (PDF only), updated after every change. The editable Word file lives only in notes/resume/. Original kept there as Lukas_Babbs_Resume_2026.pdf.
