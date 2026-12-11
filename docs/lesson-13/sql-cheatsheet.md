# Lesson 13 SQL cheat sheet (Postgres in Supabase)

Every example runs on the Northstar seed, on tables or columns that aren't one of the graded queries. Results checked on a local Postgres 16 load of the same seed.sql.

## How to attack any prompt
Answer four questions before typing:
1. **Which table?** (FROM)
2. **Which columns do I want to see?** (SELECT)
3. **Which rows do I keep?** (WHERE)
4. **Sorted, cut off, or counted?** (ORDER BY, LIMIT, COUNT)

## Clause order (always this order, skip what you don't need)
```sql
SELECT   columns
FROM     table
WHERE    conditions
ORDER BY column DESC
LIMIT    n;
```

## Rules that cause most errors
- **Values in single quotes:** `'SDR'`. Double quotes mean a column or table name.
- **Values are case-sensitive:** `'sdr'` doesn't match `SDR`. Keywords and column names aren't (`select` = `SELECT`).
- **Numbers and true/false get no quotes:** `confidence >= 0.8`, `is_canonical = false`.
- **Commas between columns, none after the last:** `SELECT name, role FROM`.
- **End with `;`**. To run one query, highlight it, then Run.
- `--` starts a comment. Supabase ignores the rest of that line.

## SELECT: pick columns
```sql
SELECT * FROM users;                -- every column (fine for looking, avoid in saved queries)
SELECT name, role FROM users;       -- just these columns, in this order
SELECT name, upper(name) AS shouting FROM users;  -- AS renames a result column
```

## WHERE: keep rows
| Operator | Meaning | Example |
|---|---|---|
| `=` | equals | `role = 'AE'` |
| `<>` | not equal | `role <> 'SDR'` (5 rows) |
| `>` `>=` `<` `<=` | compare numbers and dates | `confidence >= 0.8` |
| `AND` | both must be true (fewer rows) | `type = 'funding_round' AND confidence >= 0.8` (6 rows) |
| `OR` | either can be true (more rows) | `role = 'SDR' OR role = 'AE'` |
| `IN (...)` | matches any in a list | `role IN ('SDR', 'AE')` (8 rows) |
| `ILIKE` | text match, ignores case; `%` = anything | `domain ILIKE '%bank%'` (10 rows) |
| `LIKE` | same, but case-sensitive | |
| `IS NULL` | has no value | `region IS NULL` (2 rows) |
| `IS NOT NULL` | has a value | |

```sql
SELECT signal_id, type, confidence
FROM signals
WHERE type = 'funding_round' AND confidence >= 0.8;
```
**NULL trap:** `region = NULL` returns nothing, ever. NULL means "unknown", and unknown never equals anything. Always `IS NULL`.

## ORDER BY and LIMIT: sort, then cut off
```sql
SELECT signal_id, confidence
FROM signals
ORDER BY confidence DESC   -- DESC = biggest first; ASC (the default) = smallest first
LIMIT 3;                   -- SIG-0016 0.98, SIG-0041 0.97, SIG-0003 0.96
```
LIMIT without ORDER BY gives you 3 rows in no guaranteed order. "Top N" always needs both.

## COUNT: one number back
```sql
SELECT COUNT(*) FROM account_domains WHERE is_canonical = false;   -- 19: counts rows
SELECT COUNT(DISTINCT account_id) FROM signals;                     -- 41: counts unique values
```
Two counts side by side, with names:
```sql
SELECT COUNT(*) AS signal_rows,
       COUNT(DISTINCT account_id) AS accounts_with_signals
FROM signals;              -- 83 and 41
```
Reading it: 83 signals across 41 accounts, so many accounts have more than one. When the two numbers differ on an ID column that should be unique, you've found duplicates.
`COUNT(column)` (no DISTINCT) skips NULLs. `COUNT(*)` counts every row.

## Dates and times
Timestamps compare like numbers. Write the date in quotes, year first:
```sql
SELECT COUNT(*) FROM signals WHERE observed_at >= '2026-11-01';   -- 19
```
`'2026-11-01'` means midnight UTC at the start of that day. `now()` is the current time, but its answer changes every day, so use fixed dates when you need a repeatable result.

## Functions: change a value before comparing
```sql
SELECT name, upper(name) FROM users;        -- ALEX RIVERA
WHERE lower(email_column) = 'a@b.example'   -- matches no matter the capitalization
```
Useful ones: `lower()`, `upper()`, `trim()` (strips spaces at the ends).

## Common errors
| Error | Usual cause |
|---|---|
| `column "x" does not exist` | typo, or a value in double quotes instead of single |
| `relation "x" does not exist` | wrong table name |
| `syntax error at or near "..."` | missing comma, extra comma, or clauses in the wrong order |
| 0 rows, no error | value spelled or capitalized differently from the data |
| Too many rows | missing WHERE, or OR where you meant AND |

## SOQL differences (for S1-S3)
- Objects and API names: `FROM Contact`, `Consent_Status__c`, `NumberOfEmployees`.
- No `SELECT *`. List the fields.
- Count with `SELECT COUNT() FROM Contact WHERE ...`.
- Parent fields with a dot from the child: `SELECT LastName, Account.Name FROM Contact`.
- `LIKE` is case-insensitive. No `ILIKE`.
- Run in Developer Console → Query Editor → Execute.
