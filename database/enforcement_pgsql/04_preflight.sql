-- No additional schema, role or ownership change. Run through install.sql.
SET LOCAL search_path = pg_catalog,pg_temp;
DO $$
BEGIN
 IF to_regnamespace('enf') IS NOT NULL OR to_regclass('public.enforcement_audit_log') IS NOT NULL THEN
  RAISE EXCEPTION 'Existing installation detected. Stop and review before migrating.';
 END IF;
 IF to_regrole('roadsafe_najib') IS NULL THEN RAISE EXCEPTION 'Existing API login roadsafe_najib is required'; END IF;
 IF NOT has_schema_privilege('roadsafe_najib','public','USAGE') THEN RAISE EXCEPTION 'API login lacks public schema usage'; END IF;
END $$;
