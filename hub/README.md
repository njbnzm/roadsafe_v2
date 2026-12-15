# DB5 Hub integration • WS2 Live Query Kit

[🟥 🟩 See every Hub change in main.py, queries.py and enforcement_api.py](CHANGES.md)

The reviewed kit uses Python FastAPI and psycopg2. Its original host-api/queries.py lines 868–1134 perform all eight DB5 writes directly. This update replaces only ACTIONS["pg"] and adapts the action handler to CALL results. The original pg reads, backup endpoint, API key checks, pg2 and mssql actions stay in place. No changes to server-gateway are needed for the Laravel client shown here.

## 1. Prepare a private test setup

Use a disposable database clone, staging Laravel site and a separate copy of the Hub. Do not connect test writes to live member databases. Keep the original host-api directory private. It contains .env and local dependencies. Never commit those or include them in screenshots. Rotate exposed credentials with the team.

## 2. On Najib's Ubuntu VM

Follow the [base installation](../README.md) through backup, recovery and installation. If already installed with public.sp_ procedures, skip install.sql. If the old enf schema exists, stop and review the migration first.

From database/enforcement_pgsql check which status procedures exist.

    sudo -u postgres psql -X -d roadsafe_enforcement -c "SELECT oid::regprocedure FROM pg_proc WHERE proname='sp_update_enforcement_activity_status' AND pronamespace='public'::regnamespace;"

If only the three-argument version exists, run 10 once. If both exist, skip the first line. Run 11 on the test copy.

    sudo -u postgres psql -X -d roadsafe_enforcement < 10_status_times.sql
    sudo -u postgres psql -X -d roadsafe_enforcement < 11_status_demo.sql

After a verified manual backup, apply script 12. It replaces only the two crew procedures. Assigning a new leader demotes the former leader. Removing the leader promotes the earliest remaining assignment. Removing the last officer fails. Both changes occur under a patrol row lock. No new schema or roles are created.

    sudo -u postgres psql -X -d roadsafe_enforcement < 12_hub_crew.sql
    sudo -u postgres psql -X -d roadsafe_enforcement < 08_demo.sql

Expect COMMIT for script 12 and nine audit rows followed by ROLLBACK for the demo. Use the new version of 08 with script 12.

## 3. On the teammate's Hub computer

Download this repository and place its hub directory beside the original host-api folder inside a private test copy of ws2-kit. Open PowerShell in ws2-kit. Use Python 3.10+ or the team's Python launcher. Run

    python hub/prepare.py host-api prepared-db5

The generator checks the reviewed versions of main.py and queries.py before generating any replacements. It normalizes line endings. It does not load .env or contact a database. If a hash differs, stop and compare with the teammate's newer files. Use a fresh destination for each run.

Inspect prepared-db5. It should contain main.py, queries.py and enforcement_api.py. Keep copies of the original two files outside the repository. Stop the staging Hub. Copy all three generated files together into the staging host-api folder.

    Copy-Item prepared-db5/*.py host-api/
    cd host-api

Use the team's usual Python environment, API key and startup procedure. Confirm PG_TYPE is postgresql, PG_USER is roadsafe_najib and PG_NAME targets the correct test database. Preserve other members' settings. The module uses the existing dependencies. Only the three Python files go to the Hub. Keep prepared files and .env out of GitHub.

## 4. On the Laravel computer

Merge the [Laravel files](../docs/APPLICATION_CHANGES.md) into the outer web project. Pause writes when switching. The new Hub requires actor_id, so switch the Hub and Laravel together. In the Laravel .env set

    ENFORCEMENT_PROCEDURE_CONTRACT=true

From the Laravel web folder run

    php artisan config:clear
    php artisan test --filter=EnforcementHubTest

Restart long-running workers. Confirm the existing Hub URL and key still point to the intended host. The shared key authenticates the client application. Only trusted clients should be given it. Officer identity is asserted by Laravel.

## 5. Demonstrate in staging

1. Sign in as an active officer. Plan a patrol with two officers. Note the ENF ID.
2. Start the patrol. Try a duplicate assignment, replace the leader, remove the new leader and verify one leader remains. Try to remove the final officer and confirm refusal.
3. Record a patrol violation and a case violation. Add evidence and a warning. Reload the details and verify the file opens.
4. Run 09_manual_audit.sql under the administrator account. Compare the DB login, actor and operations with the website. The actor is the officer making the request, not necessarily the crew member being edited.
5. Check the Hub's pg action definitions in enforcement_api.py for CALL public.sp_ statements. Confirm the separate IT audit page still works. Take a fresh database backup after deployment.

If a response is uncertain, inspect the records before retrying. The separate case database can already have a person or vehicle committed. The filesystem can contain an upload without a matching evidence row.

## Rollback

Pause writes. Restore the original main.py and queries.py and disable the Laravel flag together, clear cached configuration and restart the Hub. Do not mix the legacy MAX-based ID generator with the procedure sequence. Before resuming writes verify sequence alignment, data and crew rules with the database administrator. For database recovery use a verified dump in a separate database. Never rerun 01_schema.sql to roll back.

## Validation scope

FastAPI TestClient exercised the generated files against isolated PostgreSQL 17.12 with repository sample data, admin-owned tables and the existing-style roadsafe_najib login. All eight actions, five read queries, rejected missing API key and actor, stale status, duplicate member, leader handover, missing and final officer passed. Thirteen audit events carried the synthetic actor in one test run. The live team network, Laravel browser workflow and other members' live databases were not tested.
