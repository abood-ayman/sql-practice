-- 10_triggers_generated.sql
-- Practice: generated column, trigger for an audit log, trigger that blocks bad data.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small tables.

CREATE TABLE items (
  item_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  qty INTEGER NOT NULL CHECK (qty >= 0),
  unit_price REAL NOT NULL,
  total_value REAL GENERATED ALWAYS AS (qty * unit_price) VIRTUAL
);
CREATE TABLE item_log (
  log_id INTEGER PRIMARY KEY,
  item_id INTEGER,
  old_qty INTEGER,
  new_qty INTEGER
);

-- 1. Trigger: write a log row every time qty changes.
CREATE TRIGGER trg_qty_log AFTER UPDATE OF qty ON items
WHEN OLD.qty <> NEW.qty
BEGIN
  INSERT INTO item_log (item_id, old_qty, new_qty) VALUES (OLD.item_id, OLD.qty, NEW.qty);
END;

-- 2. Trigger: refuse a price of zero or less.
CREATE TRIGGER trg_price_check BEFORE INSERT ON items
WHEN NEW.unit_price <= 0
BEGIN
  SELECT RAISE(ABORT, 'unit_price must be above 0');
END;

INSERT INTO items (name, qty, unit_price) VALUES ('Gloves', 10, 2.5), ('Helmets', 4, 12.0);

-- 3. The generated column is calculated for us.
SELECT name, qty, unit_price, total_value FROM items;

-- 4. Update qty: the trigger logs it, total_value follows.
UPDATE items SET qty = 7 WHERE name = 'Gloves';
SELECT name, total_value FROM items WHERE name = 'Gloves';
SELECT * FROM item_log;

-- 5. An update that does not change qty adds no log row.
UPDATE items SET qty = 7 WHERE name = 'Gloves';
SELECT COUNT(*) AS log_rows FROM item_log;

-- 6. The price trigger refuses a bad row (this statement fails on purpose).
INSERT INTO items (name, qty, unit_price) VALUES ('Free thing', 1, 0);
