# Installing the Laravel changes
See [the tested Hub adapter](../hub/README.md) and apply script 12 before enabling the new request format.


Use the computer running the existing Laravel site. The Ubuntu database VM only needs the database package. This web directory contains replacement files for the shared Drive version, not a complete application. It excludes credentials, uploaded media, user records, sessions and database backups.

## 1. Prepare a test copy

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

The existing config/database.php already has the PostgreSQL connection. No password, network change, new route or direct connection is needed here. Leave existing enforcement tests in place.

## 2. Run checks
From the roadsafe_v2 root run the isolated check with PHP 8.2 or later.

    php checks/enforcement.php

Expect PASS. This exercises the service with stubbed transport and storage, verifies all eight action names against the SQL file and checks the restore guard. It cannot verify the live Hub.

From the original Laravel web directory after merging, with normal Composer dependencies installed, run

    php artisan config:clear
    php artisan view:clear
    php artisan test --filter=EnforcementHubTest

The last test uses fake HTTP. Keep ENFORCEMENT_PROCEDURE_CONTRACT absent or false. Start the site normally. Verify the police dashboard, patrol planning form, crew list, violation detail and IT recovery warning. Do not restore a real backup as a UI test. Original EnforcementTest exercises multiple systems and requires disposable fixtures and a compatible Hub.

## 3. Understand the limits
The current mode still uses the team's Hub. It does not guarantee the Hub calls procedures. With the SQL triggers installed, legacy writes can have a blank actor. The new format needs the [Hub changes](HUB_API_REQUIREMENTS.md) first.

User and case data remain owned by their respective modules. A roadside person or vehicle can be committed to the case database before a Hub failure. Reconcile uncertain writes and evidence uploads before retrying. JSON exports are unchanged. Mixed JSON restores can update other databases while leaving enforcement unchanged. Coordinate recovery across databases and use the VM dump for enforcement. The existing Laravel scheduler is independent of the daily midnight VM timer.

## 4. Enable only after joint testing
On the database VM, after completing the base guide and verifying a fresh backup, run the following once from the updated database/enforcement_pgsql folder. If the base package is already installed, skip install.sql. Script 10 adds a second signature for the status procedure. It preserves the original eight operations. Afterward the recovery report counts nine procedure signatures and six triggers.

    sudo -u postgres psql -X -d roadsafe_enforcement -v ON_ERROR_STOP=1 < 10_status_times.sql
    sudo -u postgres psql -X -d roadsafe_enforcement -v ON_ERROR_STOP=1 < 11_status_demo.sql

Expect COMMIT for 10, then a stale update blocked notice and ROLLBACK for 11. The demo uses synthetic IDs. Run it on a test copy. Make a new manual dump after the upgrade.

After the Hub developer confirms support, set ENFORCEMENT_PROCEDURE_CONTRACT=true in the staging Laravel .env and clear the config cache again. Test all eight actions and inspect public.enforcement_audit_log using 09_manual_audit.sql. Compare the authenticated actor, affected officer, timestamps and evidence ID. To return to the old request format, turn the setting off and clear the cache. Coordinate the backend version and permissions first. To undo all Laravel changes restore the saved branch and clear both caches. This does not undo any database writes.
