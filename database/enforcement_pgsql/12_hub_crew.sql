-- Run after 10_status_times.sql. Keep the Hub's existing leader handover rules.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL lock_timeout='5s';
DO $$ BEGIN
 IF current_database() <> 'roadsafe_enforcement' OR
    to_regprocedure('public.sp_update_enforcement_activity_status(text,text,text,text,timestamp,timestamp)') IS NULL
 THEN RAISE EXCEPTION 'Check the database and apply script 10 first'; END IF;
END $$;
CREATE OR REPLACE PROCEDURE public.sp_add_enforcement_crew(officer text, patrol text, member text, crew_role text)
LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM public.fn_set_enforcement_actor(officer);
 PERFORM FROM public.enforcement_activity WHERE activity_id=patrol FOR UPDATE;
 IF NOT FOUND OR EXISTS(SELECT FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member)
 THEN RAISE EXCEPTION 'Missing activity or duplicate officer' USING ERRCODE='RS001'; END IF;
 IF crew_role IS NULL OR crew_role NOT IN ('Officer','Team leader') OR nullif(trim(member),'') IS NULL
 THEN RAISE EXCEPTION 'Invalid assignment'; END IF;
 IF crew_role='Team leader' THEN
  UPDATE public.enforcement_assignment SET role='Officer' WHERE activity_id=patrol AND role='Team leader';
 END IF;
 INSERT INTO public.enforcement_assignment(traffic_police_id,activity_id,assigned_date,role)
 VALUES(member,patrol,localtimestamp,crew_role);
 PERFORM set_config('roadsafe.actor','',true);
END $$;

CREATE OR REPLACE PROCEDURE public.sp_remove_enforcement_crew(officer text, patrol text, member text)
LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
DECLARE old_role text; replacement text;
BEGIN
 PERFORM public.fn_set_enforcement_actor(officer);
 PERFORM FROM public.enforcement_activity WHERE activity_id=patrol FOR UPDATE;
 SELECT role INTO old_role FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member;
 IF NOT FOUND THEN RAISE EXCEPTION 'Missing officer' USING ERRCODE='RS002'; END IF;
 SELECT traffic_police_id INTO replacement FROM public.enforcement_assignment
 WHERE activity_id=patrol AND traffic_police_id<>member ORDER BY assigned_date,traffic_police_id LIMIT 1;
 IF NOT FOUND THEN RAISE EXCEPTION 'Last officer' USING ERRCODE='RS003'; END IF;
 DELETE FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member;
 IF old_role='Team leader' THEN
  UPDATE public.enforcement_assignment SET role='Team leader' WHERE activity_id=patrol AND traffic_police_id=replacement;
 END IF;
 PERFORM set_config('roadsafe.actor','',true);
END $$;
COMMIT;
