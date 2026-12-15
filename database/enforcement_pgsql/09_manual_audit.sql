BEGIN READ ONLY;
SELECT audit_id,recorded_at,db_login,actor,relation_name,operation,
 before_row->>'status' AS old_status,after_row->>'status' AS new_status
FROM enf.audit_log ORDER BY audit_id DESC LIMIT 50;
SELECT relation_name,operation,count(*) AS changes,
 count(*) FILTER(WHERE actor IS NULL) AS unattributed
FROM enf.audit_log WHERE recorded_at >= now()-interval '7 days'
GROUP BY relation_name,operation ORDER BY 1,2;
SELECT tgrelid::regclass,tgname,tgenabled FROM pg_trigger WHERE tgname='rs_enf_audit';
SELECT proname AS procedure_name, pg_get_function_identity_arguments(oid) AS arguments
FROM pg_proc WHERE pronamespace='enf'::regnamespace AND prokind='p' ORDER BY 1,2;
COMMIT;
