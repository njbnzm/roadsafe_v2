-- Read-only. Run before and after installation on roadsafe_enforcement.
SELECT c.relname AS table_name, t.tgname AS trigger_name,
       CASE t.tgenabled WHEN 'O' THEN 'enabled' WHEN 'D' THEN 'disabled'
            WHEN 'R' THEN 'replica only' WHEN 'A' THEN 'always' END AS state,
       pg_get_triggerdef(t.oid) AS definition
FROM pg_trigger t
JOIN pg_class c ON c.oid = t.tgrelid
WHERE c.relnamespace = 'public'::regnamespace
  AND c.relname IN ('violation_type','enforcement_activity','enforcement_assignment',
                    'traffic_violation','violation_evidence','enforcement_outcome')
  AND NOT t.tgisinternal
ORDER BY 1,2;
