-- 55_overlap_double_booking.sql
-- Practice: finding overlapping date ranges (double bookings) with a self join, and blocking them with a trigger.
-- Written with AI help while I learn SQL. Made-up data. Tested in SQLite.
-- Self-contained: it makes its own small table.

CREATE TABLE bookings (id INTEGER PRIMARY KEY, room TEXT, start_d TEXT, end_d TEXT);
INSERT INTO bookings VALUES
 (1,'R1','2026-03-01','2026-03-05'),
 (2,'R1','2026-03-04','2026-03-08'),   -- overlaps 1
 (3,'R1','2026-03-08','2026-03-10'),   -- starts the day 2 ends: touches, no overlap (end is exclusive)
 (4,'R2','2026-03-01','2026-03-05'),
 (5,'R2','2026-03-10','2026-03-12');

-- 1. Two ranges overlap when each starts before the other ends. Here end_d is exclusive (check-out day).
--    a.id < b.id lists each pair once and never pairs a row with itself.
SELECT a.id AS first_id, b.id AS second_id, a.room
FROM bookings a JOIN bookings b ON a.room = b.room AND a.id < b.id AND a.start_d < b.end_d AND b.start_d < a.end_d
ORDER BY a.id, b.id;

-- 2. How many overlapping pairs per room.
SELECT a.room, COUNT(*) AS overlapping_pairs
FROM bookings a JOIN bookings b ON a.room = b.room AND a.id < b.id AND a.start_d < b.end_d AND b.start_d < a.end_d
GROUP BY a.room ORDER BY a.room;

-- 3. Before inserting: is a new booking R1, 2026-03-09 to 2026-03-11 free? Count the clashes; 1 means taken (booking 3).
SELECT COUNT(*) AS clashes FROM bookings WHERE room = 'R1' AND start_d < '2026-03-11' AND '2026-03-09' < end_d;

-- 4. A trigger can refuse a clashing insert. RAISE(ABORT, ...) stops the statement with a message.
CREATE TRIGGER no_double_booking BEFORE INSERT ON bookings
WHEN EXISTS (SELECT 1 FROM bookings WHERE room = NEW.room AND start_d < NEW.end_d AND NEW.start_d < end_d)
BEGIN SELECT RAISE(ABORT, 'room already booked for these dates'); END;

-- The next insert fails on purpose and prints the message. The one after is free, so it works.
INSERT INTO bookings VALUES (6,'R1','2026-03-09','2026-03-11');
INSERT INTO bookings VALUES (7,'R1','2026-03-10','2026-03-12');
SELECT id, room, start_d, end_d FROM bookings WHERE id >= 6 ORDER BY id;
