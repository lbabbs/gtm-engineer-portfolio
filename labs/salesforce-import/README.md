# salesforce-import (Lesson 12)

Turns the Northstar seed CSVs into Data Import Wizard files. Synthetic data only.

```
python3 labs/salesforce-import/prepare_import.py
```

| File in out/ | Rows | Import as | Match on |
|---|---|---|---|
| sf_accounts.csv | 50 | Accounts and Contacts, add new and update | Account: Northstar Account ID |
| sf_contacts.csv | 206 | Don't use: repeats each account, so the wizard's account upsert fails and contacts come in unlinked | |
| sf_contacts_pass1.csv to pass6.csv | 50, 50, 39, 33, 22, 12 | Accounts and Contacts, add new and update, one file at a time | Contact: Northstar Person ID; Account: Northstar Account ID |
| sf_accounts_update_test.csv | 3 | Accounts and Contacts, update existing | Account: Northstar Account ID |

Headers match the field labels in [docs/lesson-12/field-spec.md](../../docs/lesson-12/field-spec.md), so the wizard auto-maps most columns.
Each contact row carries its account's Northstar Account ID, which is how the wizard links the contact to the existing account.
The update test adds 1,000 employees to ACC-0001, 0002 and 0003. Success: 0 created, 3 updated, account count still 50.

Never hand-edit out/. Change the seed generator or this script and rerun.
