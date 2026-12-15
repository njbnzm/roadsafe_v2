CREATE TABLE enf.audit_log (
 audit_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 db_login name NOT NULL DEFAULT session_user,
 actor text, client_ip inet DEFAULT inet_client_addr(),
 transaction_id bigint DEFAULT txid_current(),
 relation_name text NOT NULL, operation text NOT NULL,
 before_row jsonb, after_row jsonb
);
CREATE INDEX audit_time ON enf.audit_log(recorded_at);
-- Only the audit trigger writes with its owner’s rights so existing writers need no audit-table access.
CREATE FUNCTION enf.audit_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 INSERT INTO enf.audit_log(actor,relation_name,operation,before_row,after_row)
 VALUES (nullif(current_setting('enf.actor',true),''),TG_TABLE_NAME,TG_OP,
         to_jsonb(OLD),to_jsonb(NEW));
 RETURN NULL;
END $$;
DO $$
DECLARE t text;
BEGIN
 FOREACH t IN ARRAY ARRAY['violation_type','enforcement_activity','enforcement_assignment',
 'traffic_violation','violation_evidence','enforcement_outcome'] LOOP
 EXECUTE format('CREATE TRIGGER rs_enf_audit AFTER INSERT OR UPDATE OR DELETE ON public.%I
 FOR EACH ROW EXECUTE FUNCTION enf.audit_change()',t);
 END LOOP;
END $$;
