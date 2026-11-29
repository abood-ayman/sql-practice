-- 63_json_in_sqlite.sql
-- Practice: reading JSON stored in a text column with json_extract and json_each (SQLite JSON functions).
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Note: other databases use different names (SQL Server: JSON_VALUE and OPENJSON). Not run there.
-- Self-contained: it makes its own small table.

CREATE TABLE events (id INTEGER PRIMARY KEY, payload TEXT);
INSERT INTO events VALUES
 (1,'{"user":"u1","action":"login","tags":["web","mobile"]}'),
 (2,'{"user":"u2","action":"purchase","amount":40,"tags":["web"]}'),
 (3,'{"user":"u1","action":"purchase","amount":25.5,"tags":[]}'),
 (4,'{"user":"u3","action":"login"}');   -- no tags key and no amount key on purpose

-- Pull single values out. A missing key gives NULL, not an error.
SELECT id, json_extract(payload,'$.user') AS usr, json_extract(payload,'$.amount') AS amount
FROM events ORDER BY id;
-- Expected: 1|u1|NULL, 2|u2|40, 3|u1|25.5, 4|u3|NULL

-- Filter and total on a JSON field.
SELECT json_extract(payload,'$.user') AS usr, SUM(json_extract(payload,'$.amount')) AS spent
FROM events
WHERE json_extract(payload,'$.action') = 'purchase'
GROUP BY usr ORDER BY usr;
-- Expected: u1|25.5, u2|40

-- Turn a JSON array into rows with json_each (one row per tag). Events with no tags give no rows.
SELECT e.id, t.value AS tag
FROM events e, json_each(e.payload,'$.tags') t
ORDER BY e.id, t.value;
-- Expected: 1|mobile, 1|web, 2|web

-- Count events per tag.
SELECT t.value AS tag, COUNT(*) AS n
FROM events e, json_each(e.payload,'$.tags') t
GROUP BY t.value ORDER BY n DESC, tag;
-- Expected: web|2, mobile|1

-- Keep events that have NO tags at all, including the ones missing the key.
SELECT id FROM events e
WHERE NOT EXISTS (SELECT 1 FROM json_each(e.payload,'$.tags'))
ORDER BY id;
-- Expected: 3, 4
