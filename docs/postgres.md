# PostgreSQL Database Administration Cheatsheet 🐘

Quick-reference for connecting, inspecting, exporting, and restoring PostgreSQL databases.

## Database Console Connections

* **Start psql Shell**:
  ```bash
  psql -h localhost -p 5432 -U postgres -d mydatabase
  ```
  *Shortcut: `pg-connect` (uses configured defaults)*

* **List User Tables**:
  ```bash
  psql -d mydatabase -c "\dt"
  ```
  *Shortcut: `pg-tables`*

---

## Remote Queries Execution

* **Run Inline SQL Statement**:
  ```bash
  psql -d mydatabase -c "SELECT count(*) FROM users;"
  ```
  *Shortcut: `pg-query "SELECT count(*) FROM users;"`*

---

## Database Backups & Restores

* **Export Database Dump (Binary custom format)**:
  ```bash
  pg_dump -h localhost -U postgres -F c -b -v -f backup.dump mydatabase
  ```
  *Shortcut: `pg-dump-db backup.dump`*

* **Restore Database Dump**:
  ```bash
  pg_restore -h localhost -U postgres -d mydatabase -v backup.dump
  ```
  *Shortcut: `pg-restore-db backup.dump` (asks for confirmation first)*
