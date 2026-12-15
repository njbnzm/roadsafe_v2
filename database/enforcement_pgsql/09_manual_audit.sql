BEGIN READ ONLY;
SET LOCAL ROLE rs_enf_auditor;
SELECT audit_id,recorded_at,db_login,actor,relation_name,operation,
 before_row->>'status' AS old_status,after_row->>'status' AS new_status
FROM enf.audit_log ORDER BY audit_id DESC LIMIT 50;
SELECT relation_name,operation,count(*) AS changes,
 count(*) FILTER(WHERE actor IS NULL) AS unattributed
FROM enf.audit_log WHERE recorded_at >= now()-interval '7 days'
GROUP BY relation_name,operation ORDER BY 1,2;
RESET ROLE;
SELECT tgrelid::regclass,tgname,tgenabled FROM pg_trigger WHERE tgname='rs_enf_audit';
SELECT p.proname,p.prosecdef,has_function_privilege('rs_enf_app',p.oid,'EXECUTE') AS app_execute
 FROM pg_proc p WHERE pronamespace='enf'::regnamespace ORDER BY 1;
SELECT c.relname,privilege AS unexpected_permission FROM pg_class c
 CROSS JOIN unnest(ARRAY['INSERT','UPDATE','DELETE','TRUNCATE']) privilege
 WHERE c.oid IN (SELECT tgrelid FROM pg_trigger WHERE tgname='rs_enf_audit' UNION SELECT 'enf.audit_log'::regclass::oid)
 AND has_table_privilege('rs_enf_app',c.oid,privilege);
COMMIT;
