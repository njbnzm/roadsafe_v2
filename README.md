# RoadSafe Melaka • DB5 from start to finish

**Start here.** Follow the numbered steps below. [🟩 View only the new and updated code](CHANGES.md) if you want to review changes.

| Folder | Destination | What to use |
|---|---|---|
| [database/enforcement_pgsql](database/enforcement_pgsql) | Najib’s Ubuntu VM | Steps 1–8. Use the SQL and backup scripts in the order shown. |
| [ws2-kit/host-api](ws2-kit/host-api) | Windows Hub laptop | Step 9. Overwrite main.py and queries.py together. |
| [web](web) | Laravel server | Step 10. Merge the listed paths into the outer web project. |

Everyone coordinates steps 11–13. The two Markdown files are for reading only.

## Before starting

This is the upgrade for Najib’s **existing** roadsafe_enforcement database. Your screenshots show PostgreSQL 18 on Ubuntu, six public tables owned by postgres and CRUD privileges for roadsafe_najib. Keep those owners and the existing API login. Leave connection_test alone. Check current installation state in step 2 even if you already pulled the files.

A police form goes through Laravel → HubApiService → FastAPI pg action → PostgreSQL CALL → table change → audit trigger. GitHub stores the upgrade files. A push never installs them on any of these machines.

**Rehearsal first.** Use an isolated VM clone with the same database name, a private Hub copy, staging Laravel, test storage and test member databases. Complete the whole guide there. Then schedule a maintenance window and repeat on the actual systems, skipping synthetic test writes on live data. Save private copies of the original site, Hub and configuration before replacing anything. Rotate previously shared passwords and keys with the team. Never upload .env files.

Step-by-step guide for an existing PostgreSQL database on an Ubuntu VirtualBox VM. The automatic backup runs **once daily at 12:00 AM Malaysia time**. There is no weekly job. Keep the latest seven successful daily archives. Manual archives remain until you remove them.

This repository adds database objects to the six existing enforcement tables. It includes a Hub adapter and selected Laravel files. Keep the original projects. Pushing these files does not install anything on the VM.

### Existing installations

The installer now uses 04_preflight.sql to check the existing public schema. It creates no roles or schemas. It grants roadsafe_najib use of the new ID sequence, helper functions and procedures, plus SELECT on the three new views. The procedures run with the caller’s existing rights. The audit trigger writes as its owner so ordinary writers do not need direct access to audit history. The application still checks police accounts and crew assignments.

**Already installed an earlier version?** Pulling files does not change the VM. Do not rerun install.sql or drop roles on a live cluster. Older accounts may own objects or have dependencies in other databases. Review ownership and memberships with the database administrator before any migration. If you only downloaded the old files, use the latest checkout for your first installation.

The Hub account needs access to the public schema, procedures, helper functions, sequence and relevant tables. Check this with the actual account in staging. Never use the postgres administrator as the application login. Existing direct write rights remain, so demonstrate procedure use through the Hub code or SQL logs.

## 1. Get the files inside Ubuntu
Start your VM, press Ctrl+Alt+T and run each block in the same Bash terminal. Use Ctrl+Shift+V to paste. Stop on any error. If a command opens a pager, press q.

```bash
cd "$HOME"
git --version
```

If Git is missing, run `sudo apt update` and then `sudo apt install git`. **If ~/roadsafe_v2 already exists, use this block and skip the clone block.** Stop if there are local changes or the remote is a different project.

```bash
cd ~/roadsafe_v2
git status --short
git remote -v
git pull --ff-only origin main
git log -1 --oneline
cd database/enforcement_pgsql
ls -1
```

**Only for a first download**, clone once.

```bash
git clone https://github.com/njbnzm/roadsafe_v2.git
cd "$HOME/roadsafe_v2/database/enforcement_pgsql"
ls -1
```

For a private repository, use an authorized GitHub account. You can also sign in to GitHub in Ubuntu, choose **Code → Download ZIP**, extract it in Downloads and open the extracted database/enforcement_pgsql directory in Terminal. You should see install.sql, files 04–12, check_triggers.sql, two shell scripts, two systemd files.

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

Check the server is online, pg_dump is at least as new as the server, and the database is roadsafe_enforcement. Expect enforcement_activity, enforcement_assignment, traffic_violation, violation_type, violation_evidence and enforcement_outcome. Stop if any are missing, multiple clusters make the target unclear, if the existing API login is missing, or if the earlier enf schema exists. A blank enf result is expected. **Only if enforcement_audit_log already exists**, inspect the installed objects now.

```bash
sudo -u postgres psql -X -v ON_ERROR_STOP=1 -P pager=off -d roadsafe_enforcement < 09_manual_audit.sql
```

Run that last block **only for an existing installation**. Expect six enabled audit triggers and eight or nine procedure signatures. For a matching public installation, still take the backup and stage the files, then skip the installer and go to step 5. Stop for review if the objects are incomplete or from a different version. Never rerun the original 01_schema.sql on a populated database. It drops tables.

Check for existing triggers before installing. Run `sudo -u postgres psql -X -P pager=off -d roadsafe_enforcement < check_triggers.sql` and review any existing audit logic for overlap.

## 3. Take a manual backup and test recovery
Review the scripts before installing them. Pause all DB5 writers through step 11. The old Hub uses MAX-based IDs and must stay stopped once the sequence is initialized. Check that the paths below are available for RoadSafe. The install commands replace files of the same name.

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
```

**Fresh installation only** when step 2 found no previous installation. Never run every SQL file alphabetically.

```bash
sudo -u postgres psql -X -d roadsafe_enforcement -f "$stage/install.sql"
```

Expect **COMMIT**. The installer runs 04–07 in order within one transaction. Do not run them again. If an error occurs, stop and save its text. If you reopen the terminal later, set stage to the exact printed path before using it.

## 5. Finish the Hub database upgrade and verify it

Check the status signatures on Ubuntu.

    sudo -u postgres psql -X -d roadsafe_enforcement -c "SELECT oid::regprocedure FROM pg_proc WHERE proname='sp_update_enforcement_activity_status' AND pronamespace='public'::regnamespace;"

If only the three-argument version appears, run 10 once. If both three and six appear, skip 10. Stop for any other result.

    sudo -u postgres psql -X -d roadsafe_enforcement < 10_status_times.sql

Apply 12 after 10 for the reviewed Hub. Skip if already applied at this version. It replaces two crew procedures to preserve leader handover. Expect COMMIT.

    sudo -u postgres psql -X -d roadsafe_enforcement < 12_hub_crew.sql

On the test VM run 11. Expect **Stale update blocked** and ROLLBACK.

    sudo -u postgres psql -X -d roadsafe_enforcement < 11_status_demo.sql

### Check the finished installation
Run the demo on the test VM with at least one violation type. It creates temporary test rows and rolls them back. ID sequences can advance.

```bash
sudo -u postgres psql -X -d roadsafe_enforcement -f "$stage/08_demo.sql"
sudo -u postgres psql -X -v ON_ERROR_STOP=1 -d roadsafe_enforcement -f "$stage/09_manual_audit.sql"
sudo -u postgres psql -X -d roadsafe_enforcement -c 'TABLE public.vw_violation_statistics;'
```

Check for **Leader protected**, nine audit rows and **ROLLBACK**. The manual review should show six enabled audit triggers, nine procedure signatures for eight actions because status has two versions. Rolled-back events disappear from history. Use 09 again to review committed changes and record the reviewer, date and findings. Redact personal data in screenshots.

## 6. Verify recovery after installation
Repeat the manual backup and recovery commands in step 3 with the **new** dump. Expect nine procedure signatures and six audit triggers. Check all six row counts. Test the restored database by pasting only the recovery database name.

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

## 8. Save this check for the next morning
Continue to step 9 immediately. After the first midnight run, return here.
```bash
sudo journalctl -u roadsafe-enforcement.service -n 30 --no-pager
sudo ls -lh /var/backups/roadsafe/enforcement/daily/
```

Look for **Verified archive** and matching .dump and .sha256 files. File names use UTC. If the directory is missing before the first run, that is expected. If the service failed, check PostgreSQL status, free space and the journal before retrying. To stop future runs use `sudo systemctl disable --now roadsafe-enforcement.timer`.

## 9. Prepare the Hub on Windows

Use the same ws2-kit folder that contains your existing host-api. Keep its .env, requirements, launcher, virtual environment and the rest of the kit. No generator or additional Python module is needed.

1. Download or pull roadsafe_v2 on the Hub laptop. The two complete replacements are [main.py](ws2-kit/host-api/main.py) and [queries.py](ws2-kit/host-api/queries.py).
2. Stop the Hub. Open PowerShell in **the team's original ws2-kit**. Paste the following block and enter the path to the downloaded roadsafe_v2 folder when asked. It backs up the current pair and checks the installed files against the reviewed ZIP. If someone edited them since the ZIP, merge their edits before overwriting.

```powershell
$repo = Read-Host 'Full path to roadsafe_v2'
$source = Join-Path $repo 'ws2-kit/host-api'
$files = 'main.py','queries.py'
$backup = Join-Path $PWD ('host-api-backup-' + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $backup -ErrorAction Stop
foreach ($file in $files) {
    Copy-Item "host-api/$file" $backup -ErrorAction Stop
    if (!(Test-Path "$source/$file")) { throw "Missing $source/$file" }
}
$expected = @{
    'main.py' = '845f7395828b7df96dffa3bb271a4f189c35be3b9a7a837cd5b97894ca2af23e'
    'queries.py' = 'f2069cf24faf1fb5453a293f99d1eedb8a6348a8004920dfac765d74cac5aaf2'
}
foreach ($file in $files) {
    $text = [IO.File]::ReadAllText((Resolve-Path "host-api/$file").Path).Replace("`r`n","`n")
    $hash = [Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($text))
    $digest = [BitConverter]::ToString($hash).Replace('-','')
    if ($digest -ne $expected[$file]) { throw "Review $file before overwriting" }
}
```

3. Only if both checks passed, run this second block in the same window. If either copy fails, restore both from $backup before restarting.

```powershell
foreach ($file in $files) {
    Copy-Item "$source/$file" "host-api/$file" -Force -ErrorAction Stop
    if ((Get-FileHash "$source/$file").Hash -ne (Get-FileHash "host-api/$file").Hash) { throw "Check $file" }
}
Select-String -Path host-api/queries.py -Pattern 'CALL public.sp_'
```

Expect eight CALL statements. Keep the Hub stopped until step 11. Keep the existing Python environment and private host-api/.env. Check PG_TYPE=postgresql, PG_HOST points to the intended VM, PG_PORT=5432, PG_NAME=roadsafe_enforcement and PG_USER=roadsafe_najib. Leave pg2 and mssql alone. Do not start accepting requests yet.

## 10. Merge the Laravel files

1. Open the existing RoadSafe project. Find the web directory containing artisan, composer.json and routes/web.php. Use the outer web/app directory. Leave web/app/app alone.
2. Save a clean branch or private backup of that project. Work in a staging copy with test databases, test storage and an isolated Hub. Never point feature tests at live databases.
3. Clone roadsafe_v2 alongside the original project or pull the latest main branch in your existing roadsafe_v2 checkout. In VS Code compare the paths below with your current versions. Merge any newer teammate edits. Copy only the files below to matching paths under the original web directory. Create missing subdirectories as needed.

| Relative path | Change |
|---|---|
| app/Services/HubApiService.php | Checks active police identity and prepares the eight enforcement actions |
| config/enforcement.php | New setting, off by default |
| app/Http/Controllers/Police/PatrolController.php | Routes four actions through the checked method |
| app/Http/Controllers/Police/ViolationController.php | Routes four actions, fixes NextId import, removes unused direct insert and supports database evidence IDs |
| app/Http/Controllers/Police/DashboardController.php | Converts Hub result rows into objects for Blade and distinguishes failure from zero patrols |
| resources/views/police/patrols/create.blade.php | Original planning form recovered from njbnzm/roadsafe-melaka. Keep your version if already present and compatible |
| app/Support/Backups.php | Skips direct JSON recovery of enforcement and reports it as unchanged |
| resources/views/it/backups.blade.php | Explains the exception before restore |
| tests/Feature/EnforcementHubTest.php | Simulates Hub transport for both formats |

The repository web folder is a partial update. Do not replace the whole project. Keep existing routes, dependencies, storage and private configuration.

## 11. Switch both services together

1. On the Hub laptop start the updated host-api using the team's usual launcher and tunnel. Check for startup errors. Keep ordinary users paused.
2. In the Laravel project's private .env confirm the Hub URL and key match this instance. Add or update one line, `ENFORCEMENT_PROCEDURE_CONTRACT=true`. The default false format omits the actor required by the updated Hub.
3. Open a terminal in the full web directory containing artisan. With normal Composer dependencies installed, run the following on staging. On live, run only the two cache commands.

```bash
php artisan config:clear
php artisan view:clear
php artisan test --filter=EnforcementHubTest
```

4. Restart long-running Laravel workers and start the site normally. The automated test fakes HTTP. Verify real requests separately in step 12 before reopening writes.

## 12. Verify the website and collect evidence

1. Sign in as an active officer. Plan a patrol with two officers. Note the ENF ID.
2. Start the patrol. Try a duplicate assignment, replace the leader, remove the new leader and verify one leader remains. Try to remove the final officer and confirm refusal.
3. Record a patrol violation and a case violation. Add evidence and a warning. Reload the details and verify the file opens.
4. Run 09_manual_audit.sql under the administrator account. Compare the DB login, actor and operations with the website. The actor is the officer making the request, not necessarily the crew member being edited.
5. Check the Hub's pg action definitions in queries.py for CALL public.sp_ statements. Confirm the separate IT audit page still works. Take a fresh database backup after deployment.

If a response is uncertain, inspect the records before retrying. The separate case database can already have a person or vehicle committed. The filesystem can contain an upload without a matching evidence row.

On Ubuntu, from the enforcement_pgsql folder, run

```bash
sudo -u postgres psql -X -P pager=off -v ON_ERROR_STOP=1 -d roadsafe_enforcement < 09_manual_audit.sql
sudo -u postgres /opt/roadsafe/backup.sh manual
```

Record the reviewer, date, affected table, operation, actor, expected and actual result and any follow-up. Save redacted evidence of the six triggers, nine signatures, a committed event, the backup, recovery counts and timer. The website IT page reads MySQL history separately. On live verify reads, configuration and the first authorized transaction with the team. Resume normal traffic only after checks pass. Return to step 8 after midnight.

## 13. If something goes wrong

Pause writes. Restore the original main.py and queries.py and restore the saved Laravel files and previous flag together, clear cached configuration and restart the Hub. Do not mix the legacy MAX-based ID generator with the procedure sequence. Before resuming writes verify sequence alignment, data and crew rules with the database administrator. For database recovery use a verified dump in a separate database. Never rerun 01_schema.sql to roll back.

For a later recovery, stop writes and preserve the current state. In step 3 use the full path to the chosen **existing** archive with its matching checksum. Compare against counts and records from that backup time. Check the restored version before using step 6. Scripts 10 and 12 target roadsafe_enforcement and must stay off the recovery copy. Before switching, reconcile later transactions, uploaded evidence and cross-database references. Allow space for every recovery copy.

### Validation scope

FastAPI TestClient exercised the two replacement files against isolated PostgreSQL 17.12 with repository sample data, admin-owned tables and the existing-style roadsafe_najib login. All eight actions, five read queries, rejected missing API key and actor, stale status, duplicate member, leader handover, missing and final officer passed. Thirteen audit events carried the synthetic actor in one test run. The live team network, Laravel browser workflow and other members' live databases were not tested.

## Audit reference


### Website
The shared Laravel project calls Audit::log explicitly. For example, web/app/Http/Controllers/Police/ViolationController.php records successful violation and outcome actions. In the original project, web/app/Support/Audit.php inserts the action, module, record ID, details, user ID, IP and timestamp into AUDIT_LOG on the users MySQL connection. A failed insert produces a warning and does not undo the business operation. The IT SystemController reads that same table. No enforcement trigger is required for that page. The reviewed PatrolController contains no direct Audit::log calls.

### Enforcement database
In DBeaver, expand roadsafe_enforcement → Schemas → public → Tables → traffic_violation → Triggers. Refresh after installation. Event Triggers concerns database definition events such as creating tables.

From the updated database/enforcement_pgsql folder, run this read-only check before installing and again afterward.

    sudo -u postgres psql -X -P pager=off -d roadsafe_enforcement < check_triggers.sql

Zero rows means there are no user-defined triggers on these six public tables. PostgreSQL internal constraint triggers are excluded. If an existing trigger already audits the same events, review it before installing to avoid duplicate records.

After installation expect six enabled trg_audit_* triggers. They record each committed row change, including direct SQL, in public.enforcement_audit_log. No historical changes are imported. Script 08 rolls back its examples. Run 09 as administrator for committed changes. The IT page does not combine the two logs.

The database login identifies the connection. The actor field is application-supplied and can be empty for direct writes. IP addresses can identify the Hub machine. A trigger firing alone cannot prove a procedure ran. Treat before_row and after_row as sensitive.
