# Transactions and ACID (study notes)

Written with AI help while I learn SQL. Made-up data. Every result below was run in SQLite.

## Setup
```sql
CREATE TABLE accounts(id INTEGER PRIMARY KEY, owner TEXT, balance INT CHECK(balance >= 0));
INSERT INTO accounts VALUES (1,'A',100),(2,'B',50);
```

## ACID in one line each
- Atomicity: all the steps of a transaction happen, or none do.
- Consistency: the data always follows the rules (here, balance >= 0).
- Isolation: transactions do not see each other's half-finished work.
- Durability: once committed, the change stays.

## 1. COMMIT: a transfer of 30 from A to B
```sql
BEGIN;
UPDATE accounts SET balance = balance - 30 WHERE id = 1;
UPDATE accounts SET balance = balance + 30 WHERE id = 2;
COMMIT;
SELECT * FROM accounts;
```
```
1|A|70
2|B|80
```

## 2. ROLLBACK: undo the half-done work
```sql
BEGIN;
UPDATE accounts SET balance = balance - 60 WHERE id = 1;
SELECT * FROM accounts;   -- A shows 40 inside the transaction
ROLLBACK;
SELECT * FROM accounts;   -- A is back to 100
```
```
1|A|40      (inside)
1|A|100     (after ROLLBACK)
```

## 3. A constraint protects consistency
```sql
UPDATE accounts SET balance = balance - 500 WHERE id = 1;
```
```
Error: CHECK constraint failed: balance>=0
```
The bad change is refused, so the table never holds a negative balance.

## What I take from this
- Wrap steps that belong together in BEGIN ... COMMIT.
- If one step fails, ROLLBACK so the data is not left half changed.
- Constraints are the last line of defense for consistency.
