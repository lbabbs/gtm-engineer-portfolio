# Decision memo: rules, LLM call or agent?

Lesson 16. Three GTM use cases for Northstar Cloud Security, one call each. Designs only, nothing here is built yet.

Worked example behind it: [qualified-worked-example.md](qualified-worked-example.md)

Lines marked **(mine)** are my reasoning. Context lines were filled in by Claude from the lesson setup and my Step 3 answers.

## Summary
| # | Use case | Call | The one reason (mine) | Human stays in control of (mine) |
|---|---|---|---|---|
| 1 | Buyer intent from a demo-request message | Workflow with one LLM step | | |
| 2 | Cited account brief before a first call | Workflow with one agent step (research) | | |
| 3 | Fill in missing industry and employee count | Workflow: enrichment lookup first, agent step as fallback | | |

## My decision rule (mine)
(2-4 sentences. How I choose between rules, a single LLM call and an agent, starting from the simplest option.)

## Use case 1: Buyer intent from a demo-request message
- **Who has the problem:** SDRs. Demo requests arrive with one free-text field, and some are support questions, students or researchers. Reps waste time on junk, and a real buyer misread as junk is a lost meeting.
- **Trigger and input:** a demo-request form submission (Northstar inbound event: event ID, person, source, free text, sometimes blank).
- **The decision:** what the prospect wants (for example evaluating, a specific need, support, just researching), and whether it goes to the mapped salesperson.
- **Call:** workflow with one LLM step. The LLM reads the message with the Salesforce context it is given and labels the intent. My first call, Step 3.
- **Steps that are still rules:** parse the form, dedupe on event ID, look up the contact, account and owner in Salesforce, pass that context to the LLM, route by the label to the mapped salesperson.
- **Tools:** none. The workflow gives the LLM the message and Salesforce context; it does not look anything up itself.
- **Why not something simpler (mine):**
- **Why not something more autonomous (mine):**
- **Autonomy limits (mine)**
  - Does on its own:
  - Needs approval:
  - Blocked:
- **When it stops and hands to a human (mine):** include blank and unclear messages.
- **Worst likely mistake, and who catches it (mine):**
- **How I'd know it works (mine):** overall accuracy, plus a separate limit on real buyers marked as junk out of every 100.

## Use case 2: Cited account brief before a first call
- **Who has the problem:** SDRs before a first meeting. Researching an account by hand takes time, and unsourced notes can be wrong.
- **Trigger and input:** a first meeting is booked in Salesforce with an assigned owner. Input: account name, domain and the meeting notes.
- **The decision:** what to research about this company, and when there is enough for a one-page brief.
- **Call:** workflow with one agent step for research. The agent decides what to search next, when to dig further, and when to report that it can't find enough. My call after the Step 3 review.
- **Steps that are still rules:** trigger on the meeting, pull account and meeting notes from Salesforce, check the brief against a fixed outline, save it with sources, send it to the SDR.
- **Tools:** read-only web search and page reading. A read-only lookup of the account in Salesforce. No write tools.
- **Why not something simpler (mine):**
- **Why not something more autonomous (mine):**
- **Autonomy limits (mine)**
  - Does on its own:
  - Needs approval:
  - Blocked:
- **When it stops and hands to a human (mine):** include the search limit and what happens when the company can't be identified.
- **Worst likely mistake, and who catches it (mine):**
- **How I'd know it works:** share of claims with a working source that supports them, checked on a sample of briefs, plus SDR time saved per brief.

## Use case 3: Fill in missing industry and employee count
- **Who has the problem:** RevOps and SDRs. Accounts with no industry or employee count can't be scored, routed or given a Size Band.
- **Trigger and input:** an account in Salesforce with Industry or Employees blank. Input: account name and domain.
- **The decision:** the value for each field, from which source, and whether the evidence is strong enough to write it.
- **Call:** workflow. An enrichment service is checked first. If it has no answer, an agent step researches the two fields with tighter limits than the account brief. Conflicting or weak evidence goes to human review. My call after the Step 3 review.
- **Steps that are still rules:** trigger on blank fields, call the enrichment service, check the agent's evidence against the acceptance rule, write to Salesforce or send to review.
- **Tools:** read-only web search and page reading. No direct Salesforce write; the workflow writes after the checks.
- **How it writes to Salesforce (mine):** Fill if blank or a separate field this workflow owns. Pick one and name the tradeoff, including the Lesson 15 sync, which writes Employees as Always.
- **Why not something simpler (mine):**
- **Why not something more autonomous (mine):**
- **Autonomy limits (mine)**
  - Does on its own:
  - Needs approval:
  - Blocked:
- **When it stops and hands to a human (mine):** include what counts as strong enough evidence (not the model's own confidence).
- **Worst likely mistake, and who catches it (mine):**
- **How I'd know it works:** share of filled values that match a later enrichment result or a human check, and share sent to review.
