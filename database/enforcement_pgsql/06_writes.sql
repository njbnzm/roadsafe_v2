-- Shared sequence preserves prefixes and never truncates longer numbers.
CREATE SEQUENCE enf.ids MAXVALUE 99999999999999999;
SELECT setval('enf.ids', greatest(1,coalesce(max(substring(id from 4)::bigint),0)+1),false)
FROM (SELECT activity_id id FROM public.enforcement_activity
 UNION ALL SELECT violation_id FROM public.traffic_violation
 UNION ALL SELECT violation_evidence_id FROM public.violation_evidence
 UNION ALL SELECT outcome_id FROM public.enforcement_outcome) s
WHERE id ~ '^(ENF|VIO|VEV|OUT)[0-9]+$';
CREATE FUNCTION enf.new_id(prefix text) RETURNS text LANGUAGE sql AS $$
 SELECT prefix||lpad(n,greatest(4,length(n)),'0') FROM
 (SELECT nextval('enf.ids')::text n) x
$$;
CREATE FUNCTION enf.actor(id text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
 IF nullif(btrim(id),'') IS NULL OR length(id)>20 THEN RAISE EXCEPTION 'Invalid officer'; END IF;
 PERFORM set_config('enf.actor',id,true);
END $$;

CREATE PROCEDURE enf.plan_enforcement_activity(officer text, title text, kind text, starts timestamp, ends timestamp, lat numeric, lon numeric, notes text, crew text[], OUT id text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM enf.actor(officer);
 IF coalesce(cardinality(crew),0)=0 OR EXISTS(SELECT FROM unnest(crew) x WHERE nullif(trim(x),'') IS NULL) THEN RAISE EXCEPTION 'Crew required'; END IF;
 id := enf.new_id('ENF');
 INSERT INTO public.enforcement_activity(activity_id,activity_name,activity_type,start_time,end_time,latitude,longitude,description,status,assigned_by_traffic_police_id)
 VALUES(id,title,kind,starts,ends,lat,lon,notes,'Planned',officer);
 INSERT INTO public.enforcement_assignment(traffic_police_id,activity_id,assigned_date,role)
 SELECT member,id,localtimestamp,CASE WHEN pos=1 THEN 'Team leader' ELSE 'Officer' END
 FROM unnest(crew) WITH ORDINALITY AS c(member,pos);
 PERFORM set_config('enf.actor','',true);
END $$;

CREATE PROCEDURE enf.update_enforcement_activity_status(officer text, patrol text, new_status text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM enf.actor(officer);
 UPDATE public.enforcement_activity SET status=new_status
 WHERE activity_id=patrol AND ((status='Planned' AND new_status IN ('Ongoing','Cancelled'))
 OR (status='Ongoing' AND new_status IN ('Completed','Cancelled')));
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown patrol or invalid transition'; END IF;
 PERFORM set_config('enf.actor','',true);
END $$;

CREATE PROCEDURE enf.add_enforcement_crew(officer text, patrol text, member text, crew_role text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM enf.actor(officer);
 PERFORM FROM public.enforcement_activity WHERE activity_id=patrol FOR UPDATE;
 IF NOT FOUND OR crew_role NOT IN ('Officer','Team leader') OR nullif(trim(member),'') IS NULL THEN RAISE EXCEPTION 'Invalid assignment'; END IF;
 IF crew_role='Team leader' AND EXISTS(SELECT FROM public.enforcement_assignment WHERE activity_id=patrol AND role='Team leader') THEN RAISE EXCEPTION 'Leader already assigned'; END IF;
 INSERT INTO public.enforcement_assignment(traffic_police_id,activity_id,assigned_date,role) VALUES(member,patrol,localtimestamp,crew_role);
 PERFORM set_config('enf.actor','',true);
END $$;

CREATE PROCEDURE enf.remove_enforcement_crew(officer text, patrol text, member text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM enf.actor(officer);
 DELETE FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member AND role='Officer';
 IF NOT FOUND THEN RAISE EXCEPTION 'Missing officer or protected leader'; END IF;
 PERFORM set_config('enf.actor','',true);
END $$;

CREATE PROCEDURE enf.record_patrol_violation(officer text, source_id text, kind text, person text, happened timestamp, notes text, OUT id text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM enf.actor(officer);
 IF nullif(trim(source_id),'') IS NULL OR nullif(trim(person),'') IS NULL THEN RAISE EXCEPTION 'Missing source or person'; END IF;
 id := enf.new_id('VIO');
 INSERT INTO public.traffic_violation(violation_id,case_id,violation_type_id,identity_id,activity_id,violation_date,description)
 VALUES(id,NULL,kind,person,source_id,happened,notes);
 PERFORM set_config('enf.actor','',true);
END $$;

CREATE PROCEDURE enf.record_case_violation(officer text, source_id text, kind text, person text, happened timestamp, notes text, OUT id text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM enf.actor(officer);
 IF nullif(trim(source_id),'') IS NULL OR nullif(trim(person),'') IS NULL THEN RAISE EXCEPTION 'Missing source or person'; END IF;
 id := enf.new_id('VIO');
 INSERT INTO public.traffic_violation(violation_id,case_id,violation_type_id,identity_id,activity_id,violation_date,description)
 VALUES(id,source_id,kind,person,NULL,happened,notes);
 PERFORM set_config('enf.actor','',true);
END $$;

CREATE PROCEDURE enf.record_violation_evidence(officer text, violation text, notes text, path text, kind text, uploaded timestamp, OUT id text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM enf.actor(officer);
 id := enf.new_id('VEV');
 INSERT INTO public.violation_evidence(violation_evidence_id,violation_id,description,file_path,evidence_type,uploaded_at)
 VALUES(id,violation,notes,path,kind,uploaded);
 PERFORM set_config('enf.actor','',true);
END $$;

CREATE PROCEDURE enf.record_enforcement_outcome(officer text, violation text, kind text, recorded timestamp, notes text, OUT id text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM enf.actor(officer);
 IF kind NOT IN ('Summons issued','Warning','Vehicle impounded','Referred to court') THEN RAISE EXCEPTION 'Invalid outcome'; END IF;
 id := enf.new_id('OUT');
 INSERT INTO public.enforcement_outcome(outcome_id,outcome_type,outcome_date,outcome_status,description,recorded_by_traffic_police_id,violation_id)
 VALUES(id,kind,recorded,'Pending',notes,officer,violation);
 PERFORM set_config('enf.actor','',true);
END $$;
REVOKE EXECUTE ON ALL ROUTINES IN SCHEMA enf FROM PUBLIC;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA enf TO rs_enf_app;
