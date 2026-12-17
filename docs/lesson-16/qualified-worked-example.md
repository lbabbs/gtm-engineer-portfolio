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
| Emails written | 5 personalized emails per lead from account, contact and activity context, following my prompt |LLM |This is correct and should be agentic. The steps for email creation are different per each prospect and decisions need to be made that impact further decisions as the prospect is research and the emails are drafted. There is much context to injest per each individual prospect that needs to be included in the custom emails.  |
| Emails sent | 5-email cadence I set |Rules |This was a constraint of the Qualified platform, this was a required setting for each campaign and could not be adjusted per prospect. The human had the option to select the time for the whole campaign but that was the extent of the customization. It could have been a workflow step that read the title or persona or industry and adjusted the cadence based on cold or warm outreach data on cadences. |
| Replies, first design | The AI SDR answered prospects' open-ended questions |LLM |This could be fully agentic to improve the results. Allowing it to have its own individual reply context window so it is properly trained on how to respond. The issue was that the AI was not fully trained on Okta and Auth0 specific product questions or the typical sales process questions that were specific to Okta/Auth0. The most positive change here would be to introduce a human in the loop stpe that drafted a response and then slacked it to the mapped SDR for approve / edits. |
| Replies, after the change | Every reply went to a human SDR or BDR |Combno of agentic and human is the best step here. Properly trained agentic with fully context and human approval step fuses best of both worlds approach. |

## 4. Where humans stayed in control
(to fill: before launch, while running, after a reply)

- Full QA prior to launch and active monitoring of any agentic capabilities. QA by marketing ops and leadership sign off prior to launching.
- AI SDR emails were tested and signed off on prior to launch and monitored closesly after launch
- Handoff between AI SDR and human sales team is workflow mapped to salesforce ownership, no AI involvement.
- Once prospected booked a meeting or reply(post change), no more AI involvement and humans took over rest of process.


## 5. The call
(to fill: overall, was it a workflow or an agent? Two or three sentences, with the reply change as evidence.)

- The overall qualified free trial automation project was primarily actually just a workflow with many predetermined and defined steps of what the prospect takes when it goes through the journey of filling out a free trial form dowload. The portion here that was new and was actually more agentic was the email follow-up to these prospects that downloaded the free trial for Okta and Acero. The emails were generated by an LLM that were given a set of instructions on how to generate these emails, how many of these emails to generate, and which context to use when generating those specific emails. This was valuable because compared with the prior steps which were all pretty much the same for all the prospects that were coming in through this specific campaign, the actual emails were more variable because what you say to specific prospects differs prospect to prospect based on where they work, what industry they work in, what their title is, what their seniority level is, and also what their prior engagement with the company was, and any additional context in terms of the actions they've taken in previous sales cycles.

## 6. What I'd do differently today
(to fill: the junk filter and the reply step)

- The junk filter was not comprehensive enough, it was simply a workflow that identified certain keywords that are typically used in support requests but oftentimes they were misidentifications of real messages being marked as support or support messages being marked as real sales inquiries. This portion could be greatly improved by adding in an LLM Step that actually reads the entire email to gain context of what the request is as opposed to just filtering out certain keywords like how it was originally set up. This would greatly increase the accuracy of the support versus sales inquiry identification. Once this is set up, we could check that this works by running tests through the workflow and gauge the accuracy of the LLM context reading of the emails. And once it reads an acceptable level of accuracy, then we know it will work properly. And we can also feed it as many examples of potential support requests or real sales questions. So it's trained to identify the differences. The volume is quite high for these requests so adding in a human in the loop step where they check every single one is not very realistic. But what we could do is have all of the inquiries be forwarded to real humans and then we have them mark the ones that were misrouted to them and actually were support and then once we have a bunch of those requests marked by the salespeople and we have a saved repository we can then feed those into the LLM to train them on what the support inquiry looks like so it can identify him autonomously.
- For the reply handling, the issue was that the AI was not trained on Okta and Osseo specific product information as well as the specific sales cycle and process that was utilized at the company. So any questions, which there were many about specific product information and how the sales cycle and free trial works, the AI was not able to respond because they did not have the proper context. So in order to improve the reply handling and allow the AI to handle further qualification before it passes the prospects off to the human STRs and needs human input to close the meeting with the prospects, it can be properly trained with the correct context. Another huge improvement would be adding a human in the loop step here so that the humans mapped to the account aka the SDRs or account executives could be notified when a prospect of theirs responds to the AISDR and the AISDR can send them the draft of the response allowing them to approve or deny or edit prior to it being sent back to the prospect. This is the best possible solution because it takes the work off of the human to actually reply but also allows them to have full visibility into what is happening in the conversation and jump in to make improvements when necessary.