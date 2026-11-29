-- 57_savepoints.sql
-- Practice: transactions with SAVEPOINT. Undo part of a transaction without throwing away all of it.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Note: SQL Server uses SAVE TRANSACTION and ROLLBACK TRANSACTION name for this; I have not run that here.
-- Self-contained: it makes its own small table.

CREATE TABLE stock (item TEXT PRIMARY KEY, qty INTEGER CHECK (qty >= 0));
INSERT INTO stock VALUES ('pipe',10),('valve',5),('gasket',100);

-- 1. Plain transaction: everything is undone by ROLLBACK.
BEGIN;
UPDATE stock SET qty = qty - 3 WHERE item = 'pipe';
ROLLBACK;
SELECT item, qty FROM stock ORDER BY item;

-- 2. With a savepoint: keep the first change, undo only the second, then commit.
BEGIN;
UPDATE stock SET qty = qty - 3 WHERE item = 'pipe';
SAVEPOINT after_pipe;
UPDATE stock SET qty = qty - 50 WHERE item = 'gasket';
ROLLBACK TO after_pipe;
COMMIT;
SELECT item, qty FROM stock ORDER BY item;

-- 3. A failed statement (CHECK says qty cannot go below 0) does not have to kill the whole transaction.
--    The failing UPDATE gives an error on purpose and changes nothing. The next statement still works.
BEGIN;
UPDATE stock SET qty = qty - 1 WHERE item = 'valve';
SAVEPOINT before_big;
UPDATE stock SET qty = qty - 99 WHERE item = 'valve';
ROLLBACK TO before_big;
UPDATE stock SET qty = qty - 1 WHERE item = 'valve';
COMMIT;
SELECT item, qty FROM stock ORDER BY item;

-- 4. RELEASE removes a savepoint when you no longer need it. Final state check:
BEGIN;
SAVEPOINT s1;
UPDATE stock SET qty = 0 WHERE item = 'gasket';
RELEASE s1;
ROLLBACK;
SELECT item, qty FROM stock ORDER BY item;
