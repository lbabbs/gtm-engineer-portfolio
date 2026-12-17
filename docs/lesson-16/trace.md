# Lesson 16 trace: Agent or workflow?

Program v12.3, Module 4. Design lesson: no build, no live systems.

Evidence required: decision memo with a rules, LLM or agent call for each of 3 use cases.
- Decision memo: [decision-memo.md](decision-memo.md)
- Worked example: [qualified-worked-example.md](qualified-worked-example.md)

## Build log
| Step | Status | Notes |
|---|---|---|
| 0. Starter files | Done | Claude |
| 1. The ladder, explained | Done | 3 of 3. Read Claude Academy "One request, a workflow, or an agent" (replaced Anthropic's 2024 "Building effective agents", now optional), n8n Agents vs chains, n8n Human review for tools |
| 2. Qualified worked example | Next | |
| 3. Pick 3 use cases | Not started | |
| 4. Write the memo | Not started | |
| 5. Cold review | Not started | |
| 6. Explain check and wrap-up | Not started | |

## Use case menu (Step 3)
Pick 3, or bring one of your own. The calls are left out on purpose.

| # | Use case | What arrives |
|---|---|---|
| A | Assign a new inbound lead to the right SDR | Region and employee count |
| B | Work out what a demo-request message is really asking for (recommended: it feeds Mini 2 in Lesson 17) | One free-text field, sometimes blank |
| C | Give an SDR a cited one-page account brief before a first call | Account name and domain |
| D | Alert a rep when a high-fit lead has gone untouched for 24 hours | CRM timestamps and fit score |
| E | Pull next steps, competitors and objections out of a sales call | A transcript |
| F | Decide what to do when a target account appears to have hired a new CISO | A news link of unknown age |

## Cold review findings (Step 5)
| # | Finding | Accept or reject | What changed, or why not |
|---|---|---|---|

## Acceptance tests
| # | Test | Pass condition | Result |
|---|---|---|---|
| T1 | Worked example | Trigger, what it could do and human control points filled. All 6 steps labeled. Nothing claimed that Lesson 9 says others owned. | |
| T2 | Three calls | Each use case has one clear call: rules, LLM or agent. | |
| T3 | Simplest option considered | Each call says why not something simpler and why not something more autonomous. | |
| T4 | Not all the same | The 3 use cases cover at least 2 different calls. | |
| T5 | Autonomy limits | Each use case lists what runs on its own, what needs approval and what is blocked. No external send or owner change without approval. | |
| T6 | Cold review | A fresh Claude session attacked the memo. Every finding accepted or rejected with a reason. | |
| T7 | Flip test | Given one changed fact per use case, you keep or change the call and say why. | |
| T8 | Explain from memory | Workflow vs agent, tools, autonomy limits, and "was it deterministic, or did AI make decisions?" for Qualified. | |

## Checkpoint answers
(your words, then the model answer)

**Step 1**
- Q1, three Claude calls in a fixed order (classify, draft, check). Mine: workflow, because the steps are fixed and known ahead of time. Pass.
- Q2, Claude gets a CRM search tool and decides whether and how often to search. Mine: the path is no longer fixed, each step depends on the previous result, so an agent makes the decision at each step; the risk is a wrong decision that compounds. Also asked what it was trying to find. Pass with a fix: say who decides. Control of the next step moved from the workflow to the model. Giving it that control is a design choice, so first ask whether a fixed lookup would do. Limits that contain the risk: a maximum number of steps, read-only tools, a human check before any write.
- Q3, "never change the account owner" and a message asking to reassign to Dana. Mine: enforce it mainly in the tools, with the prompt as an extra safeguard; deny the request and send it to a review queue. Pass with a fix: name the mechanism. The agent has no tool that can write Owner, and its Salesforce user has no permission to edit it, so the change is impossible even if the model is fooled. The prompt only makes the refusal cleaner. Log every attempt.

## What broke
