# Okta story bank

Short, interview-ready entries beyond the two one-pagers (`outreach-story.md`, `qualified-story.md`). Labels as in `numbers.md`: measured, estimated (recall), projected, context. Data was not kept after leaving Okta, so most figures are estimated.

| Story | Interview question it answers |
|---|---|
| Outreach sequence automation | "Walk me through something you built" |
| Qualified AI SDR free trial redesign | "How have you worked with AI agents?" |
| Font size A/B test | "Show me measured impact" |
| Oktane invite sequence program | "Tell me about cross-functional work" / "How did you measure results?" |
| Outreach newsletter and enablement | "How have you used AI to give people easier access to information?" |

---

## Font size A/B test

**Problem:** High-volume inbound follow-up sequences used by BDRs and SDRs defaulted to 10pt font, which rendered tiny in inboxes and worse on mobile. Spotted it by sending test emails to myself.

**What I did:** Self-initiated. Ran an A/B test on the contact-us follow-up sequences (highest intent): half of leads got 10pt, half got 12pt, identical content. About one month, about 3,000 emails per arm. Wrote an executive summary, shared it in Slack and on a team call.

**Result:**
- Reply rate about 3% to about 6-7%; positive reply rate also rose (estimated, recalled; data not kept)
- Leadership signed off on making 12pt standard; applied to all new inbound sequences, alongside a full refresh of the inbound library

**Who benefited:** Every BDR and SDR using inbound sequences, and the prospects reading them.

**Ownership:** Me: spotted the issue, designed and ran the test, analyzed, presented. Leadership: approved the rollout.

**Ready for:** "Was it significant?" Roughly 90 vs 180-210 replies on about 3,000 sends each. A difference that size is far beyond chance (about 6 standard errors).

**Confirmed version (Dec 7):** about 3,000 sends per arm, reply rate about 3% to about 6-7%. Replaces the older "~2,700 sends, 3x" and "1.1% to 4.2%" versions; resume to match in Lesson 10.

**Method:** Outreach's native A/B test feature: added a second copy of each email step (12pt) inside the same sequence, and Outreach split recipients evenly between the versions automatically. Same sequence, same timing, same content, so font size was the only variable.

---

## Oktane invite sequence program

**Problem:** Oktane, Okta's annual flagship user conference, is a multi-million-dollar investment and a top priority for marketing and the field. Reps needed a fast, consistent way to invite customers and prospects.

**What I did:** Led the Outreach side for about two Oktanes. Worked for weeks with event marketing and SDR leadership on messaging, target segments and channel mix (email, LinkedIn, calls). Built about 10 sequences a year across enterprise, commercial, SMB, strategic and public sector; customers vs prospects; Okta vs Auth0; plus edge cases (for example free tickets for customers). Ran stakeholder review, built the sequences, then trained reps virtually on when and how to use them.

**Measurement:** Matched the Salesforce Oktane registrant report against the list of everyone sequenced, with UTMs on registration links as a secondary signal (not foolproof, since reps sometimes register attendees themselves). Tracked sends, opens, replies, meetings and registrations.

**Analysis-driven change:** Reviewed prior years' 10+ sequences by usage, reply rate and meetings. Cut the sequences reps did not use and invested in the heavily used ones.

**Result:**
- About 20,000 contacts sequenced; about 100-200 registrations, against a total goal of about 3,000 (estimated)
- Reps got standardized invites with minimal manual work

**Who benefited:** Field reps (AEs, SDRs, BDRs), event marketing, SDR leadership.

**Ownership:** Me: Outreach program lead, cross-functional process, builds, rep training, attribution, analysis. Event marketing: event content and promotion. SDR leadership: messaging input and targeting priorities.

**Do not claim:** a pipeline figure. Any pipeline number would rest on assumed opportunity rates and deal sizes. If asked: "Registrations were our KPI; pipeline attribution sat with marketing."

**Link to the Outreach automation story:** this hand-built, ~10-sequence annual package is exactly the work the build script was designed to speed up.

---

## Outreach newsletter and enablement program

**Problem:** Outreach reporting was hard to read, and reps and managers had no easy view of platform changes or what was working.

**What I did:** Ran a monthly Outreach newsletter for about 220 AMER BDRs, SDRs, SDR managers and marketing partners: platform and strategy changes, top sequences by meetings, month-over-month email and call volume, reply and answer rates, team and segment performance. Built the first issue by hand as the template, then used Gemini to draft later issues from Outreach CSV exports, the template and a prior issue.

Part of a broader enablement program: about six in-person Outreach trainings over a year (about 20 new BDRs and SDRs each, with live demo), plus online enablement, wikis and documentation.

**Result:**
- Each issue went from about 2 workdays to about half a day with Gemini (estimated)
- About 80% open rate (newsletter platform tracking; open rates are inflated by mail privacy features, so treat as supporting)
- SDRs, BDRs and frontline managers said they used it; managers discussed it on team calls

**Who benefited:** About 220 reps and managers got performance data without digging through Outreach reporting.

**Cut (Dec 7):** "20% faster adoption" and "40% fewer errors" have no defensible method; removed from the story and from the resume in Lesson 10. Keep: about 120 new reps trained in person, about 220 newsletter recipients. Training feedback score not recalled.
