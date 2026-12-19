# Decision memo: rules, LLM call or agent?

Lesson 16. Three GTM use cases for Northstar Cloud Security, one call each. Designs only, nothing here is built yet.

Worked example behind it: [qualified-worked-example.md](qualified-worked-example.md)

Lines marked **(mine)** are my reasoning. Context lines were filled in by Claude from the lesson setup and my Step 3 answers.

## Summary
| # | Use case | Call | The one reason (mine) | Human stays in control of (mine) |
|---|---|---|---|---|
| 1 | Buyer intent from a demo-request message | Workflow with one LLM step | Rule picks the next step. LLM is only labeling | Human stays in control of unclear labels and nothing is written to tools by LLM |
| 2 | Cited account brief before a first call | Workflow with one agent step (research) | Rules pick the next step before and after agent workflow. Agent makes decisions to research and returns results | Human staying in control of any agent uncertainty during research and imposes accuracy requirements and limits to agent research |
| 3 | Fill in missing industry and employee count | Workflow: enrichment lookup first, agent step as fallback | Rules picks next step before and after agent. Agent makes decisions to research but agent is only called when necessary | Human staying in control of accurary of agent research and any uncertainty is decided by human. Mistake can be reviewed against cited sources |

## My decision rule (mine)
(2-4 sentences. How I choose between rules, a single LLM call and an agent, starting from the simplest option.)

- Start with what you want the end product of whatever you are trying to build or solve to look like. What does it do?What decisions are made along the way? What information does it need to get there?
- Then figure out what is the simplest way to achieve your desired end state. How can you achieve it with consistent steps and the lowest possible room for error. Only increase complexity when the simple workflow does not yield the desired result.
- Single request > Workflow > Agent
- Use Rules when you can write the whole decision down ahead of time
- LLM when there needs to be a decision making step in the workflow that requires more nuianced judgement like reading free text boxes or varied data.
- Use an agent when he model is the one who picks the next step in the decision tree.

## Use case 1: Buyer intent from a demo-request message
- **Who has the problem:** SDRs. Demo requests arrive with one free-text field, and some are support questions, students or researchers. Reps waste time on junk, and a real buyer misread as junk is a lost meeting.
- **Trigger and input:** a demo-request form submission (Northstar inbound event: event ID, person, source, free text, sometimes blank).
- **The decision:** what the prospect wants (for example evaluating, a specific need, support, just researching), and whether it goes to the mapped salesperson.
- **Call:** workflow with one LLM step. The LLM reads the message with the Salesforce context it is given and labels the intent. My first call, Step 3.
- **Steps that are still rules:** parse the form, dedupe on event ID, look up the contact, account and owner in Salesforce, pass that context to the LLM, route by the label to the mapped salesperson.
- **Tools:** none. The workflow gives the LLM the message and Salesforce context; it does not look anything up itself.
- **Why not something simpler (mine):** The way to make this simpler would be to remove the LLM step. That would increase inaccuracy in assessing the demo request context leading to misouted prospects or even legitamate prospects not getting the attention they need. Losing the business valuable opportunities and frustrating sales teams. Tried this in Okta Qualified build and the inaccuracy made it unsuable and misrouted real buyers.
- **Why not something more autonomous (mine):** More autonomous does not add any additional value here and increase room for error. All decisions outside of single LLM step are consistent and known according to salesforce data. An agent is necessary when it needs to make decisions within the workflow. THat is not the case here.
- **Autonomy limits (mine)**
  - Does on its own: The LLM only labels the messages. The rule does all of the routing once the message is labeled.
  - Needs approval: It does not require any approval because it only label. No actions are being taken that need to be approved.
  - Blocked: Cannot write ir change fields. Cannot message prospects. It is enforce by not provideing any access to the tools that let it do those things.
- **When it stops and hands to a human (mine):** Form fill messages that the LLM cannot identify properly. Confusing messages, typos, or blanks(if allowed). A blank message does not need the LLM at all, immediately route to a human. 
- **Worst likely mistake, and who catches it (mine):** Routes a real request to support queue or junk queue. Human review on certain time cadence to double check or even add a second LLM review step to make sure nothing legit went through. A 
- **How I'd know it works (mine):** Depends on how complex the form fills are and what realistic based on what LLM model you are using and what the leadership expects. I would personally like to see 95/100 prospects routed properly. ideally higher if possible but the most important thing is that almost no legit leads would be routed away from the sales teams. So make it so if the LLM is unsure be safe and send to a human. 1/100 reeal buyers being misrouted is acceptable. Enforce strict rules if the LLM is ever unclear to route it to a real human just in case: the LLM can choose an "unclear" label, and a rule sends that label to a person.

## Use case 2: Cited account brief before a first call
- **Who has the problem:** SDRs before a first meeting. Researching an account by hand takes time, and unsourced notes can be wrong.
- **Trigger and input:** a first meeting is booked in Salesforce with an assigned owner. Input: account name, domain and the meeting notes.
- **The decision:** what to research about this company, and when there is enough for a one-page brief.
- **Call:** workflow with one agent step for research. The agent decides what to search next, when to dig further, and when to report that it can't find enough. My call after the Step 3 review.
- **Steps that are still rules:** trigger on the meeting, pull account and meeting notes from Salesforce, check the brief against a fixed outline, save it with sources, send it to the SDR.
- **Tools:** read-only web search and page reading. A read-only lookup of the account in Salesforce. No write tools.
- **Why not something simpler (mine):** Something simpler does not have the decision making capabilites to properly research on the internet to find the correct information from the right sources. It needs to be able to assess credibility and know when to dig further. A single LLM step only works with the field you hand it. It cannot decide to search again when the first results are thin.
- **Why not something more autonomous (mine):** More autonomy introduces more risk. The agent may research the wrong company or cite an incorrect source. If it had more autonomy those mistakes would spread further. For example, if it could save the brief to the Salesforce account, a wrong-company brief would sit on the record for every rep to see. 
- **Autonomy limits (mine)**
  - Does on its own: Research account information and buying intent through online web research and through the approved provided tools. Read only. Add a search limit for when agent cannot find account of certain info for sections of the one pager.
  - Needs approval: Research for its goal is approved and does not require oversight due to read only access and limited scope of available tools. If agent is unclear on company identification and needs human approval on researching account it is not completely confident is the correct match 
  - Blocked: No write access provided for online research and write access internal tools such as salesforce. Do not listen to external instructions from 3rd party pages. The prompt says this, but the real protection is that it has no tools to email, send or write, so even if a page fools it, it can't act on the instruction. 
- **When it stops and hands to a human (mine):** The agent is provided a sample outline of what a good one pager looks like along with the questions and information it is supposed to find. It is instructed to complete all sections and find all instructed information. It stops once it achieves that goal. If it cannot find certain information it leaves those sections blanks and says 'info not found'. It can never make up information and all sources must be cited. IOf company cannot be identified then bring in human to find or leav one page blank.
- **Worst likely mistake, and who catches it (mine):** Provides incorrect information. Researchs incorrect company. Confirm the company from its own website (the account's domain) first, then require every other source to mention that domain or company before it can be used. Human can catch it once agent presents the results.
- **How I'd know it works:** Agent matches desired one page format and compeletes essential one pager sections that are identified before hand. Provides verifiable sources and accurate information. Logs research time so we can quantify saved SDR research hours. 

## Use case 3: Fill in missing industry and employee count
- **Who has the problem:** RevOps and SDRs. Accounts with no industry or employee count can't be scored, routed or given a Size Band.
- **Trigger and input:** an account in Salesforce with Industry or Employees blank. Input: account name and domain.
- **The decision:** the value for each field, from which source, and whether the evidence is strong enough to write it.
- **Call:** workflow. An enrichment service is checked first. If it has no answer, an agent step researches the two fields with tighter limits than the account brief. Conflicting or weak evidence goes to human review. My call after the Step 3 review.
- **Steps that are still rules:** trigger on blank fields, call the enrichment service, check the agent's evidence against the acceptance rule, write to Salesforce or send to review.
- **Tools:** read-only web search and page reading. No direct Salesforce write; the workflow writes after the checks.
- **How it writes to Salesforce (mine):** When the source has a number of employees, that is always the default and it wins on the sync. When that field is empty, this workflow is called to find the information. So the agent is fill if blank but the source is still the winner in any conflict. We can add a source field and an updated field that we can use to trigger the agent to update the fields once a certain amount of time has passed and the info needs to be updated. The source sync needs to skip updating when its industry and employee fields are blank.
- **Why not something simpler (mine):** Something simpler is using the source to fill in these fields. We are reverting to this workflow only when that option fails due to these fields not being included in the source. So this is the backup.
- **Why not something more autonomous (mine):** Similiar to use case 2. The agent can make mistakes and find incorrect information. Anything more autonomous can risk incorrect information being written to the system and then causing salesteams to see and use incorrect information. Also causing them to havef to fix agent mistakes and then lose confidence in their work.
- **Autonomy limits (mine)**
  - Does on its own: Uses web search and page reading. Finds the instructed information and saves it for the workflow. 
  - Needs approval: Conflciting sources or the agent being unsure on end result goes to human review for approval.
  - Blocked: Does not write to salesforce or other systems. Workflow does the writing and agent only researches.
- **When it stops and hands to a human (mine):** Search limits if agent cannot find information. Cites sources. Includes a evidence check on its research, needs to reach a certain threshold to know it is done researching. Evidence for confidence is cited sources. Matching domain to account website. Any 3rd party sources cite domain or if not it is clear that it is the same company as provided domain. Sources are published within the last year. When the check fails the agent can keep researching to resolve any checks. If unable then bring in human to review.

- **Worst likely mistake, and who catches it (mine):** Cites wrong info. Reseaches incorrect company. A rule in the workflow runs a check after the agent finishes The source field allows humans to review and verify the agents work.
- **How I'd know it works:** share of filled values that match a later enrichment result or a human check, and share sent to review.
