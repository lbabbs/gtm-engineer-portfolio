# Northstar field ownership contract (Account)

Lesson 15. Synthetic data, Salesforce Developer Edition org. One page.

**Purpose:** Keep source data current in Salesforce without undoing reps' accurate changes, and make sure important fields are not manually overwritten with incorrect data.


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
| Northstar Account ID | Northstar_Account_ID__c |Northstar source |Always |This is match key itself, no reason to change it in salesforce |
| Account Name | Name |Northstar source |Always |This field should not be updated by reps, only edge case is the company changes names or gets acquired or merges. Then a manual change may be necessary |
| Canonical Domain | Canonical_Domain__c |Northstar source |Always |Same as account name, but there are potential edge case changes that may need to occur |
| Industry | Industry |Northstar source |Always |Same as account, only edge cases exist for a change |
| Employees | NumberOfEmployees |Northstar source |Always |This number changes frequently and needs to be updated with current figure. Limit it to only enrichment tool allowed to change it so we know where the number is from |
| Size Band | Size_Band__c |Salesforce (Flow from employee field) |Never |Info is updated using salesforce flow from employee field. Runs within salesforce only on every save|
| Region | Region__c |Northstar source |Always |Potentially changes and enrichment tool will have this info to update when changes occur |
| Northstar Owner ID (AE) | Northstar_Owner_ID__c |Salesforce |Create only |Reps can leave or change roles, ownership needs to be agile to give reps ownership and proper permissions on meetings, opps, etc |
| Northstar SDR ID | Northstar_SDR_ID__c |Salesforce |Create only |Reps can leave or change roles, ownership needs to be agile to give reps ownership and proper permissions on meetings, opps, etc |
| Type (lifecycle: Prospect, Customer) | Type |Salesforce |Never |This is discovered through sales conversation and closing active deals, reps have the most updated info here. Can be automated to align with associated opportunity statuses |

## Conflict rule
When the source and Salesforce disagree on a field, who wins and what happens to the other value:

- The listed owner wins. 
- If the source owns the field then it overwrites. If Salesforce owns the field then the value is left on next sync.
- The dry run lists every change before anything is written


## What the sync never does
- If a field is not in this contract, the sync does not write it.
- Sync only matches on Northstar Account ID, never on name or domain

## Changing this contract
Who approves a change, and where it's recorded:
- I am in charge of changes
- I will update this file when changes occur
- Before a change goes live the workflow needs to be updated and the change needs to be documented plus a dry run test.
- To start syncing a new field, add it to this contract first and decide its owner.