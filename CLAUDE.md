# gtm-engineer-portfolio

My GTM Engineer training work, program v12.3 (builder track, 64 Core lessons).

## Layout
- docs/lesson-NN/   notes, diagrams and evidence for each lesson
- labs/             hands-on builds (labs/hubspot-client is Lessons 2-3)
- labs/northstar-data/  synthetic Northstar seed data (seed 11) and its generator; Lessons 11-15 and the projects use it. Never hand-edit the CSVs: change the generator and rerun with --check.
- labs/salesforce-import/  Lesson 12 prep script that turns the Northstar CSVs into Data Import Wizard files (out/). Rerun it; never hand-edit out/.
- projects/         flagship work until each project gets its own repo
- README.md         index of everything in the repo

## Stack
Hosted n8n, HubSpot developer test account (Service Key), Salesforce Developer Edition, Supabase Postgres, Clay, Claude API. Python in a .venv.

## Repo rules
- Commit messages start with the lesson number, like "L02: read a contact with the Service Key".
- Each lesson's evidence goes in docs/lesson-NN/ and gets linked in my tracker.
- Label every result synthetic, sandbox-tested or self-measured.