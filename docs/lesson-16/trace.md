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
| 2. Qualified worked example | Draft 4, nearly done | Lukas settled both labels himself: emails and first-design replies were LLM steps, because the model decided what to say, not what to do next. At his request Claude applied that to the table, condensed section 5 from his text and fixed typos. Open: why on the last row, his part in section 4, accuracy number and worse error in section 6, his closing line in section 5 |
| 3. Pick 3 use cases | Not started | |
| 4. Write the memo | Not started | |
| 5. Cold review | Not started | |
| 6. Explain check and wrap-up | Not started | |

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

## Acceptance tests
| # | Test | Pass condition | Result |
|---|---|---|---|
| T1 | Worked example | Trigger, what it could do and human control points filled. All 6 steps labeled. Nothing claimed that Lesson 9 says others owned. | |
| T2 | Three calls | Buyer intent plus two use cases whose answer isn't obvious. One clear call each, made by Lukas before any discussion. | |
| T3 | Simplest option considered | Each call says why not something simpler and why not something more autonomous. | |
| T4 | Not all the same | The 3 use cases cover at least 2 different calls. | |
| T5 | Autonomy limits | Each use case lists what runs on its own, what needs approval and what is blocked. No external send or owner change without approval. | |
| T6 | Cold review | A fresh Claude session attacked the memo. Every finding accepted or rejected with a reason. | |
| T7 | Flip test | Given one changed fact per use case, you keep or change the call and say why. | |
| T8 | Explain from memory | Workflow vs agent, tools, autonomy limits, and "was it deterministic, or did AI make decisions?" for Qualified. | |

## Help and first-try record
| Check | Passed first try? | Help given |
|---|---|---|
| Step 1 checkpoint | Yes, Q2 and Q3 with a fix | Q3's answer was partly given away beforehand (Claude explained that limits can be enforced outside the prompt) |
| Step 2 worked example | In progress | Claude flagged 4 spots in the first draft with questions. After two hints Lukas asked for the answers, and Claude explained both table labels (Emails sent, Replies first design) |
| Explain check (T8) | Not run | |

## Checkpoint answers
(your words, then the model answer)

**Step 1**
- Q1, three Claude calls in a fixed order (classify, draft, check). Mine: workflow, because the steps are fixed and known ahead of time. Pass.
- Q2, Claude gets a CRM search tool and decides whether and how often to search. Mine: the path is no longer fixed, each step depends on the previous result, so an agent makes the decision at each step; the risk is a wrong decision that compounds. Also asked what it was trying to find. Pass with a fix: say who decides. Control of the next step moved from the workflow to the model. Giving it that control is a design choice, so first ask whether a fixed lookup would do. Limits that contain the risk: a maximum number of steps, read-only tools, a human check before any write.
- Q3, "never change the account owner" and a message asking to reassign to Dana. Mine: enforce it mainly in the tools, with the prompt as an extra safeguard; deny the request and send it to a review queue. Pass with a fix: name the mechanism. The agent has no tool that can write Owner, and its Salesforce user has no permission to edit it, so the change is impossible even if the model is fooled. The prompt only makes the refusal cleaner. Log every attempt.

## What broke
