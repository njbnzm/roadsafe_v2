"""RoadSafe DB5. Only pg writes are dispatched here."""
import json
from fastapi import HTTPException

# The original Hub converts question marks into psycopg2 placeholders.
ACTIONS = {
    "plan_enforcement_activity": (
        "CALL public.sp_plan_enforcement_activity(?, ?, ?, ?::timestamp, ?::timestamp, ?::numeric, ?::numeric, ?, ?::text[], NULL)",
        "activity_name activity_type start_time end_time latitude longitude description_json crew_json"),
    "update_enforcement_activity_status": (
        "CALL public.sp_update_enforcement_activity_status(?, ?, ?, ?, ?::timestamp, ?::timestamp)",
        "activity_id status current_status start_time end_time"),
    "add_enforcement_crew": (
        "CALL public.sp_add_enforcement_crew(?, ?, ?, ?)", "activity_id officer_id role"),
    "remove_enforcement_crew": (
        "CALL public.sp_remove_enforcement_crew(?, ?, ?)", "activity_id officer_id"),
    "record_patrol_violation": (
        "CALL public.sp_record_patrol_violation(?, ?, ?, ?, ?::timestamp, ?, NULL)",
        "activity_id violation_type_id identity_id violation_date description_json"),
    "record_case_violation": (
        "CALL public.sp_record_case_violation(?, ?, ?, ?, ?::timestamp, ?, NULL)",
        "case_id violation_type_id identity_id violation_date description_json"),
    "record_violation_evidence": (
        "CALL public.sp_record_violation_evidence(?, ?, ?, ?, ?, ?::timestamp, NULL)",
        "violation_id description_json file_path evidence_type uploaded_at"),
    "record_enforcement_outcome": (
        "CALL public.sp_record_enforcement_outcome(?, ?, ?, ?::timestamp, ?, NULL)",
        "violation_id outcome_type outcome_date description_json"),
}


def as_specs():
    return {name: {"sql": sql, "params": ["actor_id", *fields.split()]}
            for name, (sql, fields) in ACTIONS.items()}


def bind(spec, data, pick_params):
    # The shared API key authenticates the calling application, not the officer.
    actor = data.get("actor_id")
    if not isinstance(actor, str) or not actor.strip() or len(actor) > 20:
        raise HTTPException(400, "Authenticated actor_id required")
    for key in ("planner_id", "recorded_by_traffic_police_id"):
        if data.get(key, actor) != actor:
            raise HTTPException(400, "Officer mismatch")
    if data.get("check_violation_id", data.get("violation_id")) != data.get("violation_id"):
        raise HTTPException(400, "Violation mismatch")
    if data.get("outcome_status", "Pending") != "Pending":
        raise HTTPException(400, "Expected Pending")
    values = pick_params(spec, data)
    for i, field in enumerate(spec["params"]):
        if field in ("description_json", "crew_json"):
            try:
                value = json.loads(values[i])
            except (ValueError, TypeError):
                raise HTTPException(400, "Invalid " + field) from None
            if field == "crew_json":
                if not isinstance(value, list) or not value or not all(
                    isinstance(x, str) and x.strip() and len(x) <= 20 for x in value
                ) or len(set(value)) != len(value):
                    raise HTTPException(400, "Expected distinct crew IDs")
            elif value is not None and not isinstance(value, str):
                raise HTTPException(400, "Expected text or null")
            values[i] = value
        elif isinstance(values[i], (dict, list, bool)):
            raise HTTPException(400, "Invalid " + field)
    return values


def execute(conn, spec, params, name, driver_sql):
    try:
        with conn.cursor() as cur:
            cur.execute("SET LOCAL TIME ZONE 'Asia/Kuala_Lumpur'")
            cur.execute(driver_sql, params)
            if cur.description:
                result = cur.fetchone()[0]
                if not isinstance(result, str) or not result:
                    raise ValueError("Expected procedure output ID")
            else:
                result = {"add_enforcement_crew": params[2],
                          "remove_enforcement_crew": "removed"}.get(name)
        # CALL rowcount is unreliable for procedures without OUT parameters.
        return 1, result
    except Exception as exc:
        conn.rollback()
        code = getattr(exc, "pgcode", None)
        if name == "add_enforcement_crew" and code == "RS001":
            return 0, None
        if name == "remove_enforcement_crew" and code in ("RS002", "RS003"):
            return 0, "not_found" if code == "RS002" else "last_officer"
        if name == "update_enforcement_activity_status" and code == "P0001":
            return 0, None
        raise
