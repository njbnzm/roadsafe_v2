# Two sources of audit history

## Website
The shared Laravel project calls Audit::log explicitly. For example, web/app/Http/Controllers/Police/ViolationController.php records successful violation and outcome actions. In the original project, web/app/Support/Audit.php inserts the action, module, record ID, details, user ID, IP and timestamp into AUDIT_LOG on the users MySQL connection. A failed insert produces a warning and does not undo the business operation. The IT SystemController reads that same table. No enforcement trigger is required for that page. The reviewed PatrolController contains no direct Audit::log calls.

## Enforcement database
In DBeaver, expand roadsafe_enforcement → Schemas → public → Tables → traffic_violation → Triggers. Refresh after installation. Event Triggers concerns database definition events such as creating tables.

From the updated database/enforcement_pgsql folder, run this read-only check before installing and again afterward.

    sudo -u postgres psql -X -P pager=off -d roadsafe_enforcement < check_triggers.sql

Zero rows means there are no user-defined triggers on these six public tables. PostgreSQL internal constraint triggers are excluded. If an existing trigger already audits the same events, review it before installing to avoid duplicate records.

After installation expect six enabled trg_audit_* triggers. They record each committed row change, including direct SQL, in public.enforcement_audit_log. No historical changes are imported. Script 08 rolls back its examples. Run 09 as administrator for committed changes. The IT page does not combine the two logs.

The database login identifies the connection. The actor field is application-supplied and can be empty for direct writes. IP addresses can identify the Hub machine. A trigger firing alone cannot prove a procedure ran. Treat before_row and after_row as sensitive.
