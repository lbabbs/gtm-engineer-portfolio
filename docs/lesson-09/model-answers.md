# Model answers (spoken, about 90 seconds each)

Structure: Headline, Situation, Task, Action, Result, Today. Lead with the core story; layer in extra context only when asked. Numbers are estimates or projections as labeled in `numbers.md`.

---

## Q1: "Tell me about something you built that automated a manual process."

**Headline:** I built a tool that cut Outreach sequence builds from about 30 minutes to 10 by automating them through the Outreach API, then got it sponsored for integration into Okta's internal AI platform.

**Situation:** At Okta, reps couldn't build their own sequences, so about 150 requests a month came to a small ops team. Each was built by hand in Outreach, often in bursts around events that pulled us off other work.

**Task:** I noticed about 90% of requests followed one of three fixed formats, which meant the build could be fully automated.

**Action:** Using Claude, I built a Python script that takes the email copy from the requesting team and builds a complete, ready-to-launch sequence in Outreach through its API, with every setting configured to our standards. I worked through several undocumented API limits along the way, including one I resolved with Outreach support.

**Result:** I used it on real requests in production. Then I took it to our director of Marketing AI strategy, whose team was building an internal AI platform for sales and marketing. He sponsored integrating my tool into that platform and assigned his engineers to move it to the cloud, so any team could request and build sequences through it. I handed off the full script and was working with his engineers on the integration when I left. At rollout, it was projected to save about 45 hours of build time a month.

**Today:** I'd put it behind a request form and an orchestrator like n8n, with an approval step, duplicate protection and failure alerts. That's the same pattern I built in my lead-to-CRM project.

### Extra context (only when asked)
- **AMER volume:** up to about 40 requests a month, about 12 hours of build time a month (projected)
- **How I started:** I tested each API call by hand first, so I knew exactly what Outreach needed before writing the script
- **How it worked:** each step of the build used the ID Outreach returned from the step before; it logged in to Outreach on its own every run; I started it by dropping the file onto a Mac app
- **API limits:** confirmed the LinkedIn step type with Outreach support; found by testing that turning a sequence on can't be done through the API, so that stayed a manual click
- **Where the 10 minutes went:** preparing the copy and checking the finished sequence. I started a second script to format the copy automatically
- **Why automate a 20-minute step under a 2-week SLA:** requests came in bursts that forced us to drop other projects, the work was repetitive, and it was the foundation for the AI platform, which would also automate copy and review
- **Limits:** ran on my laptop only; rerunning a build could create a duplicate sequence
- **Why not the cloud at first:** my account didn't have Google Cloud permissions. I scoped that while building and solved it through the director: his engineers were setting up the cloud access when I left

---

## Q2: "Tell me about a time you worked with AI in a GTM workflow."

**Headline:** I redesigned our inbound free trial form fill lead follow-up so an AI SDR wrote personalized emails for every lead, and it got about a third more interested replies than the sequence it replaced.

**Situation:** About 5,000 free trial sign-ups a month in Commercial AMER all got the exact same five emails.

**Task:** Okta was moving inbound follow-up to Qualified's AI SDR. My job was to make its emails as good as a strong human SDR's, and prove it beat the old sequence.

**Action:** I owned the campaign design, prompts and content in Qualified. I turned our SDR playbook into prompt instructions that used each lead's own data, then trained the AI by reviewing hundreds of emails against a clear bar: reads like a human wrote it, every line has a purpose, under 200 words, one clear call to action. I ran the pilot with weekly reviews with the SDR leader. When the AI fumbled replies, I recommended handing every reply to a human, and leadership adopted it.

**Result:** Reply rate rose from about 10% to 12%, and positive replies from about 45% to 50% of replies, so about a third more interested replies per lead, with every email personalized. I presented the data, and we expanded the program to more segments and regions.

**Today:** I'd replace manual review with a formal evaluation setup: a written rubric and a fixed test set scored automatically.

### Extra context (only when asked)
- **Who else was involved:** Marketing ops built the Salesforce routing and the lead flow into Qualified, and QA'd my campaigns. Everything inside Qualified, the campaign, prompts and emails, was mine
- **Where "a third more" comes from:** 10% reply x 45% positive = 4.5% of leads interested; 12% x 50% = 6%
- **Data the AI used:** Salesforce data enriched by 6sense and Clay, web activity, past engagement
- **Reply handoff, full story:** the AI first answered replies itself to qualify prospects; it couldn't handle the range of questions and fumbled meeting booking; I was the main reviewer, saw it, and recommended instant human handoff
- **Junk form fills:** a keyword filter routed "support" requests away from SDRs but misrouted real buyers who mentioned support. Lesson: this needs AI that reads intent, not keywords
- **Pilot scope:** commercial accounts (1,000 employees or fewer) in AMER and EMEA
- **Why expand before the test finished:** leadership was committed to Qualified, so the pilot's job was to make it work and find what broke
- **AI persona:** emails came from Ollie (Okta) and Alex (Auth0), labeled as an AI assistant so the human takeover made sense
- **Training effort:** hours per campaign, since each campaign had a different reason for reaching out

---

## Delivery notes
- Lead with the headline; never open with background or a caveat.
- Say "I" for your work and name who owned the rest.
- Say the label with the number: "about," "projected," "in the pilot."
- Stop after Today. Let them ask the follow-up, then pull from extra context.
