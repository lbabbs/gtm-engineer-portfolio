# Lesson 16 trace: Agent or workflow?

Program v12.3 with the Dec 16 addendum, Module 4. Design lesson: no build, no live systems.

Evidence required: decision memo with a rules, LLM or agent call for each of 3 use cases.
- Decision memo: [decision-memo.md](decision-memo.md)
- Worked example: [qualified-worked-example.md](qualified-worked-example.md)

## Build log
| Step | Status | Notes |
|---|---|---|
| 0. Starter files | Done | Claude |
| 1. The ladder, explained | Done | 3 of 3. Read Claude Academy "One request, a workflow, or an agent" (replaced Anthropic's 2024 "Building effective agents", now optional), n8n Agents vs chains, n8n Human review for tools |
| 2. Qualified worked example | Done | Overall call: a workflow with two LLM steps (emails, first-design replies), not an agent. Reply change moved the approval boundary, not the path |
| 3. Pick 3 use cases | Done | B (buyer intent), C (account brief), H (missing industry and employee count) |
| 4. Write the memo | Done | Claude filled context lines at his request; all reasoning lines his, each reviewed once or twice. Final typo pass by Claude |
| 5. Cold review | Done | 10 findings: #3, #9, #10 accepted, 7 rejected as out of scope. H changed to rules only; Claude rewrote H to match at his OK, keeping his write-rule reasoning. Decision rule permissions sentence written by Claude, accepted by Lukas |
| 6. Explain check and wrap-up | Done | |

## Use case menu (Step 3)
B is required. Pick two more, or bring your own if the answer isn't obvious. Make your call on each before discussing it.

| # | Use case | What arrives |
|---|---|---|
| B | Buyer intent (required, feeds Mini 2): work out what a demo-request message is really asking for | One free-text field, sometimes blank |
| C | Give an SDR a cited one-page account brief before a first call | Account name and domain |
| F | Decide what to do when a target account appears to have hired a new CISO | A news link of unknown age |
| G | Match an inbound lead to the right existing account | Email domain and typed company name, which sometimes disagree |
| H | Fill in missing industry and employee count on an account | Account name and domain, with sources that may conflict |

Changed Dec 16 for the addendum: A (region and size assignment), D (24-hour alert) and E (call transcript extraction) removed because their answers are too obvious. G and H added.

## Cold review findings (Step 5)
| # | Finding | Accept or reject | What changed, or why not |
|---|---|---|---|
| 1 | H: depends on the sync skipping blanks, but that change has no owner, no test and no fallback if it never ships | Reject | Out of scope: build detail for the spec and build lessons (17-20), not a call-level memo |
| 2 | H: the refresh (source field plus date) contradicts "trigger on blank" and "source wins"; unclear whether a refresh touches source-owned values | Reject | Out of scope: build detail for the spec and build lessons (17-20), not a call-level memo |
| 3 | H: two fields with a known lookup path could be a fixed workflow with one LLM extraction step, not an agent; open-ended cost | Accept | H drops the agent: enrichment covers most accounts and the fallback sources (company site, LinkedIn) are fixed, so the model has no next step to pick |
| 4 | C: no fabrication, citations and domain checks are prompt instructions; the only rule after is a format check, not a check that sources support claims | Reject | Out of scope: build detail for the spec and build lessons (17-20), not a call-level memo |
| 5 | C: "needs approval if unsure of company" has no mechanism; workflow goes straight to the SDR, no deadline before the meeting | Reject | Out of scope: build detail for the spec and build lessons (17-20), not a call-level memo |
| 6 | B: 95/100 and 1/100 need labeled ground truth; junk and support queues aren't sampled on a defined schedule | Reject | Out of scope: build detail for the spec and build lessons (17-20), not a call-level memo |
| 7 | B: no handoff for a new person with no owner, a failed Salesforce lookup, or an LLM label outside the allowed set | Reject | Out of scope: build detail for the spec and build lessons (17-20), not a call-level memo |
| 8 | H: industry is a picklist and employees a number, but sources give free text and ranges; most company pages have no date; review has no owner or deadline | Reject | Out of scope: build detail for the spec and build lessons (17-20), not a call-level memo |
| 9 | Summary promises human control the details don't deliver (C row, H row); reason column lists mechanisms, not reasons | Accept | Summary human-control column trimmed to match the details (Claude, at his OK) |
| 10 | Decision rule ignores write access, reversibility and cost; restates the agent definition instead of a test; H metric only samples accounts enrichment later covers | Accept | Decision rule gets a permissions sentence, set separately from rules / LLM / agent |

## Acceptance tests
| # | Test | Pass condition | Result |
|---|---|---|---|
| T1 | Worked example | Trigger, what it could do and human control points filled. All 6 steps labeled. Nothing claimed that Lesson 9 says others owned. | Pass: labels settled on draft 4, marketing ops credited for routing and QA |
| T2 | Three calls | Buyer intent plus two use cases whose answer isn't obvious. One clear call each, made by Lukas before any discussion. | Pass: first calls logged before discussion; C and H changed to agent steps after review |
| T3 | Simplest option considered | Each call says why not something simpler and why not something more autonomous. | Pass |
| T4 | Not all the same | The 3 use cases cover at least 2 different calls. | Pass: B LLM step, C agent step, H rules only |
| T5 | Autonomy limits | Each use case lists what runs on its own, what needs approval and what is blocked. No external send or owner change without approval. | Pass: no use case can send or write on its own; writes only by the workflow after checks |
| T6 | Cold review | A fresh Claude session attacked the memo. Every finding accepted or rejected with a reason. | Pass |
| T7 | Flip test | Given one changed fact per use case, you keep or change the call and say why. | Pass: B and C pass (B with a better follow-up than the fix); H partial, explained |
| T8 | Explain from memory | Workflow vs agent, tools, autonomy limits, and "was it deterministic, or did AI make decisions?" for Qualified. | Pass: Q1 and Q2 pass, Q3 and Q4 pass with fixes |

## Help and first-try record
| Check | Passed first try? | Help given |
|---|---|---|
| Step 1 checkpoint | Yes, Q2 and Q3 with a fix | Q3's answer was partly given away beforehand (Claude explained that limits can be enforced outside the prompt) |
| Step 2 worked example | No, 5 drafts | Hints on 4 labels, then both table labels explained on request. He settled emails and replies as LLM steps himself after the path vs output contrast. Claude condensed section 5 and fixed wording at his request |
| Step 4 memo | B and C revised once each after review | Claude flagged gaps with questions. At his request Claude applied three suggested edits to C (tools as the real block on page instructions, confirm company from its own site, concrete example of more autonomy) and the "unclear" label to B |
| Explain check (T8) | Q1, Q2 yes; Q3, Q4 with fixes | None during the check |

## Checkpoint answers
(your words, then the model answer)

**Step 1**
- Q1, three Claude calls in a fixed order (classify, draft, check). Mine: workflow, because the steps are fixed and known ahead of time. Pass.
- Q2, Claude gets a CRM search tool and decides whether and how often to search. Mine: the path is no longer fixed, each step depends on the previous result, so an agent makes the decision at each step; the risk is a wrong decision that compounds. Also asked what it was trying to find. Pass with a fix: say who decides. Control of the next step moved from the workflow to the model. Giving it that control is a design choice, so first ask whether a fixed lookup would do. Limits that contain the risk: a maximum number of steps, read-only tools, a human check before any write.
- Q3, "never change the account owner" and a message asking to reassign to Dana. Mine: enforce it mainly in the tools, with the prompt as an extra safeguard; deny the request and send it to a review queue. Pass with a fix: name the mechanism. The agent has no tool that can write Owner, and its Salesforce user has no permission to edit it, so the change is impossible even if the model is fooled. The prompt only makes the refusal cleaner. Log every attempt.

**Step 2**
- Why sending the emails without approval was acceptable but the replies weren't. Mine: the emails were tested and approved before launch, the replies were not. Pass with a fix: replies also couldn't be tested the same way, because prospects could ask anything. The less you can predict the input, the less a step should do without approval.
- Was handing every reply to a human right at the time. Mine: yes, an immediate fix that went back to a process that already worked, and it bought time to build the human in the loop version. Pass.
- Personalized vs agentic. First said the emails were agentic because each one differed; corrected himself: the model decided what to say, not what to do next.
- Carried into use case B: a separate limit for real buyers marked as support, and where unsure messages go.

**Step 3: first calls, made before any discussion**

| Use case | Call | Who picks the next step (mine) | Confidence |
|---|---|---|---|
| B. Buyer intent | Rules + LLM step. Form parsed, LLM reads the message and Salesforce context, decides what the prospect wants, filters junk, passes real requests to the mapped salesperson | Rules. Same steps for every prospect | Medium high |
| C. Account brief | Rules + LLM step. Meeting event in Salesforce triggers it, LLM reads the meeting notes and researches the company online from its domain, returns a one-page brief, a rule saves it with sources and sends it to the SDR | Rules. Same workflow for every event | High |
| H. Missing account data | Rules + LLM step. Account created with empty fields triggers it, LLM researches industry and employee count online with sources, disagreements go to human review, otherwise Salesforce is updated | Same steps each time. The only variation is the LLM research | Medium high |

**Step 3: second look at the research step** (after a hint: walk through a large public company and a 40-person startup)
- Mine: change it to agentic. If the company is hard to identify, the AI has to decide whether to gather more, conclude there is little information, or say it can't be certain. A rule can decide when there is enough, using an outline of the information to fill in. Pass for C, with a fix: the reason is that the model decides what to do next, not that the input and output vary, since that is true of any LLM step. The outline also needs a hard limit on searches, for when the information doesn't exist.
- H, simpler first source. Mine: enrichment services. Pass.
- H, when that isn't enough. Mine: rules set the source of truth, and AI research is accepted only at a certain confidence level. Pass with a fix: base the rule on evidence (source, date, two sources agreeing), because a model's own confidence score isn't reliable. Didn't say whether the AI part is an LLM step or an agent.
- H, Lesson 15 contract. Mine: the enrichment tool owns Employees. Pass on ownership. Missed the consequence: Employees is Always, so the next sync can overwrite this workflow's value.
- H, LLM step or agent. Mine: an agent, because it has to decide while researching how best to find the information. Pass. Keep its limits tighter than C's, since it only needs two fields.
- H, writing without fighting the sync. Mine: Fill if blank, or a new Salesforce field that this workflow owns. Both reasonable. Fill if blank protects existing values from this workflow, but not this workflow's value from the Lesson 15 sync, which is still Always. The Lesson 15 sync also has no check for a blank source value (read from the workflow export, not tested).

**Step 6: flip test (T7)**
- B, the system also has to look up the company, check customer status and pick one of three teams, depending on the message. Mine: no change, rules plus an LLM step; the checks can be identified ahead of time and are Salesforce fields. Pass with a fix: it stays a workflow only if the LLM's label picks the branch and rules run the lookups. If the right checks vary too much to script, the model is choosing its next step and it becomes an agent. Follow-up, his: customer status is a Salesforce field kept current by a Flow on opportunity create and close, so a rule reads it after the LLM labels intent and routes to the right team. Pass, stronger than the fix: the lookups don't depend on the label at all.
- C, SDRs only want employee count, industry and latest funding from a paid database. Mine: no LLM or agent at all, just pull the fields. Pass.
- H, enrichment misses 40% and the queue gets 300 a week. Mine: bring the agent back. Partial: the volume does justify automating the fallback, but the sources are still the fixed two (company site, LinkedIn), so his own reasoning gives an LLM step, not an agent. After a hint he didn't follow ("what"), Claude explained it: volume changes whether to automate, not how; the sources are the same two, so it's an LLM step.

**Step 6: explain check (T8), from memory**
- Q1 workflow with an LLM step vs agent. Mine: the workflow's path is set except one step where an LLM makes a judgment, then the path continues; in an agent the model picks the next step and makes several decisions that vary by case. Pass. Fix: the examples were asked for (B buyer intent, C research step).
- Q2 what stops C from emailing a prospect when a page tells it to. Mine: it has no tools that send email, so even if it tries it can't. Pass. Add the why: a prompt instruction can be overridden by text on the page; a missing tool can't.
- Q3 Qualified, deterministic or AI decisions. Mine: deterministic, a workflow with an LLM step, not an agent; it followed the workflow until the LLM read Salesforce and wrote emails from the prompt and campaign context. Pass with a fix: "deterministic" is wrong for the whole system. The path was fixed, but the LLM wrote the content, so the emails weren't deterministic. Lead with the reply change: the LLM first answered replies unchecked, and he moved every reply to a human.
- Q4 new case, AI merging duplicate accounts. Mine: a rules workflow; which record survives (created first, most recent activity) should be criteria the organization sets, not AI judgment, since humans would review AI decisions anyway. Pass with a fix: right on survivor rules. Two parts were missing: finding the duplicates (exact domain match is a rule; "Acme Inc" vs "ACME Corporation" may need an LLM step to propose matches), and the permission: a merge can't be undone, so it needs human approval whatever finds the match.

## What broke
