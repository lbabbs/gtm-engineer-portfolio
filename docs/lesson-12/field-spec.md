# Lesson 12: Salesforce field spec (Northstar)

Synthetic data. Salesforce Developer Edition org. Every custom field's API name ends in `__c`.

## Account

| Field label | API name | Type | Settings | Maps from | Why it exists |
|---|---|---|---|---|---|
| Account Name | Name | standard | required | name | Display name. Names change, so it's never the match key. |
| **Northstar Account ID** | Northstar_Account_ID__c | Text(20) | **Unique, External ID**, case-insensitive | account_id | The stable key. Re-imports and future syncs match on it, so they update instead of duplicating. |
| Canonical Domain | Canonical_Domain__c | Text(255) | Unique (not External ID) | canonical_domain | Inbound matching looks up the domain. Aliases stay in account_domains for now. |
| Industry | Industry | standard picklist | add 3 values first (see below) | industry | Segmentation. |
| Employees | NumberOfEmployees | standard number | | employee_count | Sizing. The update test changes this field. |
| Size Band | Size_Band__c | Picklist | Enterprise, Mid-Market | size_band | Routing and reporting. |
| Region | Region__c | Picklist | AMER-West, AMER-East, AMER-Central, EMEA, APAC | region | Territory. |
| Northstar Owner ID | Northstar_Owner_ID__c | Text(10) | | owner_id | Northstar AE as a source ID. The org has one real user, so Salesforce Owner stays you. Lesson 15 decides who owns ownership. |
| Northstar SDR ID | Northstar_SDR_ID__c | Text(10) | | sdr_id | Same reason, for the SDR. |

**Industry values to add first:** Financial Services, Life Sciences, Consumer Goods. The seed uses them and the standard list doesn't have them. If you skip this, the wizard imports the text anyway, but it shows as a value that isn't in the picklist.

## Contact

| Field label | API name | Type | Settings | Maps from | Why it exists |
|---|---|---|---|---|---|
| **Northstar Person ID** | Northstar_Person_ID__c | Text(20) | **Unique, External ID**, case-insensitive | person_id | The stable key for people. Emails change when people switch jobs; the ID doesn't. |
| First Name / Last Name | FirstName / LastName | standard | Last Name required | first_name / last_name | |
| Email | Email | standard | | email | Contact channel and the inbound matching key, not the record key. |
| Title | Title | standard | | title | |
| Persona | Persona__c | Picklist | Security Leader, IT Leader, Identity Practitioner, Identity Owner, Compliance | persona | Messaging and routing. |
| Consent Status | Consent_Status__c | Picklist | opted_in, unknown, unsubscribed | consent_status | Who may be emailed. 17 people are unsubscribed. |
| Account | AccountId | standard lookup | | via Northstar Account ID | The foreign key from Lesson 11, as a Salesforce lookup. |

## Not imported this lesson
users (no real Salesforce users in the org), account_domains, signals, inbound_events, meetings, opportunities. Lesson 13 onward queries them in SQL.
