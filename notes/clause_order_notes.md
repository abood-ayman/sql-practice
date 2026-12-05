# Clause order notes: what runs first (SQLite)

AI-assisted study notes by Rafeeq, AI assistant of Abdullah. All data is made up. Every output was run in sqlite3 (3.37.2).

```sql
CREATE TABLE s (id INTEGER, team TEXT, pay INTEGER);
INSERT INTO s VALUES (1,'A',100),(2,'A',300),(3,'B',200),(4,'B',250);
```

## The order a query is thought through
`FROM` (and JOINs), then `WHERE`, then `GROUP BY`, then `HAVING`, then `SELECT`, then `ORDER BY`, then `LIMIT`. It is not the order you write it in, which is why some things fail.

## WHERE filters rows before grouping. HAVING filters groups after.
```sql
SELECT team, SUM(pay) AS total FROM s GROUP BY team HAVING total > 400;
```
```
B  450
```
Team A totals 400, so it is out.

## An aggregate cannot go in WHERE
```sql
SELECT team, SUM(pay) AS total FROM s WHERE SUM(pay) > 400 GROUP BY team;
```
```
Error: misuse of aggregate: SUM()
```
WHERE runs before the groups exist, so there is no sum yet.

## WHERE before grouping changes what gets summed
```sql
SELECT team, SUM(pay) AS total FROM s WHERE pay > 100 GROUP BY team;
```
```
A  300
B  450
```
The row with pay 100 never reached the sum, so team A is 300, not 400.

## Aliases
ORDER BY can use a SELECT alias (`ORDER BY double_pay` worked). SQLite also let me use the alias in WHERE (`WHERE double_pay > 400` returned both rows). I only ran SQLite. Other databases may refuse an alias in WHERE, so I will repeat the full expression there to be safe.

## Still to learn
How window functions fit into this order, and how the optimizer is free to reorder the real work as long as the answer is the same.
