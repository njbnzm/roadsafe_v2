# Hub changes compared with the original WS2 Live Query Kit

[main.py](#mainpy) · [queries.py](#queriespy) · [enforcement_api.py](#enforcement_apipy) · [Installation](README.md#3-on-the-teammates-hub-computer)

🟥 **−** removed from the original ZIP  ·  🟩 **+** added by the upgrade  ·  Unmarked lines give context. Each @@ header gives the original and updated line ranges. Expand long lines horizontally if needed. Empty lines and indentation changes count. Line endings and trailing spaces are normalized for display.

The three filenames below are the **output** of [prepare.py](prepare.py). Run it on the original host-api folder to obtain complete runnable files. Keep the team's .env private. Do not paste this comparison into Python.

## Why a third file?

The eight CALL strings could live in queries.py. I grouped them with the DB5-specific Python code so the shared handler stays small. For example, when removing the last officer, the procedure raises RS003. The helper translates that into the existing last_officer result. Replacing just the SQL strings would leave the generic handler treating that case as an error. A two-file implementation could put the statements in queries.py and the helpers in main.py. This version imports enforcement_api in both files, so deploy all three together.

## main.py

🟥 **11 removed** · 🟩 **19 added**

The shared action handler routes only pg writes through the DB5 helper. The existing cursor logic moves under else for the other databases.

```diff
--- original/main.py
+++ prepared-db5/main.py
@@ -31,6 +31,7 @@
 from fastapi import Body, Depends, FastAPI, HTTPException, Request, Security
 from fastapi.security import APIKeyHeader

+import enforcement_api
 from queries import ACTIONS, QUERIES

 load_dotenv()
@@ -311,23 +312,28 @@

     if not spec:
         raise HTTPException(404, f"Action '{name}' not defined for '{source}' in queries.py")
-    params = pick_params(spec, data)
+    params = (enforcement_api.bind(spec, data, pick_params)
+              if source == "pg" else pick_params(spec, data))
     t0 = time.perf_counter()
     conn = None
     returned = None

     try:
         conn = get_conn(src)
-        cur = conn.cursor()
-        cur.execute(to_driver_sql(src, spec["sql"]), params)
-
-        affected = cur.rowcount
-
-# Read the result when the SQL statement uses RETURNING.
-        if cur.description:
-            row = cur.fetchone()
-            if row:
-                returned = row[0]
+        if source == "pg":
+            affected, returned = enforcement_api.execute(
+                conn, spec, params, name, to_driver_sql(src, spec["sql"]))
+        else:
+            cur = conn.cursor()
+            cur.execute(to_driver_sql(src, spec["sql"]), params)
+
+            affected = cur.rowcount
+
+    # Read the result when the SQL statement uses RETURNING.
+            if cur.description:
+                row = cur.fetchone()
+                if row:
+                    returned = row[0]

         conn.commit()
         conn.close()
@@ -340,6 +346,8 @@
             except Exception:
                 pass

+        if source == "pg":
+            raise HTTPException(502, "Enforcement action failed. Check records before retrying.") from None
         raise HTTPException(502, f"{type(exc).__name__}: {str(exc)[:250]}")

     return {
```

## queries.py

🟥 **268 removed** · 🟩 **3 added**

The eight inline pg write definitions move behind one call to as_specs(). Follow the green line to the next section for the replacement SQL. Reads and other members’ actions are unchanged.

```diff
--- original/queries.py
+++ prepared-db5/queries.py
@@ -863,275 +863,10 @@
     },
 }

+import enforcement_api
+
 ACTIONS = {
-    "pg": {
-        "update_enforcement_activity_status": {
-            "sql": """
-                UPDATE enforcement_activity
-                SET
-                    status = ?,
-                    start_time = ?,
-                    end_time = ?
-                WHERE activity_id = ?
-                  AND status = ?
-            """,
-            "params": [
-                "status",
-                "start_time",
-                "end_time",
-                "activity_id",
-                "current_status",
-            ],
-        },
-        "record_patrol_violation": {
-            "sql": """
-                LOCK TABLE traffic_violation IN SHARE ROW EXCLUSIVE MODE;
-
-                WITH next_id AS (
-                    SELECT COALESCE(
-                        MAX(SUBSTRING(violation_id FROM 4)::bigint), 0
-                    ) + 1 AS number
-                    FROM traffic_violation
-                    WHERE violation_id ~ '^VIO[0-9]+$'
-                )
-                INSERT INTO traffic_violation (
-                    violation_id, case_id, violation_type_id, identity_id,
-                    activity_id, violation_date, description
-                )
-                SELECT
-                    'VIO' || LPAD(number::text, GREATEST(4, LENGTH(number::text)), '0'),
-                    NULL, ?, ?, ?, ?, (?::jsonb #>> '{}')
-                FROM next_id
-                RETURNING violation_id;
-            """,
-            "params": [
-                "violation_type_id",
-                "identity_id",
-                "activity_id",
-                "violation_date",
-                "description_json",
-            ],
-        },
-"record_enforcement_outcome": {
-    "sql": """
-        INSERT INTO enforcement_outcome (
-            outcome_id,
-            outcome_type,
-            outcome_status,
-            outcome_date,
-            recorded_by_traffic_police_id,
-            violation_id,
-            description
-        )
-        SELECT
-            'OUT' || LPAD(
-                (COALESCE(MAX(
-                    CAST(SUBSTRING(outcome_id FROM 4) AS INTEGER)
-                ), 0) + 1)::TEXT,
-                4,
-                '0'
-            ),
-            ?,
-            ?,
-            ?,
-            ?,
-            ?,
-            (?::jsonb #>> '{}')
-        FROM enforcement_outcome
-        WHERE EXISTS (
-            SELECT 1
-            FROM traffic_violation
-            WHERE violation_id = ?
-        )
-        RETURNING outcome_id
-    """,
-    "params": [
-        "outcome_type",
-        "outcome_status",
-        "outcome_date",
-        "recorded_by_traffic_police_id",
-        "violation_id",
-        "description_json",
-        "check_violation_id"
-    ],
-},
-"record_violation_evidence": {
-    "sql": """
-        INSERT INTO violation_evidence (
-            violation_evidence_id,
-            violation_id,
-            description,
-            file_path,
-            evidence_type,
-            uploaded_at
-        )
-        SELECT
-            ?,
-            ?,
-            (?::jsonb #>> '{}'),
-            ?,
-            ?,
-            ?
-        WHERE EXISTS (
-            SELECT 1
-            FROM traffic_violation
-            WHERE violation_id = ?
-        )
-        RETURNING violation_evidence_id
-    """,
-    "params": [
-        "violation_evidence_id",
-        "violation_id",
-        "description_json",
-        "file_path",
-        "evidence_type",
-        "uploaded_at",
-        "check_violation_id"
-    ],
-},
-        "plan_enforcement_activity": {
-            "sql": """
-                LOCK TABLE enforcement_activity IN SHARE ROW EXCLUSIVE MODE;
-
-                WITH roster AS (
-                    SELECT id, position
-                    FROM jsonb_array_elements_text(?::jsonb)
-                        WITH ORDINALITY AS officer(id, position)
-                ), next_id AS (
-                    SELECT COALESCE(MAX(SUBSTRING(activity_id FROM 4)::bigint), 0) + 1 AS number
-                    FROM enforcement_activity
-                    WHERE activity_id ~ '^ENF[0-9]+$'
-                ), activity AS (
-                    INSERT INTO enforcement_activity (
-                        activity_id, activity_name, activity_type, start_time, end_time,
-                        latitude, longitude, description, status, assigned_by_traffic_police_id
-                    )
-                    SELECT
-                        'ENF' || LPAD(number::text, GREATEST(4, LENGTH(number::text)), '0'),
-                        ?, ?, ?, ?, ?, ?, (?::jsonb #>> '{}'), 'Planned', ?
-                    FROM next_id
-                    WHERE EXISTS (SELECT 1 FROM roster)
-                    RETURNING activity_id
-                ), assignments AS (
-                    INSERT INTO enforcement_assignment (
-                        traffic_police_id, activity_id, assigned_date, role
-                    )
-                    SELECT officer.id, activity.activity_id, ?,
-                           CASE WHEN officer.position = 1 THEN 'Team leader' ELSE 'Officer' END
-                    FROM activity CROSS JOIN roster AS officer
-                )
-                SELECT activity_id FROM activity;
-            """,
-            "params": [
-                "crew_json", "activity_name", "activity_type", "start_time", "end_time",
-                "latitude", "longitude", "description_json", "planner_id", "assigned_date",
-            ],
-        },
-                "add_enforcement_crew": {
-            "sql": """
-                LOCK TABLE enforcement_assignment IN SHARE ROW EXCLUSIVE MODE;
-
-                WITH candidate AS (
-                    SELECT a.activity_id, ?::text AS officer_id, ?::text AS new_role
-                    FROM enforcement_activity AS a
-                    WHERE a.activity_id = ?
-                ), eligible AS (
-                    SELECT c.*
-                    FROM candidate AS c
-                    WHERE c.new_role IN ('Team leader', 'Officer')
-                      AND NOT EXISTS (
-                          SELECT 1
-                          FROM enforcement_assignment AS e
-                          WHERE e.activity_id = c.activity_id
-                            AND e.traffic_police_id = c.officer_id
-                      )
-                ), demoted AS (
-                    UPDATE enforcement_assignment AS e
-                    SET role = 'Officer'
-                    FROM eligible AS c
-                    WHERE e.activity_id = c.activity_id
-                      AND e.role = 'Team leader'
-                      AND c.new_role = 'Team leader'
-                    RETURNING e.traffic_police_id
-                )
-                INSERT INTO enforcement_assignment (
-                    traffic_police_id, activity_id, assigned_date, role
-                )
-                SELECT c.officer_id, c.activity_id, ?, c.new_role
-                FROM eligible AS c
-                CROSS JOIN (SELECT COUNT(*) FROM demoted) AS completed
-                RETURNING traffic_police_id;
-            """,
-            "params": ["officer_id", "role", "activity_id", "assigned_date"],
-        },
-                "remove_enforcement_crew": {
-            "sql": """
-                LOCK TABLE enforcement_assignment IN SHARE ROW EXCLUSIVE MODE;
-
-                WITH target AS (
-                    SELECT activity_id, traffic_police_id
-                    FROM enforcement_assignment
-                    WHERE activity_id = ? AND traffic_police_id = ?
-                ), removed AS (
-                    DELETE FROM enforcement_assignment AS e
-                    USING target AS t
-                    WHERE e.activity_id = t.activity_id
-                      AND e.traffic_police_id = t.traffic_police_id
-                      AND (
-                          SELECT COUNT(*)
-                          FROM enforcement_assignment AS crew
-                          WHERE crew.activity_id = t.activity_id
-                      ) > 1
-                    RETURNING e.activity_id, e.traffic_police_id, e.role
-                ), promoted AS (
-                    UPDATE enforcement_assignment AS e
-                    SET role = 'Team leader'
-                    FROM removed AS r
-                    WHERE r.role = 'Team leader'
-                      AND e.activity_id = r.activity_id
-                      AND e.traffic_police_id = (
-                          SELECT crew.traffic_police_id
-                          FROM enforcement_assignment AS crew
-                          WHERE crew.activity_id = r.activity_id
-                            AND crew.traffic_police_id <> r.traffic_police_id
-                          ORDER BY crew.assigned_date, crew.traffic_police_id
-                          LIMIT 1
-                      )
-                )
-                SELECT CASE
-                    WHEN EXISTS (SELECT 1 FROM removed) THEN 'removed'
-                    WHEN EXISTS (SELECT 1 FROM target) THEN 'last_officer'
-                    ELSE 'not_found'
-                END;
-            """,
-            "params": ["activity_id", "officer_id"],
-        },
-                "record_case_violation": {
-            "sql": """
-                LOCK TABLE traffic_violation IN SHARE ROW EXCLUSIVE MODE;
-
-                WITH next_id AS (
-                    SELECT COALESCE(MAX(SUBSTRING(violation_id FROM 4)::bigint), 0) + 1 AS number
-                    FROM traffic_violation
-                    WHERE violation_id ~ '^VIO[0-9]+$'
-                )
-                INSERT INTO traffic_violation (
-                    violation_id, case_id, violation_type_id, identity_id,
-                    activity_id, violation_date, description
-                )
-                SELECT
-                    'VIO' || LPAD(number::text, GREATEST(4, LENGTH(number::text)), '0'),
-                    ?, ?, ?, NULL, ?, (?::jsonb #>> '{}')
-                FROM next_id
-                RETURNING violation_id;
-            """,
-            "params": [
-                "case_id", "violation_type_id", "identity_id",
-                "violation_date", "description_json",
-            ],
-        },
-    },
-
+    "pg": enforcement_api.as_specs(),
     "pg2": {
     "accept_inspection_request": {
         "sql": """
```

## enforcement_api.py

🟥 **0 removed** · 🟩 **92 added**

New file. The eight CALL statements come first. as_specs adds actor_id, bind validates inputs and decodes JSON, and execute handles IDs, row counts and database errors. [Open the Python source](enforcement_api.py).

```diff
--- /dev/null
+++ prepared-db5/enforcement_api.py
@@ -0,0 +1,92 @@
+"""RoadSafe DB5. Only pg writes are dispatched here."""
+import json
+from fastapi import HTTPException
+
+# The original Hub converts question marks into psycopg2 placeholders.
+ACTIONS = {
+    "plan_enforcement_activity": (
+        "CALL public.sp_plan_enforcement_activity(?, ?, ?, ?::timestamp, ?::timestamp, ?::numeric, ?::numeric, ?, ?::text[], NULL)",
+        "activity_name activity_type start_time end_time latitude longitude description_json crew_json"),
+    "update_enforcement_activity_status": (
+        "CALL public.sp_update_enforcement_activity_status(?, ?, ?, ?, ?::timestamp, ?::timestamp)",
+        "activity_id status current_status start_time end_time"),
+    "add_enforcement_crew": (
+        "CALL public.sp_add_enforcement_crew(?, ?, ?, ?)", "activity_id officer_id role"),
+    "remove_enforcement_crew": (
+        "CALL public.sp_remove_enforcement_crew(?, ?, ?)", "activity_id officer_id"),
+    "record_patrol_violation": (
+        "CALL public.sp_record_patrol_violation(?, ?, ?, ?, ?::timestamp, ?, NULL)",
+        "activity_id violation_type_id identity_id violation_date description_json"),
+    "record_case_violation": (
+        "CALL public.sp_record_case_violation(?, ?, ?, ?, ?::timestamp, ?, NULL)",
+        "case_id violation_type_id identity_id violation_date description_json"),
+    "record_violation_evidence": (
+        "CALL public.sp_record_violation_evidence(?, ?, ?, ?, ?, ?::timestamp, NULL)",
+        "violation_id description_json file_path evidence_type uploaded_at"),
+    "record_enforcement_outcome": (
+        "CALL public.sp_record_enforcement_outcome(?, ?, ?, ?::timestamp, ?, NULL)",
+        "violation_id outcome_type outcome_date description_json"),
+}
+
+
+def as_specs():
+    return {name: {"sql": sql, "params": ["actor_id", *fields.split()]}
+            for name, (sql, fields) in ACTIONS.items()}
+
+
+def bind(spec, data, pick_params):
+    # The shared API key authenticates the calling application, not the officer.
+    actor = data.get("actor_id")
+    if not isinstance(actor, str) or not actor.strip() or len(actor) > 20:
+        raise HTTPException(400, "Authenticated actor_id required")
+    for key in ("planner_id", "recorded_by_traffic_police_id"):
+        if data.get(key, actor) != actor:
+            raise HTTPException(400, "Officer mismatch")
+    if data.get("check_violation_id", data.get("violation_id")) != data.get("violation_id"):
+        raise HTTPException(400, "Violation mismatch")
+    if data.get("outcome_status", "Pending") != "Pending":
+        raise HTTPException(400, "Expected Pending")
+    values = pick_params(spec, data)
+    for i, field in enumerate(spec["params"]):
+        if field in ("description_json", "crew_json"):
+            try:
+                value = json.loads(values[i])
+            except (ValueError, TypeError):
+                raise HTTPException(400, "Invalid " + field) from None
+            if field == "crew_json":
+                if not isinstance(value, list) or not value or not all(
+                    isinstance(x, str) and x.strip() and len(x) <= 20 for x in value
+                ) or len(set(value)) != len(value):
+                    raise HTTPException(400, "Expected distinct crew IDs")
+            elif value is not None and not isinstance(value, str):
+                raise HTTPException(400, "Expected text or null")
+            values[i] = value
+        elif isinstance(values[i], (dict, list, bool)):
+            raise HTTPException(400, "Invalid " + field)
+    return values
+
+
+def execute(conn, spec, params, name, driver_sql):
+    try:
+        with conn.cursor() as cur:
+            cur.execute("SET LOCAL TIME ZONE 'Asia/Kuala_Lumpur'")
+            cur.execute(driver_sql, params)
+            if cur.description:
+                result = cur.fetchone()[0]
+                if not isinstance(result, str) or not result:
+                    raise ValueError("Expected procedure output ID")
+            else:
+                result = {"add_enforcement_crew": params[2],
+                          "remove_enforcement_crew": "removed"}.get(name)
+        # CALL rowcount is unreliable for procedures without OUT parameters.
+        return 1, result
+    except Exception as exc:
+        conn.rollback()
+        code = getattr(exc, "pgcode", None)
+        if name == "add_enforcement_crew" and code == "RS001":
+            return 0, None
+        if name == "remove_enforcement_crew" and code in ("RS002", "RS003"):
+            return 0, "not_found" if code == "RS002" else "last_officer"
+        if name == "update_enforcement_activity_status" and code == "P0001":
+            return 0, None
+        raise
```
