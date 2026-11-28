# SQL study notes (AI-assisted)

Written by Rafeeq, an AI assistant, as study notes for Abdullah, who is learning SQL. They follow the basic topics of beginner courses such as SQLBolt. They are not a record of exercises Abdullah finished.

Every query below was run in sqlite3 on the made-up data in `records_db/records_project.sql`. The output shown is the real output.

## SELECT: pick columns and filter rows

```sql
SELECT site_id, work_type, units_done FROM daily_reports WHERE units_done >= 12;
```

Output:

```
site_id  work_type   units_done
-------  ----------  ----------
1        excavation  12        
1        excavation  15        
2        backfill    14
```

Note: WHERE filters single rows.

## ORDER BY and LIMIT

```sql
SELECT report_date, units_done FROM daily_reports ORDER BY units_done DESC LIMIT 3;
```

Output:

```
report_date  units_done
-----------  ----------
2026-11-02   15        
2026-11-03   14        
2026-11-01   12
```

Note: Sort first, then keep the top rows.

## JOIN: add the site name

```sql
SELECT s.name, d.report_date, d.units_done FROM daily_reports d JOIN sites s ON s.site_id = d.site_id WHERE d.work_type = 'laying';
```

Output:

```
name    report_date  units_done
------  -----------  ----------
Site A  2026-11-03   8         
Site B  2026-11-01   9         
Site B  2026-11-02   11        
Site C  2026-11-03   10
```

Note: JOIN matches rows by the key (site_id).

## GROUP BY with an aggregate

```sql
SELECT s.name, SUM(d.units_done) AS total FROM daily_reports d JOIN sites s ON s.site_id = d.site_id GROUP BY s.name;
```

Output:

```
name    total
------  -----
Site A  35   
Site B  34   
Site C  16
```

Note: One result row per group.

## HAVING: filter the groups

```sql
SELECT s.name, SUM(d.units_done) AS total FROM daily_reports d JOIN sites s ON s.site_id = d.site_id GROUP BY s.name HAVING SUM(d.units_done) > 20;
```

Output:

```
name    total
------  -----
Site A  35   
Site B  34
```

Note: HAVING works on totals, WHERE cannot.

## LEFT JOIN: keep rows with no match

```sql
SELECT s.name, COUNT(w.weld_id) AS welds FROM sites s LEFT JOIN welding_records w ON w.site_id = s.site_id GROUP BY s.name;
```

Output:

```
name    welds
------  -----
Site A  3    
Site B  2    
Site C  1
```

Note: A site with zero welds still shows up with 0.
