# Worked example: Qualified AI SDR, free trial follow-up (Okta)

Was it rules, LLM calls or an agent? Answered step by step, because one system can mix all three.

Facts and ownership come from [Lesson 9](../lesson-09/qualified-story.md). Qualified is a vendor product, so this describes what I configured and saw, not how it works inside.

## 1. What triggered it
The contact/lead downloaded the Okta or Auth0 free trial on the respective websites.

It was triggered by a rule (workflow) that took prospects who entered a specific salesforce campaign and then routed them directly to Qualified to be worked by the AI SDR agent. Their status was then marked as SENT TO AI SDR so that humans could view the contacts in Salesforce and understand their status. It was then changed to AI WORKING when the agent sent them an email.

The routing was designed and implemented by marketing ops folks.

## 2. What it could do
(to fill: what it could read, what it could write or send, what it could not touch)
It read the contact/lead's name, company, persona, title, previous engagement history, campaign history ie: what they have engaged with the end up in the system. 

It was able to send the prospect emails without prior approval. Plus provide a calendar link that displayed the associated SDR's calendar slots for the prospect to book a meeting with.

In first design the AI SDR was allowed to read prospect replies and then draft and send a response without human approval. This was later turned off after evaluating the responses and determining that they were not good enough to be sending. 

LLM was only allowed to send emails. Everything else was rules or human.

## 3. Step by step: who decided?
Fill in the last two columns. Use rules, LLM or human, plus "model chose the steps" where that applies.

| Step | What happened | Who decided | Why that was right or wrong |
|---|---|---|---|
| Lead enters the program | Free trial form fill, Salesforce campaign, routing into Qualified (built by marketing ops) |Rules |This is correct because the steps that get us here are fixed and predictable. Prospect downloads free trial> maps to existing contact in Salesforce or new one is created> Added to campaign> Send to Qualified |
| Junk form fills screened | Keyword filter on the free-text reason field; misrouted real buyers who mentioned "support" |Rules |This was incorrect actually, it should have been an LLM who read the context of the form message and decided. The messages were too wide ranging and unpredictable for a rule to split them into support vs not support. I think it still can be a workflow with an LLM step instead of a full agent handling it. |
| Emails written | 5 personalized emails per lead from account, contact and activity context, following my prompt |LLM |Right. Each prospect has a lot of different context that has to go into a custom email, so an LLM fits. The path was the same every time, based on what I configured and saw: read the Salesforce fields, then write the instructed number of emails. It decided what to say, not what to do next, so it was an LLM step and not an agent. |
| Emails sent | 5-email cadence I set |Rules |This was a constraint of the Qualified platform, this was a required setting for each campaign and could not be adjusted per prospect. The human had the option to select the time for the whole campaign but that was the extent of the customization. It could have been a workflow step that read the title or persona or industry and adjusted the cadence based on cold or warm outreach data on cadences. |
| Replies, first design | The AI SDR answered prospects' open-ended questions |LLM |Not good enough as designed. It decided what to say, not what to do next, so this was another LLM step and not an agent. It didn't have Okta and Auth0 product information or our sales process, so it couldn't answer those questions well, and it sent replies without human approval. The best change would be a human in the loop step: the AI drafts a response and Slacks it to the mapped SDR to approve or edit. |
| Replies, after the change | Every reply went to a human SDR or BDR |Human |Combo of AI and human is the best step here. AI with full context plus a human approval step is a best of both worlds approach. |

## 4. Where humans stayed in control

**Before launch**
- I reviewed the emails the AI SDR wrote for several test prospects with different Salesforce fields filled in, checked how it worked each prospect's context into the email chain, and adjusted the prompt to improve it.
- I sent example emails to a group of SDR leaders for feedback before going live.
- Marketing ops did the QA, and leadership signed off before launch.

**While running**
- No one approved individual emails before they were sent.
- For the first few days I monitored the majority of the emails going out. After that I moved to lighter review a few times a week.
- I kept forwarding examples of sent emails to the group of SDR leaders for feedback.

**After a reply or a booked meeting**
- The handoff to the human sales team was a rule mapped to Salesforce ownership, with no AI involved.
- Once a prospect booked a meeting or replied (after the change), humans took over the rest of the process.

## 5. The call
(to fill: overall, was it a workflow or an agent? Two or three sentences, with the reply change as evidence.)

It was a workflow, not an agent: the steps a prospect went through after a free trial sign-up were set in advance. Two of those steps used an LLM, writing the emails and answering replies, and in both the model decided what to say, not what to do next. The replies weren't good enough to send without a human, so they were moved to SDRs and BDRs.

## 6. What I'd do differently today
(to fill: the junk filter and the reply step)

- The junk filter was not comprehensive enough, it was simply a workflow that identified certain keywords that are typically used in support requests but oftentimes they were misidentifications of real messages being marked as support or support messages being marked as real sales inquiries. This portion could be greatly improved by adding in an LLM Step that actually reads the entire form message to gain context of what the request is as opposed to just filtering out certain keywords like how it was originally set up. This would greatly increase the accuracy of the support versus sales inquiry identification. Once this is set up, we could check that this works by running tests through the workflow and gauge the accuracy of the LLM context reading of the messages. I would want accuracy above 90%, if not higher, because an LLM can do this kind of task very accurately. The worse mistake is a real buyer being filtered out as support. A support request going to a salesperson is much less harmful. And we can also feed it as many examples of potential support requests or real sales questions. So it's trained to identify the differences. The volume is quite high for these requests so adding in a human in the loop step where they check every single one is not very realistic. But what we could do is have all of the inquiries be forwarded to real humans and then we have them mark the ones that were misrouted to them and actually were support and then once we have a bunch of those requests marked by the salespeople and we have a saved repository we can then feed those into the LLM to train them on what the support inquiry looks like so it can identify them autonomously.
- For the reply handling, the issue was that the AI was not trained on Okta and Auth0 specific product information as well as the specific sales cycle and process that was utilized at the company. So any questions, which there were many about specific product information and how the sales cycle and free trial works, the AI was not able to respond because they did not have the proper context. So in order to improve the reply handling and allow the AI to handle further qualification before it passes the prospects off to the human SDRs and needs human input to close the meeting with the prospects, it can be properly trained with the correct context. Another huge improvement would be adding a human in the loop step here so that the humans mapped to the account aka the SDRs or account executives could be notified when a prospect of theirs responds to the AISDR and the AISDR can send them the draft of the response allowing them to approve or deny or edit prior to it being sent back to the prospect. This is the best possible solution because it takes the work off of the human to actually reply but also allows them to have full visibility into what is happening in the conversation and jump in to make improvements when necessary.