# RoadSafe Melaka • Traffic Enforcement
[Hub integration • start here for DB5 API writes](hub/README.md)

[How the audit trail works and how to check existing triggers](docs/AUDIT_TRAIL.md)

[What changed since the first upload?](docs/WHAT_CHANGED.md) · [Optional checks](checks/README.md)

**Website update** · [Laravel installation steps](docs/APPLICATION_CHANGES.md) · [Hub developer handoff](docs/HUB_API_REQUIREMENTS.md)

Step-by-step guide for an existing PostgreSQL database on an Ubuntu VirtualBox VM. The automatic backup runs **once daily at 12:00 AM Malaysia time**. There is no weekly job. Keep the latest seven successful daily archives. Manual archives remain until you remove them.

This repository adds database objects to the six existing enforcement tables. It contains no passwords, sample records, Hub backend or Laravel project. Pushing these files does not install anything on the VM. See the [technical notes and test results](database/enforcement_pgsql/README.md) for integration requirements and recovery limits.

## Update for existing users

The installer now uses 04_preflight.sql to check the existing public schema. It creates no roles or schemas. It grants roadsafe_najib use of the new ID sequence, helper functions and procedures, plus SELECT on the three new views. The procedures run with the caller’s existing rights. The audit trigger writes as its owner so ordinary writers do not need direct access to audit history. The application still checks police accounts and crew assignments.

**Already installed an earlier version?** Pulling files does not change the VM. Do not rerun install.sql or drop roles on a live cluster. Older accounts may own objects or have dependencies in other databases. Review ownership and memberships with the database administrator before any migration. If you only downloaded the old files, use the latest checkout for your first installation.

The Hub account needs access to the public schema, procedures, helper functions, sequence and relevant tables. Check this with the actual account in staging. Never use the postgres administrator as the application login. Existing direct write rights remain, so demonstrate procedure use through the Hub code or SQL logs.

## 1. Get the files inside Ubuntu
Start your VM, press Ctrl+Alt+T and run each block in the same Bash terminal. Use Ctrl+Shift+V to paste. Stop on any error. If a command opens a pager, press q.

```bash
cd "$HOME"
git --version
```

If Git is missing, run `sudo apt update` and then `sudo apt install git`. Clone once into a new folder.

```bash
git clone https://github.com/njbnzm/roadsafe_v2.git
cd "$HOME/roadsafe_v2/database/enforcement_pgsql"
ls -1
```

For a private repository, use an authorized GitHub account. You can also sign in to GitHub in Ubuntu, choose **Code → Download ZIP**, extract it in Downloads and open the extracted database/enforcement_pgsql directory in Terminal. You should see install.sql, files 04–11, check_triggers.sql, two shell scripts, two systemd files and README.md.

## 2. Check the database before making changes
Use a test VM clone first. Keep its network isolated from production. These instructions assume a local default PostgreSQL cluster with peer authentication, a standard public schema and a working sudo account.

```bash
pg_lsclusters
pg_dump --version
sudo -u postgres psql -X -d roadsafe_enforcement -c 'SELECT current_database(),current_user,version();'
sudo -u postgres psql -X -d roadsafe_enforcement -c '\dt public.*'
sudo -u postgres psql -X -d roadsafe_enforcement -c "SELECT to_regnamespace('enf'), to_regclass('public.enforcement_audit_log'), to_regrole('roadsafe_najib');"
df -h /var
```

Check the server is online, pg_dump is at least as new as the server, and the database is roadsafe_enforcement. Expect enforcement_activity, enforcement_assignment, traffic_violation, violation_type, violation_evidence and enforcement_outcome. Stop if any are missing, multiple clusters make the target unclear, if the existing API login is missing, or if either the earlier enf schema or the new audit table exists. Never rerun the original 01_schema.sql on a populated database. It drops tables.

Check for existing triggers before installing. Run `sudo -u postgres psql -X -P pager=off -d roadsafe_enforcement < check_triggers.sql` and review any existing audit logic for overlap.

## 3. Take a manual backup and test recovery
Review the scripts before installing them. Pause application writes for a consistent comparison. Check that the paths below are available for RoadSafe. The install commands replace files of the same name.

```bash
sudo install -d -m 755 /opt/roadsafe
sudo install -m 755 backup.sh recover.sh /opt/roadsafe/
sudo install -d -o postgres -g postgres -m 700 /var/backups/roadsafe/enforcement
sudo -u postgres /opt/roadsafe/backup.sh manual
```

Copy the full path printed after **Verified archive**. Run this block, paste the path at the prompt without quotes and press Enter.

```bash
read -r -p "Full .dump path: " dump
sudo -u postgres /opt/roadsafe/recover.sh "$dump"
```

The script checks the checksum and restores to a new roadsafe_recovery_* database. Save its name. Compare the six counts with the source below. Before installation the added procedure and trigger counts should be zero.

```bash
sudo -u postgres psql -X -d roadsafe_enforcement <<'SQL'
SELECT (SELECT count(*) FROM enforcement_activity) patrols,
 (SELECT count(*) FROM traffic_violation) violations,
 (SELECT count(*) FROM enforcement_assignment) crew,
 (SELECT count(*) FROM violation_evidence) evidence,
 (SELECT count(*) FROM enforcement_outcome) outcomes,
 (SELECT count(*) FROM violation_type) types;
SQL
```

Stop if recovery fails or counts differ. Store a protected copy of the dump and checksum outside the VM. Back up role definitions and uploaded evidence separately.

## 4. Install once
After a successful test on a separate VM, repeat steps 1–3 on the target VM before proceeding there. Keep writes paused during installation. Run this block from the folder in step 1. The staging folder lets PostgreSQL read the files without opening your home directory.

```bash
stage=$(sudo mktemp -d /var/tmp/rs-enf.XXXXXXXX)
echo "$stage"
sudo install -m 644 *.sql "$stage/"
sudo chown postgres:postgres "$stage"
sudo -u postgres psql -X -d roadsafe_enforcement -f "$stage/install.sql"
```

Expect **COMMIT**. The installer runs 04–07 in order within one transaction. Do not run them again. If an error occurs, stop and save its text. If you reopen the terminal later, set stage to the exact printed path before using it.

## 5. Demonstrate procedures, triggers and views
Run the demo on the test VM with at least one violation type. It creates temporary test rows and rolls them back. ID sequences can advance.

```bash
sudo -u postgres psql -X -d roadsafe_enforcement -f "$stage/08_demo.sql"
sudo -u postgres psql -X -v ON_ERROR_STOP=1 -d roadsafe_enforcement -f "$stage/09_manual_audit.sql"
sudo -u postgres psql -X -d roadsafe_enforcement -c 'TABLE public.vw_violation_statistics;'
```

Check for **Leader protected**, nine audit rows and **ROLLBACK**. The manual review should show six enabled audit triggers, eight procedures before the optional upgrade. Rolled-back events disappear from history. Use 09 again to review committed changes and record the reviewer, date and findings. Redact personal data in screenshots.

## 6. Verify recovery after installation
Repeat the manual backup and recovery commands in step 3 with the **new** dump. Expect eight procedures and six audit triggers. Check all six row counts. Test the restored database by pasting only the recovery database name.

```bash
read -r -p "Recovery database name: " restored
if [[ "$restored" == roadsafe_recovery_* ]]; then
  sudo -u postgres psql -X -d "$restored" -f "$stage/08_demo.sql"
fi
```

Retain the original database. Recovery creates a separate copy for validation. Switching the application to that copy is a separate administrator decision.

## 7. Enable midnight backups
Return to the extracted enforcement_pgsql directory if needed. Check for any older backup jobs first. This timer controls PostgreSQL dumps only. Laravel's existing JSON scheduler is independent.

```bash
sudo install -m 644 roadsafe-enforcement.service roadsafe-enforcement.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now roadsafe-enforcement.timer
systemctl is-enabled roadsafe-enforcement.timer
systemctl list-timers --all roadsafe-enforcement.timer
systemd-analyze calendar '*-*-* 00:00:00 Asia/Kuala_Lumpur'
```

Expect **enabled** and a next run at midnight Malaysia time. A UTC display shows 16:00 on the preceding date. Keep the host awake and the VM running at midnight. Missed jobs are skipped. No automatic catch-up runs at startup.

## 8. Check the first backup the next morning
```bash
sudo journalctl -u roadsafe-enforcement.service -n 30 --no-pager
sudo ls -lh /var/backups/roadsafe/enforcement/daily/
```

Look for **Verified archive** and matching .dump and .sha256 files. File names use UTC. If the directory is missing before the first run, that is expected. If the service failed, check PostgreSQL status, free space and the journal before retrying. To stop future runs use `sudo systemctl disable --now roadsafe-enforcement.timer`.

For the optional website integration, apply scripts 10 and 11 separately following [the application guide](docs/APPLICATION_CHANGES.md#4-enable-only-after-joint-testing). The extra status signature raises the procedure count to nine.

## 9. Coordinate with the Hub developer
Existing application access remains unchanged. Ensure the Hub maps its eight pg actions to the matching procedures in 06_writes.sql. Verify officer identity, status transitions, ID generation, evidence paths and administrator recovery during integration. Avoid running competing ID generators. Review [the technical notes](database/enforcement_pgsql/README.md) before cutover.
