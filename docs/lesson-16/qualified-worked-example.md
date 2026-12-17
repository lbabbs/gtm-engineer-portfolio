# Worked example: Qualified AI SDR, free trial follow-up (Okta)

Was it rules, LLM calls or an agent? Answered step by step, because one system can mix all three.

Facts and ownership come from [Lesson 9](../lesson-09/qualified-story.md). Qualified is a vendor product, so this describes what I configured and saw, not how it works inside.

## 1. What triggered it
The contact/lead downloaded the Okta or Auth0 free trial on the respective websites.

It was triggered by a rule (workflow) that took prospects who entered a specific salesforce campaign and then routed them directly to Qualified to be worked by the AI SDR agent. There status was then marked as SENT TO AI SDR so that humans could viewthe contacts in salesfore and understand their status. It was then changed to AI WORKING when th agent sent them an email.

The routing was designed and implemented by marketing ops folks.

## 2. What it could do
(to fill: what it could read, what it could write or send, what it could not touch)
It read the contact/lead's name, company, persona, title, previous engagement history, campaign history ie: what they have engaged with the end up in the system. 

It was able to send the prospect emails without prior approval. Plus provide a calendar link that displayed the associated SDRs calendar slots for the prospect to book a meeting with.

In first design the AI SDR was allowed to read prospect replies and then draft and send a response without human approval. This was later turned off after evaluating the responses and determining that they were not good enough to be sending. 

LLM was only allowed to send emails. Everything else was rules or human.

## 3. Step by step: who decided?
Fill in the last two columns. Use rules, LLM or human, plus "model chose the steps" where that applies.

| Step | What happened | Who decided | Why that was right or wrong |
|---|---|---|---|
| Lead enters the program | Free trial form fill, Salesforce campaign, routing into Qualified (built by marketing ops) |Rules |This is correct because the steps that get us here are fixed and predictable. Prospect downloads free trail> maps to existing contact in Salesforce or new one is created> Added to campaign> Send to Qualified |
| Junk form fills screened | Keyword filter on the free-text reason field; misrouted real buyers who mentioned "support" |Rules |This was incorrect actually, it should have been an LLM who read the context of the emails and decided. The emails were too wide ranging and unpredictible for a rule to split them into support vs not support. I think it still can be a workflow with an LLM step instead of a full agent handling it. |
| Emails written | 5 personalized emails per lead from account, contact and activity context, following my prompt |LLM | |
| Emails sent | 5-email cadence I set |Rules |This was a constraint of the Qualified platform, this was a required setting for each campaign and could not be adjusted per prospect. |
| Replies, first design | The AI SDR answered prospects' open-ended questions |LLM |This could be fully agentic to improve the results. Allowing it to have its own individual reply context window so it is properly trained on how to respond. |
| Replies, after the change | Every reply went to a human SDR or BDR |Human |This also works but it could be agentic if the model is powerful enough and trained properly |

## 4. Where humans stayed in control
(to fill: before launch, while running, after a reply)

- Full QA prior to launch and active monitoring of any agentic capabilities
- Handoff between AI SDR and human sales team is workflow mapped to salesforce ownership, no AI involvement.


## 5. The call
(to fill: overall, was it a workflow or an agent? Two or three sentences, with the reply change as evidence.)

## 6. What I'd do differently today
(to fill: the junk filter and the reply step)
