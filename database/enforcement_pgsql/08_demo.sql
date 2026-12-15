\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE rs_enf_app;
DO $$
DECLARE a text;
BEGIN
 BEGIN
  DELETE FROM public.enforcement_assignment WHERE false;
  RAISE EXCEPTION 'Direct delete was allowed';
 EXCEPTION WHEN insufficient_privilege THEN RAISE NOTICE 'Direct delete blocked';
 END;
 CALL enf.plan_enforcement_activity('DEMO_A','Demo','Patrol',localtimestamp,NULL,2.2,102.2,NULL,ARRAY['DEMO_A'],a);
 CALL enf.add_enforcement_crew('DEMO_A',a,'DEMO_B','Officer');
 CALL enf.remove_enforcement_crew('DEMO_A',a,'DEMO_B');
 BEGIN
  CALL enf.remove_enforcement_crew('DEMO_A',a,'DEMO_A');
  RAISE EXCEPTION 'Unprotected leader' USING ERRCODE='23514';
 EXCEPTION WHEN raise_exception THEN RAISE NOTICE 'Leader protected';
 END;
 CALL enf.update_enforcement_activity_status('DEMO_A',a,'Ongoing');
 PERFORM set_config('demo.patrol',a,true);
END $$;
RESET ROLE;
SELECT set_config('demo.type',(SELECT violation_type_id FROM public.violation_type LIMIT 1),true);
SET LOCAL ROLE rs_enf_app;
DO $$
DECLARE a text:=current_setting('demo.patrol'); typ text:=current_setting('demo.type');
 v text; other_id text; attachment text; result_id text;
BEGIN
 CALL enf.record_patrol_violation('DEMO_A',a,typ,'DEMO_PERSON',localtimestamp,NULL,v);
 CALL enf.record_case_violation('DEMO_A','DEMO_CASE',typ,'DEMO_PERSON',localtimestamp,NULL,other_id);
 CALL enf.record_violation_evidence('DEMO_A',v,NULL,'demo/example.jpg','Photo',localtimestamp,attachment);
 CALL enf.record_enforcement_outcome('DEMO_A',v,'Warning',localtimestamp,NULL,result_id);
 IF NOT EXISTS(SELECT FROM enf.violation_details WHERE violation_id=v AND evidence_count=1 AND latest_outcome='Warning')
 OR NOT EXISTS(SELECT FROM enf.patrol_summary WHERE activity_id=a AND crew_count=1 AND violation_count=1 AND status='Ongoing')
 THEN RAISE EXCEPTION 'Unexpected view results'; END IF;
END $$;
SET LOCAL ROLE rs_enf_auditor;
SELECT operation,relation_name,actor,before_row->>'status' AS old_status,after_row->>'status' AS new_status
 FROM enf.audit_log WHERE transaction_id=txid_current() ORDER BY audit_id;
DO $$ BEGIN
 IF (SELECT count(*) FROM enf.audit_log WHERE transaction_id=txid_current() AND actor='DEMO_A')<>9
 THEN RAISE EXCEPTION 'Expected nine audit entries'; END IF;
END $$;
ROLLBACK;
