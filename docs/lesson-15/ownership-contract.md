# Northstar field ownership contract (Account)

Lesson 15. Synthetic data, Salesforce Developer Edition org. One page.

**Purpose (your words, 1-2 sentences): Keep source data current in salesforce without undoing reps accurate changes but also make sure important fields are not being manually overwritten with incorrect data.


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
| Northstar Account ID | Northstar_Account_ID__c |Seed Data |Always |This is match key itself, no reason to change it in salesforce |
| Account Name | Name | Seed Data |Always |This field should not be updated by reps, only edge case is the company changes names or gets acquired or merges. Then a manual change or new accout needs to be created |
| Canonical Domain | Canonical_Domain__c |Seed Data |Always |Same as account name, but there are potential edge case changes that may need to occur |
| Industry | Industry |Seed Data |Always |Same as account, only edge cases exist for a change |
| Employees | NumberOfEmployees |Enrichment tool |Create Only |This number changes frequently and needs to be updated with current figure. Limit it to only enrichment tool allowed to change it so we know where the number is from |
| Size Band | Size_Band__c |Enrichment tool through employee field in salesforce |Never | |
| Region | Region__c |Enrichment tool |create only |Potentially changes and enrichment tool will have this infor to update when changes occur |
| Northstar Owner ID (AE) | Northstar_Owner_ID__c |salesforce |create only |Reps can leave or change roles, ownership needs to be agile to give reps ownership and proper permissions on meetings, opps, etc |
| Northstar SDR ID | Northstar_SDR_ID__c |Salesforce |create only |Reps can leave or change roles, ownership needs to be agile to give reps ownership and proper permissions on meetings, opps, etc |
| Type (lifecycle: Prospect, Customer) | Type |Salesforce |Create only |This is discovered through sales conversation and closing active deals, reps have the most updated info here. Can be automated to align with associated opportunity statuses |

## Conflict rule
When the source and Salesforce disagree on a field, who wins and what happens to the other value:


## What the sync never does
- never delete records that are not in the source data
- 

## Changing this contract
Who approves a change, and where it's recorded:

