# Outreach sequence automation (Okta, 2026)

Labels: **Okta production, measured** (from a report), **Okta production, estimated** (recall), **projected** (what the tool would save at rollout; not observed, since I left Okta before rollout), **context** (why the problem mattered, not caused by this tool), **from build chat** (technical fact confirmed in the original build conversation).

## STAR

**Situation:** At Okta, reps couldn't build their own sequences, so about 150 requests a month came to a small ops team. Each was built by hand in Outreach, often in bursts around events that pulled us off other work.

**Task:** I noticed about 90% of requests followed one of three fixed formats, which meant the build could be fully automated.

**Action:** Using Claude, I built a Python script that takes the email copy from the requesting team and builds a complete, ready-to-launch sequence in Outreach through its API, with every setting configured to our standards. I worked through several undocumented API limits along the way, including one I resolved with Outreach support.

**Result:** I used it on real requests in production, cutting a build from about 30 minutes to 10 (estimated). Then I took it to our director of Marketing AI strategy, whose team was building an internal AI platform for sales and marketing. He sponsored integrating my tool into that platform and assigned his engineers to move it to the cloud, so any team could request and build sequences through it. I handed off the full script and was working with his engineers on the integration when I left. At rollout, it was projected to save about 45 hours of build time a month (projected).

**Limits:** It ran locally and needed a person to trigger each build and activate the sequence. It also had no protection against duplicate sequences if a build was rerun.

**Today I'd build it as:** a request form feeding an orchestrator like n8n, with an approval step before the build, duplicate protection keyed on the request ID, and failure alerts. That's the same pattern I built in my lead-to-CRM project, and it would replace the Asana form and let reps track their own requests.

## System facts (from build chat)

| Box | Fact |
|---|---|
| Trigger | Drag a .txt file onto one of three macOS Automator apps (one per variant). Manual, a few runs per workday. No orchestrator |
| Input | UTF-8 plain text with labeled sections: sequence name, Email 1 subject, Email 1 to N bodies (N = 3, 4 or 5). Typed from a template or exported from Google Docs as Plain Text. Script stops before any API call if the email count is wrong |
| Runs on | Laptop: macOS system Python 3.9, `requests`, `python-dotenv`. Outreach REST API v2 in production |
| Auth | OAuth 2.0 authorization code grant, run once by hand. Refresh token stored in a local `.env`, exchanged for an access token on each run, rotated token written back |
| API calls | One call per object, IDs chained: token refresh, create sequence (owner, standard prospecting ruleset, business-hours schedule), then per step: create step, create template, link template to step (replies set `isReply: true`), and a final PATCH to set `shareType: shared`. 16, 19 or 23 calls |
| Outputs | One inactive, shared sequence with one template per email. Terminal or log shows the sequence ID and a Done line; Automator shows a success or failure notification. Run log overwritten each run |
| Manual steps | Activate in the Outreach UI (`enabled` is read-only via API). Re-run auth setup when the token breaks or points at the wrong account |
| Failure handling | Fail fast: status-code check raises an error with method, path, status and Outreach's error body. No retry, no timeout, no rollback, no idempotency key. Partial sequences stay and are cleaned up by hand. A rerun always creates a new sequence (happened in testing) |
| Not detected | Success in the wrong Outreach account, a wrong owner ID matching another user, email formatting problems. Found only by checking the UI |
| Limits | Local only (my account lacked Google Cloud project permissions; solved through the director's sponsorship, with his engineers providing cloud access, in progress when I left); Mac must be on; hyperlinks dropped by Google Docs plain-text export; tags and collections not set; no write to the tracking sheet |
| Built how | Prototyped every call by hand in Postman against the sandbox, then built the script with Claude over about 12 versions, then moved to production |

## Ownership

Statuses: Built, Ran, Others owned, Piloted, Proposed.

| Piece | Who | Status | How you'd prove it |
|---|---|---|---|
| Python build script (3 variants) and Outreach API mapping | Me, with Claude | Built | Build chat, technical summary |
| OAuth setup and token rotation | Me, with Claude | Built | Build chat |
| Automator trigger (configured Automator apps), success/failure notification and run log file | Me, with Claude | Built | Build chat |
| API discovery (Postman prototyping, error-body debugging, LinkedIn step type via Outreach support) | Me | Built | Build chat |
| End-to-end production proof and use on a handful of real requests | Me | Built / Ran | Production sequences |
| Copy formatter script (unformatted Google Doc export to the input format) | Me | In progress when I left | |
| Cloud Function with upload form | Me, with Claude | Prototype (mocks only, never deployed) | Build chat |
| Request intake (request form, direct asks) | Requesters submitted; I triaged | Ran | |
| Sequence copy | Requester, SDR manager, copywriter or me | Others owned / Ran | |
| Messaging and duplicate review | Me and an SDR manager | Ran | |
| Manual builds (before the tool) | Me in AMER; others in EMEA and APJ | Ran | |
| Activation in Outreach | Me | Ran | |
| Google Sheet sequence tracker | Builders, pasted by hand | Ran (shared) | |
| Annual fiscal-year refresh | Ops builders | Ran | |
| Pitch to the director of Marketing AI strategy | Me | Ran (secured sponsorship) | |
| Script handoff to the director's engineers | Me (delivered the full script) | Ran | |
| AI marketing app and cloud hosting of the runner | Director's engineering team | In progress, not finished | |
| Team rollout and adoption | Not reached; I left Okta | n/a | |

## Numbers
See `numbers.md`.
