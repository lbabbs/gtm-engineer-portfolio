# Lesson 13 SOQL cheat sheet (Salesforce)

SOQL = Salesforce Object Query Language. It reads data from your org and nothing else: no inserts, updates or deletes. Examples use fields that aren't part of the graded S1-S3. Field API names are in `docs/lesson-12/field-spec.md`.

## SQL vs SOQL at a glance
| | SQL (Supabase / Postgres) | SOQL (Salesforce) |
|---|---|---|
| Works on | any relational database | one Salesforce org |
| Can change data | yes (INSERT, UPDATE, DELETE) | no, read only |
| You query | tables: `people` | objects: `Contact` |
| Names | column names: `consent_status` | API names: `Consent_Status__c` |
| All columns | `SELECT *` | no `*`; list fields (`FIELDS(ALL)` exists, max 200 rows) |
| Count | `SELECT COUNT(*) FROM ...` | `SELECT COUNT() FROM ...` |
| Empty values | `IS NULL` / `IS NOT NULL` | `= null` / `!= null` |
| Not equal | `<>` | `!=` |
| Text match | `=` and `LIKE` are case-sensitive; `ILIKE` ignores case | `=` and `LIKE` ignore case; no `ILIKE` |
| Related data | JOIN (Lesson 14) | dot notation: `Account.Name` |
| Semicolon | ends each query | none |
| Where you run it | Supabase SQL Editor | Web Console (replaced Developer Console) |
| Limits | what your database can handle | Salesforce limits rows and queries per transaction |

## Query shape
```sql
SELECT fields
FROM Object
WHERE conditions
ORDER BY field DESC
LIMIT n
```
Same order as SQL. Keywords and field names aren't case-sensitive.

## Names
- **Objects:** `Account`, `Contact`, `Opportunity`. Custom objects end in `__c`.
- **Standard fields:** `Name`, `Industry`, `NumberOfEmployees`, `FirstName`, `LastName`, `Email`, `Title`, `AccountId`.
- **Custom fields end in `__c`:** `Region__c`, `Size_Band__c`, `Persona__c`, `Consent_Status__c`, `Northstar_Account_ID__c`.
- Use the **API name**, not the label you see on screen ("Employees" on screen is `NumberOfEmployees`).
- To find one: Setup → Object Manager → the object → Fields & Relationships → **Field Name** column.

## WHERE
| Operator | Example |
|---|---|
| `=` / `!=` | `Industry = 'Insurance'` |
| `>` `>=` `<` `<=` | `NumberOfEmployees > 10000` |
| `AND` / `OR` | `Size_Band__c = 'Mid-Market' AND Region__c = 'APAC'` |
| `IN` / `NOT IN` | `Region__c IN ('AMER-East', 'AMER-West')` |
| `LIKE` + `%` | `Title LIKE '%engineer%'` (ignores case) |
| `= null` / `!= null` | `Email = null` |

- Text and picklist values go in single quotes. Numbers, `true`, `false` and `null` don't.
- `=` on text ignores case: `'insurance'` matches Insurance. Postgres wouldn't.

## ORDER BY and LIMIT
```sql
SELECT Name, Industry
FROM Account
WHERE Size_Band__c = 'Mid-Market'
ORDER BY Name ASC
LIMIT 10
```
`ORDER BY ... DESC NULLS LAST` puts empty values at the bottom.

## Counting
```sql
SELECT COUNT() FROM Account WHERE Size_Band__c = 'Mid-Market'
```
`COUNT()` with empty parentheses returns just the number (the result shows a total size, no rows). `COUNT(Id)` also works, but returns an aggregate result labeled `expr0`.

## Relationships: reaching the parent with a dot
A Contact's `Account` lookup (the foreign key from Lesson 11) lets you read the parent's fields from the child:
```sql
SELECT LastName, Title, Account.Name, Account.Industry
FROM Contact
WHERE Account.Industry = 'Insurance'
LIMIT 10
```
- Works in SELECT, WHERE and ORDER BY.
- Standard lookups use the relationship name (`Account`). Custom lookups end in `__r` (`My_Lookup__r.Name`).
- The other direction (parent to children) uses a subquery: `SELECT Name, (SELECT LastName FROM Contacts) FROM Account`. Not needed today.

## Dates (not needed today, good to know)
- Date literals take no quotes: `CreatedDate = TODAY`, `CreatedDate = LAST_N_DAYS:30`.
- Exact datetimes take no quotes either: `CreatedDate > 2026-12-01T00:00:00Z`.

## Running it in Web Console
1. Gear icon → Web Console.
2. Type the query in a `.soql` file, highlight it.
3. Cmd+Shift+P → **SFDX: Execute SOQL Query with Currently Selected Text** → REST API.
4. Results and the total row count appear in the Output panel.
Fallback: the **Text Editor ▾** dropdown → SOQL Builder → **Run Query**.

## Common errors
| Message | Usual cause |
|---|---|
| `No such column 'X' on entity 'Contact'` | label instead of API name, or a missing `__c` |
| `unexpected token: ';'` | a semicolon at the end |
| `unexpected token: '*'` | `SELECT *` |
| `Didn't understand relationship 'X'` | wrong relationship name; standard is `Account`, custom ends in `__r` |
| 0 rows | value spelled differently from the picklist value |
