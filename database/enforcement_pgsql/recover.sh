#!/bin/bash
set -euo pipefail
file=$(realpath -e "${1:?Pass a trusted .dump path}")
cd "$(dirname "$file")"
name=$(basename "$file")
[[ $name =~ ^roadsafe_[0-9]+T[0-9]+Z[.]dump$ ]] || exit 2
expected=$(sha256sum "$name")
[[ $expected == "$(cat "$name.sha256")" ]] || { echo 'Checksum mismatch' >&2; exit 1; }
target="roadsafe_recovery_$(date -u +%Y%m%d_%H%M%S)_$$"
createdb -w -T template0 "$target"
echo "Recovery target $target"
pg_restore -w --exit-on-error --single-transaction -d "$target" "$name"
psql -X -w -v ON_ERROR_STOP=1 -d "$target" <<'SQL'
SELECT current_database(),(SELECT count(*) FROM public.enforcement_activity) patrols,
 (SELECT count(*) FROM public.traffic_violation) violations,
 (SELECT count(*) FROM public.enforcement_assignment) crew,
 (SELECT count(*) FROM public.violation_evidence) evidence,
 (SELECT count(*) FROM public.enforcement_outcome) outcomes,
 (SELECT count(*) FROM public.violation_type) types;
SELECT count(*) AS procedures FROM pg_proc WHERE pronamespace='public'::regnamespace AND prokind='p'
 AND proname IN ('sp_plan_enforcement_activity', 'sp_update_enforcement_activity_status', 'sp_add_enforcement_crew', 'sp_remove_enforcement_crew', 'sp_record_patrol_violation', 'sp_record_case_violation', 'sp_record_violation_evidence', 'sp_record_enforcement_outcome');
SELECT count(*) AS audit_triggers FROM pg_trigger WHERE tgfoid=to_regprocedure('public.fn_audit_enforcement_change()') AND NOT tgisinternal;
SQL
