# RoadSafe Melaka | Traffic Enforcement
PostgreSQL 14+ on Ubuntu. Put this folder's contents beside GitHub scripts 01–03 under database/enforcement_pgsql. No Laravel or Hub files are replaced. Tested in an isolated PostgreSQL 17.12 cluster with the three repository scripts.

## 1. Before installing
Use a separate test cluster first. Run commands from this extracted directory on the database VM. Confirm the correct PostgreSQL cluster, port, available disk space and database name. Use the local postgres administrator. These commands assume Ubuntu peer authentication and the default cluster.

    sudo -u postgres psql -X -d roadsafe_enforcement -c 'SELECT version(),current_database(),current_user;' -c '\dt public.*' -c '\du'

Expect the six tables in 01_schema.sql. Never rerun 01 on an existing database. It drops tables. Script 02 seeds sample data and 03 defines a summary function. The installer needs only the original schema. Check for custom triggers, row security, changed columns or role names first. Pause writers while installing and when switching ID generators.

## 2. Make a manual safety backup
Review the scripts first. Use dedicated directories. A manual backup is never rotated by this package.

    sudo install -d -m 755 /opt/roadsafe
    sudo install -m 755 backup.sh recover.sh /opt/roadsafe/
    sudo install -d -o postgres -g postgres -m 700 /var/backups/roadsafe/enforcement
    sudo -u postgres /opt/roadsafe/backup.sh manual

Save the printed .dump path. Test recovery as in step 6 before migration. A pre-install dump normally shows zero new procedures and triggers.

## 3. Install once
From the extracted directory, use a temporary readable staging directory if postgres cannot enter your home folder.

    stage=$(sudo mktemp -d /var/tmp/rs-enf.XXXXXXXX)
    sudo install -m 644 *.sql "$stage/"
    sudo chown postgres:postgres "$stage"
    sudo -u postgres psql -X -d roadsafe_enforcement -f "$stage/install.sql"

Only install.sql runs 04 through 07, in one transaction. An error aborts the transaction. Existing role or schema names cause a stop. Do not rerun after success. No existing login is assigned or revoked. PostgreSQL roles are cluster-wide. Never grant rs_enf_owner to an application account. For rollback after commit, pause writes, recover the pre-install dump separately, reconcile any later data and arrange a controlled cutover. Cluster roles survive database replacement.

## 4. Lecturer demonstration and manual audit
Run in the same shell with the stage variable still set. Use a test database with at least one violation type.

    sudo -u postgres psql -X -d roadsafe_enforcement -f "$stage/08_demo.sql"
    sudo -u postgres psql -X -v ON_ERROR_STOP=1 -d roadsafe_enforcement -f "$stage/09_manual_audit.sql"

08 calls all eight procedures under rs_enf_app. Expect two protection notices and nine audit rows, including a crew DELETE and Planned to Ongoing UPDATE. It rolls back the demonstration, including audit rows. Sequence numbers can advance. For a permanent example, use only a disposable recovered database and replace the last ROLLBACK with COMMIT in a copy. 09 reviews committed history, missing actor IDs, trigger state, procedure permissions and unexpected app grants. Record review date, reviewer, transaction, discrepancy and action taken privately. Check that six triggers are enabled (O), eight procedures executable and no unexpected app grants appear.

Audit covers committed row changes on all six public tables. It excludes reads, TRUNCATE, failed operations and rolled-back writes. Database login comes from session_user. Actor is supplied by the caller and must come from the authenticated Hub context. Direct writes can leave actor blank. Client IP may be the Hub or null. Old and new JSON may contain sensitive information. Restrict and retain it according to team policy. Keep dumps and audit extracts out of GitHub and public Drive.

## 5. Enable automatic backup after a successful manual run
    sudo install -m 644 roadsafe-enforcement.service roadsafe-enforcement.timer /etc/systemd/system/
    sudo systemctl daemon-reload
    sudo systemctl enable --now roadsafe-enforcement.timer
    systemctl list-timers roadsafe-enforcement.timer
    sudo journalctl -u roadsafe-enforcement.service -n 30

Runs daily at 00:00 Malaysia time. Keep the VM running at midnight. Missed jobs are skipped. Keeps seven daily archives. Manual backups remain available. Disable with sudo systemctl disable --now roadsafe-enforcement.timer. Review logs and free space regularly.

## 6. Recovery drill
Replace the example path with the exact path printed by backup.sh. Keep its matching .sha256 beside it. Only restore trusted archives. Checksums detect corruption, not malicious replacement.

    sudo -u postgres /opt/roadsafe/recover.sh /var/backups/roadsafe/enforcement/manual/REPLACE.dump

Each run creates a new roadsafe_recovery_* database and prints its name. It never overwrites the original. Compare six row counts against the backup snapshot. For a post-install archive run 08 and 09 against the printed database by changing -d. Check the restored audit history, views, privileges and example records. A failed restore may leave an empty target. Remove drill databases only after reviewing their names and results.

For VM loss, copy successful archives and checksums to encrypted storage outside the VM. Keep database role definitions and memberships separately secured (for example an administrator-managed pg_dumpall --roles-only --no-role-passwords export). Recreate required roles on a replacement cluster before restoring. Restore evidence files separately from Laravel storage. The dump covers one database and excludes other team databases, uploaded media, Ubuntu settings and the timer. This is snapshot recovery, with up to a day's changes at risk between successful daily backups.

## 7. Hub handoff
The main Laravel app sends pg actions through HubApiService. Map each action to CALL enf.<action> using bound parameters in 06_writes.sql. 08 demonstrates all argument orders. Supply NULL for OUT id in plain SQL and return the resulting ID in the Hub response. Decode crew_json to a text array with leader first. Decode description_json to plain text. Confirm local timestamp handling. Check active officers, case and person IDs in their owning databases. Agree with the team on status transitions, leader protection, evidence ID allocation and Pending outcomes before switching.

Use a fresh non-owner login with membership in rs_enf_app after testing. Verify actual login privileges including inherited and PUBLIC grants. The reader can select three views. Only the auditor group receives audit SELECT. Existing Hub writes remain possible until cutover. Review all query permissions and replace Laravel Backups.php direct delete/insert recovery for this database with a controlled administrator workflow before removing old access. Avoid concurrent legacy ID generation. The new shared sequence may leave gaps and starts above existing numeric suffixes. No new delete operation for legal records is introduced. The lookup table stays administrator-maintained.

## Test record
PostgreSQL 17.12 on Debian, repository sample data. Installer, eight procedure calls, leader protection, denied direct delete, nine audit events, restore and repeated demo passed. Restored counts were 13 activities, 34 assignments, 43 violations, 20 evidence records, 43 outcomes and 9 types. Rotation retained seven daily and one manual in a test run. Calendar parsed successfully. Live Ubuntu scheduling and Hub integration remain untested.
