BEGIN READ ONLY;
SELECT audit_id,recorded_at,db_login,actor,relation_name,operation,
 before_row->>'status' AS old_status,after_row->>'status' AS new_status
FROM public.enforcement_audit_log ORDER BY audit_id DESC LIMIT 50;
SELECT relation_name,operation,count(*) AS changes,
 count(*) FILTER(WHERE actor IS NULL) AS unattributed
FROM public.enforcement_audit_log WHERE recorded_at >= now()-interval '7 days'
GROUP BY relation_name,operation ORDER BY 1,2;
SELECT tgrelid::regclass,tgname,tgenabled FROM pg_trigger WHERE tgfoid=to_regprocedure('public.fn_audit_enforcement_change()') AND NOT tgisinternal;
SELECT proname AS procedure_name, pg_get_function_identity_arguments(oid) AS arguments
FROM pg_proc WHERE pronamespace='public'::regnamespace AND prokind='p'
 AND proname IN ('sp_plan_enforcement_activity', 'sp_update_enforcement_activity_status', 'sp_add_enforcement_crew', 'sp_remove_enforcement_crew', 'sp_record_patrol_violation', 'sp_record_case_violation', 'sp_record_violation_evidence', 'sp_record_enforcement_outcome') ORDER BY 1,2;
COMMIT;
