-- 29_bulk_update_from_table.sql
-- Practice: fixing many rows at once using values from another table, safely (preview first, then update, then check).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite (UPDATE ... FROM needs SQLite 3.33 or newer).
-- Self-contained: it makes its own small tables.

CREATE TABLE items (item_id INTEGER PRIMARY KEY, name TEXT NOT NULL, unit_price INTEGER, category TEXT);
CREATE TABLE price_fixes (item_id INTEGER PRIMARY KEY, new_price INTEGER NOT NULL);
INSERT INTO items VALUES (1,'pipe',10,'metal'),(2,'valve',25,'metal'),(3,'tape',NULL,'misc'),(4,'bolt',1,'metal');
INSERT INTO price_fixes VALUES (2,28),(3,5),(9,70);

-- 1. Preview first: which rows would change, and from what to what. Item 9 is in the fixes but not in items, so it matches nothing.
SELECT i.item_id, i.name, i.unit_price AS old_price, f.new_price FROM items i JOIN price_fixes f ON f.item_id = i.item_id ORDER BY i.item_id;

-- 2. Fixes that match no item (check these before updating).
SELECT f.item_id FROM price_fixes f LEFT JOIN items i ON i.item_id = f.item_id WHERE i.item_id IS NULL;

-- 3. Do the update with UPDATE ... FROM.
UPDATE items SET unit_price = f.new_price FROM price_fixes f WHERE items.item_id = f.item_id;

-- 4. Check: 2 rows changed, the others did not.
SELECT item_id, name, unit_price FROM items ORDER BY item_id;

-- 5. The older style that works in any version: a correlated subquery. The WHERE EXISTS matters. Without it, items with no fix would be set to NULL.
UPDATE items SET unit_price = (SELECT new_price FROM price_fixes f WHERE f.item_id = items.item_id)
WHERE EXISTS (SELECT 1 FROM price_fixes f WHERE f.item_id = items.item_id);

-- 6. Fill remaining empty prices with a default, then count what is still empty (should be 0).
UPDATE items SET unit_price = 0 WHERE unit_price IS NULL;
SELECT COUNT(*) AS still_empty FROM items WHERE unit_price IS NULL;
