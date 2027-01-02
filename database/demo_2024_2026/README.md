# RoadSafe Melaka • 2024–2026 demo import

Use one copy of this folder from the same commit for all five owners. These are fictional records for a workshop. No files, emails, SMS or real accounts are required. No website build is involved.

## Before the import

1. Start on isolated copies of all five databases. The expected baseline is the [five schemas and original sample rows at f41215d](https://github.com/weixiang44/road_safeW2/tree/f41215d8e0d0d387c3594fdf4c000444168a8723/database). Existing demo accounts stay unchanged. **Never rerun the original 01_schema.sql on a populated database. It drops tables.** The files here are additional rows only. Do not paste them into the original installation scripts.
2. Compare the actual columns, sizes, required fields, indexes, triggers and lookup values with that revision, particularly INVOLVED_PERSON.ic_number, USERS.remember_token and VLT0009. Compare the current shared Hub and Laravel code with the checked versions before using a changed schema. Live databases and the latest shared Windows workspace were unavailable for verification.
3. Pause application writes and background jobs across all five systems. Keep them paused through verification. Make coordinated, restorable backups including existing data, routines, triggers and sequences. Use cPanel or a full MySQL dump for DB1 and DB3, a full SQL Server backup for DB2 and pg_dump custom archives for DB4 and DB5. Record the backup names and test restoring to separate databases. Keep the backups outside Git.
4. Each owner runs the matching **_check.sql** file below on the correct database. These are read-only. Review every result set. All conflicts and missing_or_changed counts must be zero. If a column is missing, lookup differs, a key overlaps or the client reports an error, stop before any imports. Reconcile the affected data across modules. Never renumber one script alone.
5. Compare current_rows with sample_rows. Any difference means the targets may change. Review existing rows and additional constraints before proceeding. These scripts append fixed quantities. They do not trim, replace, or top up a modified database. Checks cover incoming key ranges or explicit keys and selected lookup values. They cannot detect every local customization or missing cross-server relationship.
6. Confirm all owners are ready. Allow space for indexes, transaction logs and backups. The optional DB5 audit trigger also writes one audit record per insert. No fake sign-in logs, reference data, backups or AI predictions are supplied.

## Run once in this order

For each row, use the same stem with **_check.sql** before import and **_verify.sql** after import. For example, run 01_users_check.sql, then 01_users.sql, then 01_users_verify.sql. Run all five preflight checks before the first write. Run whole files in separate fresh connections with stop-on-error enabled. Do not run the directory as a batch.

| Order | Owner and target | Import file | Depends on |
|---|---|---|---|
| 1 | DB1 MySQL or MariaDB, user database | [01_users.sql](01_users.sql) | Existing roles and organizations |
| 2 | DB2 SQL Server, roadsafe_report | [02_reports.sql](02_reports.sql) | DB1 users. Verification case links resolve after step 3 |
| 3 | DB3 MySQL or MariaDB, case database | [03_cases.sql](03_cases.sql) | DB1 officers, DB2 locations and existing case lookups |
| 4 | DB4 PostgreSQL, roadsafe_inspection | [04_inspections.sql](04_inspections.sql) | DB1 inspectors and DB3 cases |
| 5 | DB5 PostgreSQL, roadsafe_enforcement | [05_enforcement.sql](05_enforcement.sql) | DB1 police, DB3 people and cases, existing violation types |
| 6 optional | DB3 case database | [06_case_metadata.sql](06_case_metadata.sql) | Step 3 and safe handling of missing previews |
| 7 optional | DB5 enforcement database | [07_violation_metadata.sql](07_violation_metadata.sql) | Step 5 and safe handling of missing previews |

### Client instructions

- **MySQL and MariaDB** — Select the exact cPanel database. Use InnoDB tables with foreign keys enabled. In a command prompt or Bash opened in this folder, replace HOST, USER and DATABASE in the example below. Use the password prompt. Do not use --force. If using phpMyAdmin, use Import, SQL, UTF-8 and disable partial import and continuation on errors. Prefer the command line if upload or timeout limits apply. The import sets strict SQL mode for its connection. A client that continues after an error can commit a partial MySQL batch.
- **SQL Server** — In SSMS choose roadsafe_report from the database selector, open the file and execute the whole script once. No GO separators are required. The import uses XACT_ABORT, TRY/CATCH and batches of at most 200 rows.
- **PostgreSQL** — Select the correct database and public schema. Use psql with ON_ERROR_STOP as shown below or execute the entire script in a fresh DBeaver SQL editor. Use an owner or import account with SELECT and INSERT privileges. If public.seq_enforcement_id exists, DB5 also needs SELECT and UPDATE on it. Step 5 advances that sequence through 6696 only when needed. PostgreSQL sequence changes can persist through rollback. Avoid concurrent writes. Audit triggers stay enabled.

```sh
mysql -h HOST -u USER -p DATABASE < 01_users.sql
mysql -h HOST -u USER -p DATABASE < 03_cases.sql
psql -X -v ON_ERROR_STOP=1 -U USER -d roadsafe_inspection -f 04_inspections.sql
psql -X -v ON_ERROR_STOP=1 -U USER -d roadsafe_enforcement -f 05_enforcement.sql
```

### File metadata

**Skip steps 6 and 7 on the current site if download buttons remain active.** These optional scripts add only metadata under demo-metadata/. The schemas require paths. No JPG or PDF exists there. SQL alone cannot hide Laravel download buttons. Have the view owner hide Open, download and image requests for these paths and show “Preview unavailable” before enabling these steps. If the view receives only IDs, have the controller supply a preview flag from the stored path. Check both case evidence and statements, plus violation evidence. Keep real uploads working. Hazard image_url is NULL. No file-size attributes exist in these tables.

## Expected results

Each import commits locally and prints counts. The separate verify files can be rerun safely. Every batch_rows must equal expected_batch. Compare total_rows with the recorded starting count plus additions. Range counts assume a clean preflight. A failure after COMMIT does not undo an import.

| Table | Added | Total on original sample |
|---|---:|---:|
| USERS | 878 | 891 |
| STAFF | 121 | 128 |
| ACCIDENT_VERIFY | 1,026 | 1,069 |
| ACCIDENT_REPORT | 1,041 | 1,087 |
| ACCIDENT_LOCATION | 1,041 | 1,087 |
| ACCIDENT_CASE | 827 | 863 |
| CASE_ASSIGNMENT | 1,197 | 1,247 |
| INVESTIGATION_LOG | 2,616 | 2,683 |
| INVOLVED_VEHICLE | 2,123 | 2,196 |
| INVOLVED_PERSON | 2,753 | 2,847 |
| INSPECTION_SCHEDULE | 506 | 527 |
| HAZARD_RECORD | 333 | 346 |
| CORRECTIVE_ACTION | 266 | 278 |
| ENFORCEMENT_ACTIVITY | 473 | 486 |
| ENFORCEMENT_ASSIGNMENT | 1,603 | 1,637 |
| TRAFFIC_VIOLATION | 1,696 | 1,739 |
| ENFORCEMENT_OUTCOME | 1,639 | 1,682 |
| CASE_EVIDENCE (optional) | 1,654 | 1,746 |
| CASE_STATEMENT (optional) | 1,269 | 1,328 |
| VIOLATION_EVIDENCE (optional) | 907 | 927 |

| Year | Reports | Cases | Inspections | Operations | Violations |
|---|---:|---:|---:|---:|---:|
| 2024 | 318 | 247 | 144 | 134 | 470 |
| 2025 | 353 | 289 | 175 | 162 | 576 |
| 2026 | 416 | 327 | 208 | 190 | 693 |

- Final user mix on the sample is 763 public, 67 police, 43 road inspectors and 18 IT officers. Synthetic accounts use fictional 00 identity segments, example.invalid addresses and a bcrypt hash of a discarded random secret. Continue using the original demo logins. Disable outbound messages in the demo. Strict real-world IC validators may reject edits to synthetic identities.
- Expected reports include 863 verified, 206 rejected and 18 pending. The original rows remain intact, including old open items. IDs use the existing prefixes starting at 5001 for the new numbered records. Timestamps use local wall time. The data represents a historical simulation, so select 2024–2026 in date filters. Coordinates approximate eight locations in the original sample. These figures are unsuitable for real safety decisions.
- Confirm the public, police and inspector pages load. Trace a verified report through its location and case, check an inspector assignment, and open both a case violation and an operation violation. Confirm that a patrol-only person can have a NULL case_id. Test the four Found during filters and compare year totals. Refresh derived hotspot predictions only through the team's existing process if needed.

## Recovery and verification limits

There is no distributed transaction. Stop on the first error. Roll back any open transaction or disconnect. Check which imports already committed before retrying. Never rerun a successful import. For a coordinated rollback, restore the affected databases from the matching pre-import snapshots while writes remain paused. Check DB5 sequence state, repeat the checks and confirm that all owners are on the same baseline before reopening the site. Avoid deleting ID ranges, which can include other people's records.

Tested against the original sample with MariaDB 11.8 and PostgreSQL via PGlite, including a separate run with the DB5 audit and ID extensions. DB2 insert and count statements were parsed as T-SQL and replayed against SQLite with adapted schema names and foreign keys enabled. Native SQL Server, hosted MySQL, the live Hub and browser flows still require staging checks.
