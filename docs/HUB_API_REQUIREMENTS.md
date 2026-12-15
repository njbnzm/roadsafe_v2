# Hub developer handoff
See [the tested Hub adapter](../hub/README.md) and apply script 12 before enabling the new request format.


The current HTTP client sends POST /api/pg/action/{name}. Keep the existing server-side API key validation and allowlist. Treat the Laravel server as the authenticated source of actor_id only after verifying the caller. Never accept a browser-supplied officer identity as proof of authorization. Use parameterized CALL statements with the exact signatures in [06_writes.sql](../database/enforcement_pgsql/06_writes.sql) and [10_status_times.sql](../database/enforcement_pgsql/10_status_times.sql). The first argument is always actor_id. A literal NULL occupies each OUT parameter in plain SQL. Decode description_json once into nullable text and crew_json into an ordered text array. Return JSON with ok true only after commit.

| Action (prepend public.sp_ for the SQL procedure) | Inputs after actor_id, in order | Laravel success response fields |
|---|---|---|
| plan_enforcement_activity | activity_name, activity_type, start_time, end_time, latitude, longitude, decoded description, decoded crew, NULL | returned = new ENF ID |
| update_enforcement_activity_status | activity_id, status, current_status, start_time, end_time | affected = 1 |
| add_enforcement_crew | activity_id, officer_id, role | returned = true |
| remove_enforcement_crew | activity_id, officer_id | returned = removed |
| record_patrol_violation | activity_id, violation_type_id, identity_id, violation_date, decoded description, NULL | returned = new VIO ID |
| record_case_violation | case_id, violation_type_id, identity_id, violation_date, decoded description, NULL | returned = new VIO ID |
| record_violation_evidence | violation_id, decoded description, file_path, evidence_type, uploaded_at, NULL | returned = new VEV ID |
| record_enforcement_outcome | violation_id, outcome_type, outcome_date, decoded description, NULL | returned = new OUT ID |

## Before switching
- Verify planner_id and recorded_by_traffic_police_id against actor_id. Officer_id is the crew member being changed. Use the first crew member as leader. Validate external references with their owners.
- In procedure mode evidence files use a UUID and the procedure returns the actual identifier. Do not call generate_violation_evidence_id or insert a second row. Never retry ambiguous writes automatically.
- **Status timing still needs coordination.** Laravel sends current_status, start_time and end_time. Use the six-argument overload in 10_status_times.sql for atomic expected-state and timestamp updates. The original three-argument variant changes only status. Assignment timestamps currently come from PostgreSQL localtimestamp. Agree on Asia/Kuala_Lumpur for timestamps.
- Script 12 returns distinct SQL states for duplicates, missing members and the final officer. Do not report a successful removal for a rejected operation. Validate activity state before recording a patrol violation. Check failures and roll back before returning errors.
- Keep existing pg query names. The three summary views do not cover every read. For example dashboard_planned_patrols needs assigned_by_traffic_police_id and a 14-day filter. Review remaining fields with the Hub developer. Verify Hub backups independently.
- Test against a disposable copy. Verify database calls using Hub code or server-side execution logs. Audit triggers alone also fire on direct writes and cannot prove procedure usage.
