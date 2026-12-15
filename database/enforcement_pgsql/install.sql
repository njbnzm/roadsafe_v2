\set ON_ERROR_STOP on
BEGIN;
SET LOCAL lock_timeout = '5s';
DO $$ BEGIN
 IF current_database() <> 'roadsafe_enforcement' THEN RAISE EXCEPTION 'Wrong database'; END IF;
END $$;
\ir 04_access.sql
\ir 05_audit.sql
\ir 06_writes.sql
\ir 07_views.sql
RESET ROLE;
COMMIT;
