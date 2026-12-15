\set ON_ERROR_STOP on
-- RoadSafe v2 — Simulate two competing updates and roll back the synthetic patrol after checking the times.
BEGIN;
DO $$
DECLARE a text;
BEGIN
 CALL public.sp_plan_enforcement_activity('TEST_A','Time demo','Patrol','2026-01-01 12:00','2026-01-01 15:00',NULL,NULL,NULL,ARRAY['TEST_A'],a);
 CALL public.sp_update_enforcement_activity_status('TEST_A',a,'Ongoing','Planned','2026-01-01 11:30','2026-01-01 15:00');
 BEGIN
  CALL public.sp_update_enforcement_activity_status('TEST_A',a,'Completed','Planned','2026-01-01 11:30','2026-01-01 14:00');
  RAISE EXCEPTION 'Stale update accepted' USING ERRCODE='23514';
 EXCEPTION WHEN raise_exception THEN RAISE NOTICE 'Stale update blocked'; END;
 CALL public.sp_update_enforcement_activity_status('TEST_A',a,'Completed','Ongoing','2026-01-01 11:30','2026-01-01 14:00');
 PERFORM set_config('demo.id',a,true);
END $$;
DO $$ BEGIN
 IF NOT EXISTS(SELECT FROM public.enforcement_activity WHERE activity_id=current_setting('demo.id')
 AND status='Completed' AND start_time='2026-01-01 11:30' AND end_time='2026-01-01 14:00')
 THEN RAISE EXCEPTION 'Unexpected patrol times'; END IF;
END $$;
ROLLBACK;
