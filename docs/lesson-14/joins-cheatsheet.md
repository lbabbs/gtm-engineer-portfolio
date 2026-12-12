# Lesson 14 cheat sheet: JOIN and GROUP BY (Postgres in Supabase)

Examples use tables and columns that aren't graded queries. Results checked on a local Postgres 16 load of the same seed.sql.

## Clause order (always this order, skip what you don't need)
```sql
SELECT   columns
FROM     table_a a
JOIN     table_b b ON b.key = a.key
WHERE    row filter            -- before grouping
GROUP BY column
HAVING   group filter          -- after grouping
ORDER BY column DESC
LIMIT    n;
```

## JOIN: put two tables side by side
A join matches rows where the key column is equal. `a` and `b` are nicknames (aliases) so you can write `a.name` instead of `accounts.name`.
```sql
SELECT p.first_name, a.name
FROM people p
JOIN accounts a ON a.account_id = p.account_id;   -- 206 rows: every person with their account's name
```
Read `ON a.account_id = p.account_id` as "line up each person with the account whose ID they hold." The foreign key from Lesson 13 is the join key.

## INNER vs LEFT
| | Keeps | Use when |
|---|---|---|
| `JOIN` (inner) | only rows with a match on both sides | you only care about matched pairs |
| `LEFT JOIN` | every row from the left (FROM) table; NULLs where there's no match | you need the zeros too, like a funnel |

```sql
-- Accounts owned per user. LEFT JOIN keeps the 7 users who own nothing (owned = 0).
SELECT u.name, u.role, COUNT(a.account_id) AS owned
FROM users u
LEFT JOIN accounts a ON a.owner_id = u.user_id
GROUP BY u.name, u.role
ORDER BY owned DESC;          -- 10 rows. With an inner JOIN: 3 rows, the zeros vanish.
```
`COUNT(a.account_id)` counts non-NULL values, so unmatched rows count as 0. `COUNT(*)` would count them as 1.

**Finding things with no match:** LEFT JOIN, then `WHERE right_table.id IS NULL`.

## Row explosion (fan-out)
If the right table has 2 matching rows, the left row appears twice. Duplicates in either table multiply. That's why funnel counts use `COUNT(DISTINCT id)`, not `COUNT(*)`.

## GROUP BY: one row per group
```sql
SELECT industry, COUNT(*) AS accounts
FROM accounts
GROUP BY industry;            -- one row per industry
```
Rule: every column in SELECT is either in GROUP BY or inside an aggregate (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`). Otherwise Postgres errors with "must appear in the GROUP BY clause."

## WHERE vs HAVING
- `WHERE` filters rows before grouping. It can't see `COUNT(*)`.
- `HAVING` filters groups after counting.
```sql
SELECT industry, COUNT(*) FROM accounts
GROUP BY industry
HAVING COUNT(*) >= 6;         -- Media 8, Financial Services 8, Retail 6
```

## Rates without surprises
- `7 / 16` is `0` in Postgres: whole numbers divide to whole numbers. Use `100.0 * 7 / 16` (43.75).
- `ROUND(x, 1)` for one decimal.
- `NULLIF(denominator, 0)` turns a zero into NULL, so dividing by it returns NULL instead of an error.
