# records_db

A small made-up database for practicing SQL. It is inspired by the kind of site records I kept in Excel. All data is invented. Written with AI help (Rafeeq, my AI assistant) while I learn SQL, and run in SQLite.

## How the tables connect

```mermaid
erDiagram
    sites ||--o{ daily_reports : "has"
    sites ||--o{ welding_records : "has"
    sites {
        int site_id PK
        text name
        text city
    }
    daily_reports {
        int report_id PK
        int site_id FK
        text report_date
        text work_type
        int units_done
    }
    welding_records {
        int weld_id PK
        int site_id FK
        text weld_date
        text inspector
        int passed
    }
```

One site has many daily reports and many welding records. Both child tables point to `sites` with `site_id`.

## What it shows
- Primary keys, foreign keys and CHECK constraints (`units_done >= 0`, `passed` is 0 or 1).
- Why records go in separate tables instead of one wide sheet (a site's name and city are stored once).
- JOIN across the tables, and GROUP BY / HAVING for totals per site.

## Files
- `records_project.sql`: creates the tables and loads the made-up rows.
- `records_queries.sql`: 10 example queries on it.

Run it: `sqlite3 records.db < records_project.sql`
