# Northstar field ownership contract (Account)

Lesson 15. Synthetic data, Salesforce Developer Edition org. One page.

**Purpose (your words, 1-2 sentences):**


## Systems
| System | Role in this sandbox |
|---|---|
| Northstar source (`labs/northstar-data/data/accounts.csv`) | Stands in for the company's source data and enrichment provider. Clay takes over enrichment in Module 6. |
| Salesforce | The CRM where reps, RevOps and Flows work on accounts. |
| n8n | Moves data from the source into Salesforce. Owns no field. |

## Write rules (how the n8n sync treats a field)
| Rule | Meaning |
|---|---|
| Always | The sync overwrites Salesforce on every run. |
| Create only | The sync sets it when it creates the account. After that, Salesforce owns it. |
| Fill if blank | The sync writes it only when Salesforce is empty. |
| Never | The sync never writes it. |

## Fields
| Field | API name | Owner | Write rule | Why |
|---|---|---|---|---|
| Northstar Account ID | Northstar_Account_ID__c | | | |
| Account Name | Name | | | |
| Canonical Domain | Canonical_Domain__c | | | |
| Industry | Industry | | | |
| Employees | NumberOfEmployees | | | |
| Size Band | Size_Band__c | | | |
| Region | Region__c | | | |
| Northstar Owner ID (AE) | Northstar_Owner_ID__c | | | |
| Northstar SDR ID | Northstar_SDR_ID__c | | | |
| Type (lifecycle: Prospect, Customer) | Type | | | |

## Conflict rule
When the source and Salesforce disagree on a field, who wins and what happens to the other value:


## What the sync never does
-
-

## Changing this contract
Who approves a change, and where it's recorded:

