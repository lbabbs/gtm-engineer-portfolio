# Lesson 10: resume review (Dec 9, 2026)

Three fresh agents, no project context, run in parallel. Reviews 1 and 2 each saw one resume, unlabeled. Review 3 saw both blind as "A" (original) and "B" (updated v2). Perspectives: skeptical GTM Engineering hiring manager, recruiter 7-second skim, ATS.

## Scores

| Review | Resume | Overall | Hiring manager | Recruiter | ATS |
|---|---|---|---|---|---|
| 1 (solo) | Updated v2 | 6 | 5 | 6 | 7 |
| 2 (solo) | Original | 6 | 5.5 | 6 | 6.5 |
| 3 (head-to-head) | Original (A) | 5 | 4 | 6 | 5 |
| 3 (head-to-head) | Updated v2 (B) | 7.5 | 8 | 7 | 7 |

Verdict (review 3): send the updated version. Its bullets have baselines, scope and outcomes that hold up to questioning; the original's "3x", "20%", "40%" and "defined the GTM AI roadmap" do not. The original PDF also has a parsing defect: it was edited after export, so stream-order parsers drop the current role's company and dates to the end of the document.

## Shared weaknesses (all three reviews)
- Positioning: summary says "GTM Strategy and Operations professional"; "GTM Engineer" appears nowhere in the top third
- No location in the header; NYC filters and recruiters can't place him
- No GitHub or portfolio link to prove building
- Skills listed with no bullet behind them: SQL, Clay, Zapier, LeanData, Attribution
- Missing common GTM Engineer keywords: n8n, HubSpot, webhooks, REST API, LLM, AI agents, enrichment, lead routing
- "(2022–Present)" for the Okta intramural club conflicts with the Okta end date
- No current activity after September 2026

## Updated-version findings (review 1, key items)
- "Built a Python tool using Claude": unclear whether Claude wrote it or runs inside it
- "secured sponsorship": approved, not integrated (accurate; expect the question)
- "~5 to ~2 days": a 20-minute saving doesn't obviously explain a 3-day drop; needs the prioritization explanation ready
- Font-size A/B doubling replies will draw skepticism; know the original font size (10pt) and the split method
- Heavy use of "~" lowers confidence; drop it where the number is exact
- Review 3 suggests borrowing true keywords from the original: REST API, serverless/integration terms, "Agents"

## Status
Triaged Dec 9: see resume-changes.md (Rounds 2-6). Resume considered final for now.

## Round 3 (Dec 9): round 2 resume, one fresh agent, same prompt

| Overall | Hiring manager | Recruiter | ATS |
|---|---|---|---|
| 6.5 | 6 | 6.5 | 7 |

Up from 6 (round 1, solo). Gains: NYC location, GitHub link, "GTM Engineer" summary, "REST API with OAuth" on the first bullet.

Remaining findings (key items):
- Only one bullet is clearly a build; Salesforce, SQL, Clay, Zapier have no bullet behind them (planned: post-training rebuild with projects)
- Python tool: no usage volume or production status; "developed with Claude" invites "what did you write?"
- Turnaround ~5 to ~2 days attributed to a 20-minute saving; font test doesn't name the control size
- "~" on nearly every number; "~6-7%" range
- "SalesNavigator" misses exact-match searches for "Sales Navigator"
- "Additional Involvement" styled as a subheading; may merge into Skills
- Header says New York but "San Francisco SPCA (2023–Present)"
- Missing keywords: CRM (the word itself), webhooks, enrichment, LLM, n8n, HubSpot

## Round 4 (Dec 9): resume with Projects (n8n workflow + finance dashboard), one fresh agent, same prompt

| Overall | Hiring manager | Recruiter | ATS |
|---|---|---|---|
| 6.5 | 6 | 6.5 | 7.5 |

ATS up 0.5 (HubSpot, n8n, Supabase, MCP, CRM now present). Overall flat at 6.5.

Key findings:
- Same core gap: Okta bullets mix built, recommended and campaign ops; integration never shipped; Clay, Zapier, SQL backed only by skills and certificates
- Projects are portfolio/personal: n8n workflow is sandbox-tested and one month old; finance dashboard is off-topic for GTM
- Font-size 2x lift questioned on causation (deliverability, rendering, timing), not noise
- Missing keywords still: webhooks, LLM, enrichment, lead routing, data hygiene
- Projects line "Self-directed · November 2026 – Present" may parse as a job; middle dots can break date extraction

## Round 5 (Dec 9): final resume, external LLM review pasted by Lukas (same concept, fresh context)

| Overall | Hiring manager | Recruiter | ATS |
|---|---|---|---|
| 7.5 | 7 | 8 | 8 |

Would advance for GTM Engineer roles focused on sales workflow automation, RevOps or AI-assisted campaigns; would hold for senior or founding roles needing production CRM integrations or a Clay-heavy stack.

Consistent with rounds 1-4: verify what shipped and who maintained it; make metrics reproducible (request counts, cohorts, attribution rule for $15M+); Clay, SQL, Zapier backed only by skills; enrichment, CRM data hygiene, lead scoring missing.
New: links in the PDF are not clickable; "deduplication" absent as a keyword; n8n project could be easier to find and link directly.
Score spread across reviewers (6.5 vs 7.5 on the same file) shows about one point of reviewer variance.
