# Decision memo: rules, LLM call or agent?

Lesson 16. Three GTM use cases for Northstar Cloud Security, one call each. Designs only, nothing here is built yet.

Worked example behind it: [qualified-worked-example.md](qualified-worked-example.md)

Lines marked **(mine)** are my reasoning. Context lines were filled in by Claude from the lesson setup and my Step 3 answers.

## Summary
| # | Use case | Call | The one reason (mine) | Human stays in control of (mine) |
|---|---|---|---|---|
| 1 | Buyer intent from a demo-request message | Workflow with one LLM step | Rule picks the next step. LLM is only labeling | Unclear and blank messages |
| 2 | Cited account brief before a first call | Workflow with one agent step (research) | Rules pick the next step before and after agent workflow. Agent makes decisions to research and returns results | Accounts the agent can't confidently identify |
| 3 | Fill in missing industry and employee count | Rules only: enrichment lookup, then a review queue | The sources are fixed, so nothing needs a model's judgment. If enrichment can't find it, it likely isn't reliably online | Accounts enrichment can't fill |

## My decision rule (mine)
- Start with what you want the end product of whatever you are trying to build or solve to look like. What does it do? What decisions are made along the way? What information does it need to get there?
- Then figure out what is the simplest way to achieve your desired end state. How can you achieve it with consistent steps and the lowest possible room for error. Only increase complexity when the simple workflow does not yield the desired result.
- Single request > Workflow > Agent
- Use rules when you can write the whole decision down ahead of time
- LLM when there needs to be a decision making step in the workflow that requires more nuanced judgement like reading free text boxes or varied data.
- Use an agent when the model is the one who picks the next step in the decision tree.
- Separately from choosing rules, an LLM step or an agent, decide what it may do without a person, based on what a mistake would cost. Anything that can't be undone, reaches a customer, or changes records others rely on needs approval or is blocked.

## Use case 1: Buyer intent from a demo-request message
- **Who has the problem:** SDRs. Demo requests arrive with one free-text field, and some are support questions, students or researchers. Reps waste time on junk, and a real buyer misread as junk is a lost meeting.
- **Trigger and input:** a demo-request form submission (Northstar inbound event: event ID, person, source, free text, sometimes blank).
- **The decision:** what the prospect wants (for example evaluating, a specific need, support, just researching), and whether it goes to the mapped salesperson.
- **Call:** workflow with one LLM step. The LLM reads the message with the Salesforce context it is given and labels the intent. My first call, Step 3.
- **Steps that are still rules:** parse the form, dedupe on event ID, look up the contact, account and owner in Salesforce, pass that context to the LLM, route by the label to the mapped salesperson.
- **Tools:** none. The workflow gives the LLM the message and Salesforce context; it does not look anything up itself.
- **Why not something simpler (mine):** The way to make this simpler would be to remove the LLM step. That would increase inaccuracy in assessing the demo request context leading to misrouted prospects or even legitimate prospects not getting the attention they need. Losing the business valuable opportunities and frustrating sales teams. Tried this in Okta Qualified build and the inaccuracy made it unusable and misrouted real buyers.
- **Why not something more autonomous (mine):** More autonomous does not add any additional value here and increases room for error. All decisions outside of single LLM step are consistent and known according to salesforce data. An agent is necessary when it needs to make decisions within the workflow. That is not the case here.
- **Autonomy limits (mine)**
  - Does on its own: The LLM only labels the messages. The rule does all of the routing once the message is labeled.
  - Needs approval: It does not require any approval because it only labels. No actions are being taken that need to be approved.
  - Blocked: Cannot write or change fields. Cannot message prospects. It is enforced by not providing any access to the tools that let it do those things.
- **When it stops and hands to a human (mine):** Form fill messages that the LLM cannot identify properly. Confusing messages, typos, or blanks (if allowed). A blank message does not need the LLM at all, immediately route to a human.
- **Worst likely mistake, and who catches it (mine):** Routes a real request to support queue or junk queue. Human review on certain time cadence to double check or even add a second LLM review step to make sure nothing legit went through.
- **How I'd know it works (mine):** Depends on how complex the form fills are and what is realistic based on what LLM model you are using and what the leadership expects. I would personally like to see 95/100 prospects routed properly. Ideally higher if possible but the most important thing is that almost no legit leads would be routed away from the sales teams. So make it so if the LLM is unsure be safe and send to a human. 1/100 real buyers being misrouted is acceptable. Enforce strict rules if the LLM is ever unclear to route it to a real human just in case: the LLM can choose an "unclear" label, and a rule sends that label to a person.

## Use case 2: Cited account brief before a first call
- **Who has the problem:** SDRs before a first meeting. Researching an account by hand takes time, and unsourced notes can be wrong.
- **Trigger and input:** a first meeting is booked in Salesforce with an assigned owner. Input: account name, domain and the meeting notes.
- **The decision:** what to research about this company, and when there is enough for a one-page brief.
- **Call:** workflow with one agent step for research. The agent decides what to search next, when to dig further, and when to report that it can't find enough. My call after the Step 3 review.
- **Steps that are still rules:** trigger on the meeting, pull account and meeting notes from Salesforce, check the brief against a fixed outline, save it with sources, send it to the SDR.
- **Tools:** read-only web search and page reading. A read-only lookup of the account in Salesforce. No write tools.
- **Why not something simpler (mine):** Something simpler does not have the decision making capabilities to properly research on the internet to find the correct information from the right sources. It needs to be able to assess credibility and know when to dig further. A single LLM step only works with the fields you hand it. It cannot decide to search again when the first results are thin.
- **Why not something more autonomous (mine):** More autonomy introduces more risk. The agent may research the wrong company or cite an incorrect source. If it had more autonomy those mistakes would spread further. For example, if it could save the brief to the Salesforce account, a wrong-company brief would sit on the record for every rep to see.
- **Autonomy limits (mine)**
  - Does on its own: Research account information and buying intent through online web research and through the approved provided tools. Read only. Add a search limit for when agent cannot find the account or certain info for sections of the one pager.
  - Needs approval: Research for its goal is approved and does not require oversight due to read only access and limited scope of available tools. If agent is unclear on company identification and needs human approval on researching account it is not completely confident is the correct match.
  - Blocked: No write access for online research or internal tools such as Salesforce. Do not listen to external instructions from 3rd party pages. The prompt says this, but the real protection is that it has no tools to email, send or write, so even if a page fools it, it can't act on the instruction.
- **When it stops and hands to a human (mine):** The agent is provided a sample outline of what a good one pager looks like along with the questions and information it is supposed to find. It is instructed to complete all sections and find all instructed information. It stops once it achieves that goal. If it cannot find certain information it leaves those sections blank and says 'info not found'. It can never make up information and all sources must be cited. If company cannot be identified then bring in human to find or leave the one pager blank.
- **Worst likely mistake, and who catches it (mine):** Provides incorrect information. Researches incorrect company. Confirm the company from its own website (the account's domain) first, then require every other source to mention that domain or company before it can be used. Human can catch it once agent presents the results.
- **How I'd know it works:** Agent matches desired one page format and completes essential one pager sections that are identified beforehand. Provides verifiable sources and accurate information. Logs research time so we can quantify saved SDR research hours.

## Use case 3: Fill in missing industry and employee count
- **Who has the problem:** RevOps and SDRs. Accounts with no industry or employee count can't be scored, routed or given a Size Band.
- **Trigger and input:** an account in Salesforce with Industry or Employees blank. Input: account name and domain.
- **The decision:** fill the fields from enrichment, or send the account to a person.
- **Call:** rules only, no AI. An enrichment service is checked first. If it has no answer, the account goes to a review queue. Changed from an agent fallback after the cold review (finding 3).
- **Steps that are still rules:** all of them. Trigger on blank fields, call the enrichment service, write the values or send the account to the review queue.
- **Tools:** none. No model is involved.
- **How it writes to Salesforce (mine):** The enrichment source is the default and wins in any conflict. This workflow only fills blanks (Fill if blank). The source sync needs to skip updating when its industry and employee fields are blank, so a blank never overwrites a value. A source field and an updated date show where each value came from and when.
- **Why not something simpler (mine):** This is the simplest option. Enrichment covers most accounts, and the rest go to a person.
- **Why not something more autonomous (mine):** If enrichment can't find a company's industry or employee count, it probably isn't reliably online. The only other realistic sources are the company website and LinkedIn, which are fixed, so there is no next step for a model to pick and an agent adds nothing. An LLM step to read those two pages would only be worth adding if the review queue grew too large for a person to handle.
- **Autonomy limits (mine)**
  - Does on its own: Looks up enrichment and fills blank fields.
  - Needs approval: Nothing. It only writes values from the approved enrichment source into blank fields.
  - Blocked: Overwriting a value already in Salesforce, and writing anything from outside the enrichment source.
- **When it stops and hands to a human (mine):** Enrichment has no value, or returns conflicting values. The account goes to the review queue.
- **Worst likely mistake, and who catches it (mine):** Enrichment returns a wrong value. The source field shows where it came from, so reps and scheduled spot checks can find and fix it.
- **How I'd know it works:** share of blank accounts filled by enrichment, and the size of the review queue over time.
