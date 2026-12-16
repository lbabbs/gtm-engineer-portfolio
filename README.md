# gtm-engineer-portfolio
GTM Engineer training portfolio
This is a repository where I will store all of the projects, documents, and information that I gather on my journey to train to become a go-to-market engineer and learn how to use AI tools to make marketers and salespeople more efficient. The goal of this is to land a go-to-market engineer role in New York City and move there, and start the role by April 1, 2027. 
## Northstar sandbox data
Synthetic seed data for the fictional Northstar Cloud Security, generated from a fixed seed: [labs/northstar-data](labs/northstar-data/). Data model and dictionary: [docs/lesson-11](docs/lesson-11/).
## Salesforce (Lesson 12)
Northstar accounts and contacts imported into a Salesforce Developer Edition org with external IDs: field spec and test log in [docs/lesson-12](docs/lesson-12/), import prep in [labs/salesforce-import](labs/salesforce-import/).
## SQL (Lesson 13)
Northstar seed loaded into Supabase with hand-written SQL and SOQL queries: [labs/northstar-sql](labs/northstar-sql/), trace in [docs/lesson-13](docs/lesson-13/).
## SQL joins and funnel (Lesson 14)
Inbound funnel by source (leads to meetings to opportunities) written by hand: [labs/northstar-sql/funnel.sql](labs/northstar-sql/funnel.sql), report and trace in [docs/lesson-14](docs/lesson-14/). Daily SQL drill: [drill-log.md](labs/northstar-sql/drill-log.md).
## Source of truth and Flow (Lesson 15)
Field ownership contract for Account, a record-triggered Flow, and an n8n upsert on Northstar Account ID with a dry-run mode: contract and trace in [docs/lesson-15](docs/lesson-15/), workflow and test file in [labs/salesforce-sync](labs/salesforce-sync/).
## Agent or workflow (Lesson 16)
When to use rules, a single LLM call or an agent: decision memo for 3 GTM use cases and a Qualified AI SDR worked example in [docs/lesson-16](docs/lesson-16/).
