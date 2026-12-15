CREATE TABLE public.enforcement_audit_log (
 audit_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 db_login name NOT NULL DEFAULT session_user,
 actor text, client_ip inet DEFAULT inet_client_addr(),
 transaction_id bigint DEFAULT txid_current(),
 relation_name text NOT NULL, operation text NOT NULL,
 before_row jsonb, after_row jsonb
);
CREATE INDEX idx_enforcement_audit_time ON public.enforcement_audit_log(recorded_at);
-- Only the audit trigger writes with its owner’s rights so existing writers need no audit-table access.
CREATE FUNCTION public.fn_audit_enforcement_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 INSERT INTO public.enforcement_audit_log(actor,relation_name,operation,before_row,after_row)
 VALUES (nullif(current_setting('roadsafe.actor',true),''),TG_TABLE_NAME,TG_OP,
         to_jsonb(OLD),to_jsonb(NEW));
 RETURN NULL;
END $$;
REVOKE EXECUTE ON FUNCTION public.fn_audit_enforcement_change() FROM PUBLIC;
DO $$
DECLARE t text;
BEGIN
 FOREACH t IN ARRAY ARRAY['violation_type','enforcement_activity','enforcement_assignment',
 'traffic_violation','violation_evidence','enforcement_outcome'] LOOP
 EXECUTE format('CREATE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON public.%I
 FOR EACH ROW EXECUTE FUNCTION public.fn_audit_enforcement_change()', 'trg_audit_'||t,t);
 END LOOP;
END $$;
