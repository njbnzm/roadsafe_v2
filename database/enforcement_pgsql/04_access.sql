-- One-time installation. Stop on collisions with existing roles or schemas.
CREATE ROLE rs_enf_owner NOLOGIN;
CREATE ROLE rs_enf_app NOLOGIN;
CREATE ROLE rs_enf_auditor NOLOGIN;
CREATE ROLE rs_enf_reader NOLOGIN;
CREATE SCHEMA enf AUTHORIZATION rs_enf_owner;
GRANT USAGE ON SCHEMA public TO rs_enf_owner;
GRANT SELECT, TRIGGER ON public.enforcement_activity, public.enforcement_assignment,
 public.violation_type, public.traffic_violation, public.violation_evidence,
 public.enforcement_outcome TO rs_enf_owner;
GRANT INSERT, UPDATE(status) ON public.enforcement_activity TO rs_enf_owner;
GRANT INSERT, DELETE ON public.enforcement_assignment TO rs_enf_owner;
GRANT INSERT ON public.traffic_violation, public.violation_evidence, public.enforcement_outcome TO rs_enf_owner;
SET LOCAL ROLE rs_enf_owner;
SET LOCAL search_path = pg_catalog,enf,pg_temp;
ALTER DEFAULT PRIVILEGES REVOKE EXECUTE ON ROUTINES FROM PUBLIC;
GRANT USAGE ON SCHEMA enf TO rs_enf_app,rs_enf_reader,rs_enf_auditor;
