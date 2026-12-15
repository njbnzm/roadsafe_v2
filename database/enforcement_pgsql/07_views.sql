CREATE VIEW enf.patrol_summary AS
 SELECT a.activity_id,a.activity_name,a.start_time,a.status,
 (SELECT count(*) FROM public.enforcement_assignment e WHERE e.activity_id=a.activity_id) crew_count,
 (SELECT count(*) FROM public.traffic_violation v WHERE v.activity_id=a.activity_id) violation_count
 FROM public.enforcement_activity a;
CREATE VIEW enf.violation_details AS
 SELECT v.violation_id,v.violation_date,v.case_id,v.activity_id,t.violation_name,
 (SELECT count(*) FROM public.violation_evidence e WHERE e.violation_id=v.violation_id) evidence_count,
 (SELECT o.outcome_type FROM public.enforcement_outcome o WHERE o.violation_id=v.violation_id
 ORDER BY o.outcome_date DESC,o.outcome_id DESC LIMIT 1) latest_outcome
 FROM public.traffic_violation v JOIN public.violation_type t USING(violation_type_id);
CREATE VIEW enf.violation_statistics AS
 SELECT violation_name,count(*) AS total FROM enf.violation_details GROUP BY violation_name;
GRANT SELECT ON enf.patrol_summary,enf.violation_details,enf.violation_statistics TO rs_enf_app,rs_enf_reader;
