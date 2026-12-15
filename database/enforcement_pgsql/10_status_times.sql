-- Apply once after install.sql using the same administrator.
-- Preserve the original three-argument version for the existing demo.
\set ON_ERROR_STOP on
BEGIN;
DO $$ BEGIN
 IF current_database() <> 'roadsafe_enforcement' THEN RAISE EXCEPTION 'Wrong database'; END IF;
END $$;
GRANT UPDATE(start_time,end_time) ON public.enforcement_activity TO rs_enf_owner;
SET LOCAL ROLE rs_enf_owner;
-- RoadSafe v2 — Check the expected status and update both times in one write. Keep the original signature.
CREATE PROCEDURE enf.update_enforcement_activity_status(
 officer text, patrol text, new_status text, expected_status text,
 starts timestamp, ends timestamp
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM enf.actor(officer);
 UPDATE public.enforcement_activity
 SET status=new_status,start_time=starts,end_time=ends
 WHERE activity_id=patrol AND status=expected_status
 AND ((status='Planned' AND new_status IN ('Ongoing','Cancelled'))
   OR (status='Ongoing' AND new_status IN ('Completed','Cancelled')));
 IF NOT FOUND THEN RAISE EXCEPTION 'Missing patrol, stale status or invalid transition'; END IF;
 PERFORM set_config('enf.actor','',true);
END $$;
REVOKE EXECUTE ON PROCEDURE enf.update_enforcement_activity_status(text,text,text,text,timestamp,timestamp) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE enf.update_enforcement_activity_status(text,text,text,text,timestamp,timestamp) TO rs_enf_app;
COMMIT;
