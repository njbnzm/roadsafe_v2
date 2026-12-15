# 🟩 New and updated code

[Installation guide](README.md) · [main.py](#mainpy) · [queries.py](#queriespy) · [Laravel](#laravel) · [PostgreSQL](#postgresql)

Green **+** lines show the current code compared with the original WS2 kit and unzipped Drive web folder. Each link opens the corresponding lines in the complete source. Whitespace at line ends is ignored. Copy files from the folders, never from the highlights.

## Hub

**main.py** validates the acting officer, decodes crew and description JSON, and handles procedure output IDs and errors. **queries.py** holds the eight CALL statements in ACTIONS["pg"]. Both files use the original names. Other database actions and read definitions are unchanged.

### main.py

[ws2-kit/host-api/main.py](ws2-kit/host-api/main.py)

[Lines 25–25](ws2-kit/host-api/main.py#L25-L25)

```diff
+import json
```

[Lines 307–365](ws2-kit/host-api/main.py#L307-L365)

```diff
+# RoadSafe DB5 — validate the acting officer and handle PostgreSQL CALL results.
+def bind_enforcement(spec, data):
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
+def execute_enforcement(conn, spec, params, name, driver_sql):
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
+
+
```

[Lines 374–375](ws2-kit/host-api/main.py#L374-L375)

```diff
+    params = (bind_enforcement(spec, data)
+              if source == "pg" else pick_params(spec, data))
```

[Lines 382–388](ws2-kit/host-api/main.py#L382-L388)

```diff
+        # RoadSafe DB5 — other sources keep their original cursor handling.
+        if source == "pg":
+            affected, returned = execute_enforcement(
+                conn, spec, params, name, to_driver_sql(src, spec["sql"]))
+        else:
+            cur = conn.cursor()
+            cur.execute(to_driver_sql(src, spec["sql"]), params)
```

[Lines 390–390](ws2-kit/host-api/main.py#L390-L390)

```diff
+            affected = cur.rowcount
```

[Lines 392–396](ws2-kit/host-api/main.py#L392-L396)

```diff
+            # Read the result when the SQL statement uses RETURNING.
+            if cur.description:
+                row = cur.fetchone()
+                if row:
+                    returned = row[0]
```

[Lines 409–410](ws2-kit/host-api/main.py#L409-L410)

```diff
+        if source == "pg":
+            raise HTTPException(502, "Enforcement action failed. Check records before retrying.") from None
```

### queries.py

[ws2-kit/host-api/queries.py](ws2-kit/host-api/queries.py)

[Lines 867–867](ws2-kit/host-api/queries.py#L867-L867)

```diff
+    # RoadSafe DB5 — pass the acting officer first in every procedure call.
```

[Lines 869–872](ws2-kit/host-api/queries.py#L869-L872)

```diff
+        "plan_enforcement_activity": {
+            "sql": "CALL public.sp_plan_enforcement_activity(?, ?, ?, ?::timestamp, ?::timestamp, ?::numeric, ?::numeric, ?, ?::text[], NULL)",
+            "params": ['actor_id', 'activity_name', 'activity_type', 'start_time', 'end_time', 'latitude', 'longitude', 'description_json', 'crew_json'],
+        },
```

[Lines 874–883](ws2-kit/host-api/queries.py#L874-L883)

```diff
+            "sql": "CALL public.sp_update_enforcement_activity_status(?, ?, ?, ?, ?::timestamp, ?::timestamp)",
+            "params": ['actor_id', 'activity_id', 'status', 'current_status', 'start_time', 'end_time'],
+        },
+        "add_enforcement_crew": {
+            "sql": "CALL public.sp_add_enforcement_crew(?, ?, ?, ?)",
+            "params": ['actor_id', 'activity_id', 'officer_id', 'role'],
+        },
+        "remove_enforcement_crew": {
+            "sql": "CALL public.sp_remove_enforcement_crew(?, ?, ?)",
+            "params": ['actor_id', 'activity_id', 'officer_id'],
```

[Lines 886–887](ws2-kit/host-api/queries.py#L886-L887)

```diff
+            "sql": "CALL public.sp_record_patrol_violation(?, ?, ?, ?, ?::timestamp, ?, NULL)",
+            "params": ['actor_id', 'activity_id', 'violation_type_id', 'identity_id', 'violation_date', 'description_json'],
```

[Lines 889–891](ws2-kit/host-api/queries.py#L889-L891)

```diff
+        "record_case_violation": {
+            "sql": "CALL public.sp_record_case_violation(?, ?, ?, ?, ?::timestamp, ?, NULL)",
+            "params": ['actor_id', 'case_id', 'violation_type_id', 'identity_id', 'violation_date', 'description_json'],
```

[Lines 893–895](ws2-kit/host-api/queries.py#L893-L895)

```diff
+        "record_violation_evidence": {
+            "sql": "CALL public.sp_record_violation_evidence(?, ?, ?, ?, ?, ?::timestamp, NULL)",
+            "params": ['actor_id', 'violation_id', 'description_json', 'file_path', 'evidence_type', 'uploaded_at'],
```

[Lines 897–899](ws2-kit/host-api/queries.py#L897-L899)

```diff
+        "record_enforcement_outcome": {
+            "sql": "CALL public.sp_record_enforcement_outcome(?, ?, ?, ?::timestamp, ?, NULL)",
+            "params": ['actor_id', 'violation_id', 'outcome_type', 'outcome_date', 'description_json'],
```

## Laravel

Six existing files changed. The config and feature test are new. The planning form was recovered from roadsafe-melaka and was absent from the Drive copy.

### DashboardController.php

[web/app/Http/Controllers/Police/DashboardController.php](web/app/Http/Controllers/Police/DashboardController.php)

[Lines 57–68](web/app/Http/Controllers/Police/DashboardController.php#L57-L68)

```diff
+            // RoadSafe v2 — Blade reads object properties. An invalid Hub reply should show an error instead of zero patrols.
+            $response = $hub->query('pg', 'dashboard_planned_patrols');
+            if (! ($response['ok'] ?? true) || ! is_array($response['rows'] ?? null)) {
+                throw new \RuntimeException('Invalid patrol response.');
+            }
+            $patrols = collect($response['rows'])->map(static fn ($row) => (object) $row);
+            $patrolsError = null;
+        } catch (\Throwable $e) {
+            report($e);
+            $patrols = collect();
+            $patrolsError = 'Upcoming patrols are temporarily unavailable.';
+        }
```

### PatrolController.php

[web/app/Http/Controllers/Police/PatrolController.php](web/app/Http/Controllers/Police/PatrolController.php)

[Lines 157–158](web/app/Http/Controllers/Police/PatrolController.php#L157-L158)

```diff
+            // RoadSafe v2 — Keep the planner and leader separate. The first crew member leads the patrol.
+            $result = $hub->enforcementAction($request, 'plan_enforcement_activity', [
```

[Lines 269–270](web/app/Http/Controllers/Police/PatrolController.php#L269-L270)

```diff
+            // RoadSafe v2 — Send the previous status and adjusted times so the Hub can reject stale updates.
+            $result = $hub->enforcementAction($request, 'update_enforcement_activity_status', [
```

[Lines 314–315](web/app/Http/Controllers/Police/PatrolController.php#L314-L315)

```diff
+        // RoadSafe v2 — officer_id is the new member. The signed-in officer performs the action.
+        $result = $hub->enforcementAction($request, 'add_enforcement_crew', [
```

[Lines 340–340](web/app/Http/Controllers/Police/PatrolController.php#L340-L340)

```diff
+    public function removeCrew(Request $request, string $activityId, string $officerId, HubApiService $hub): RedirectResponse {
```

[Lines 342–343](web/app/Http/Controllers/Police/PatrolController.php#L342-L343)

```diff
+        // RoadSafe v2 — The request identifies who removed the member named by the route.
+        $result = $hub->enforcementAction($request, 'remove_enforcement_crew', [
```

### ViolationController.php

[web/app/Http/Controllers/Police/ViolationController.php](web/app/Http/Controllers/Police/ViolationController.php)

[Lines 9–10](web/app/Http/Controllers/Police/ViolationController.php#L9-L10)

```diff
+// RoadSafe v2 — Resolve the existing helper for person IDs in the separate case database.
+use App\Support\NextId;
```

[Lines 346–347](web/app/Http/Controllers/Police/ViolationController.php#L346-L347)

```diff
+        // RoadSafe v2 — Keep the case database person ID separate from the officer who records the offence.
+        $response = $hub->enforcementAction($request, 'record_patrol_violation', [
```

[Lines 400–401](web/app/Http/Controllers/Police/ViolationController.php#L400-L401)

```diff
+            // RoadSafe v2 — Use the checked Hub action for case violations. The unused direct insert helper was removed.
+            $result = $hub->enforcementAction($request, 'record_case_violation', [
```

[Lines 444–448](web/app/Http/Controllers/Police/ViolationController.php#L444-L448)

```diff
+        $evidenceId = null;
+        // RoadSafe v2 — Only the legacy Hub reserves evidence IDs before upload.
+        if (! $hub->procedureContract()) {
+            $idResponse = $hub->query('pg', 'generate_violation_evidence_id');
+            $evidenceId = $idResponse['rows'][0]['violation_evidence_id'] ?? null;
```

[Lines 450–452](web/app/Http/Controllers/Police/ViolationController.php#L450-L452)

```diff
+            if (! ($idResponse['ok'] ?? false) || ! is_string($evidenceId) || $evidenceId === '') {
+                throw new \RuntimeException('The hub did not return an evidence ID.');
+            }
```

[Lines 457–457](web/app/Http/Controllers/Police/ViolationController.php#L457-L457)

```diff
+        $filename = ($evidenceId === null ? '' : $evidenceId.'-').Str::uuid().'.'.$file->extension();
```

[Lines 464–465](web/app/Http/Controllers/Police/ViolationController.php#L464-L465)

```diff
+        // RoadSafe v2 — The service omits the preallocated ID when PostgreSQL assigns it.
+        $response = $hub->enforcementAction($request, 'record_violation_evidence', [
```

[Lines 477–484](web/app/Http/Controllers/Police/ViolationController.php#L477-L484)

```diff
+        }
+
+        // RoadSafe v2 — Show the actual ID returned by PostgreSQL. An uncertain reply must not erase the upload.
+        if ($hub->procedureContract()) {
+            $evidenceId = $response['returned'] ?? null;
+            if (! is_string($evidenceId) || trim($evidenceId) === '') {
+                throw new \RuntimeException('Missing evidence ID after upload.');
+            }
```

[Lines 573–574](web/app/Http/Controllers/Police/ViolationController.php#L573-L574)

```diff
+        // RoadSafe v2 — Bind the audit actor to the logged-in officer for outcomes too.
+        $response = $hub->enforcementAction($request, 'record_enforcement_outcome', [
```

### HubApiService.php

[web/app/Services/HubApiService.php](web/app/Services/HubApiService.php)

[Lines 4–4](web/app/Services/HubApiService.php#L4-L4)

```diff
+use Illuminate\Http\Request;
```

[Lines 17–40](web/app/Services/HubApiService.php#L17-L40)

```diff
+    }
+
+    public function procedureContract(): bool
+    {
+        return config('enforcement.procedure_contract', false) === true;
+    }
+
+    public function enforcementAction(Request $request, string $name, array $params): array
+    {
+        $user = $request->user();
+        abort_unless($user && $user->roleKey() === 'police' && $user->account_status === 'Active', 403);
+        $actor = (string) $user->user_id;
+        abort_unless(trim($actor) !== '' && strlen($actor) <= 20, 403);
+
+        // RoadSafe v2 — Discard any supplied actor. Only send the authenticated ID when the Hub supports it.
+        unset($params['actor_id']);
+        if ($this->procedureContract()) {
+            $params['actor_id'] = $actor;
+            if ($name === 'record_violation_evidence') {
+                unset($params['violation_evidence_id']);
+            }
+        }
+
+        return $this->postAction('pg', $name, $params);
```

### Backups.php

[web/app/Support/Backups.php](web/app/Support/Backups.php)

[Lines 17–17](web/app/Support/Backups.php#L17-L17)

```diff
+ * use the VM dump for enforcement recovery, including its audit history and routines.
```

[Lines 143–143](web/app/Support/Backups.php#L143-L143)

```diff
+     * Excludes enforcement. Replaces each other database's records with the copy in the file. Each database is restored in its own
```

[Lines 156–161](web/app/Support/Backups.php#L156-L161)

```diff
+                continue;
+            }
+            // A JSON snapshot cannot recover the audit table, routines or ID sequence.
+            // RoadSafe v2 — Skip this section before opening a write connection. Other databases still restore.
+            if ($connection === 'enforcement') {
+                $failed[] = 'Traffic Enforcement (use the VM recovery script)';
```

### enforcement.php

[web/config/enforcement.php](web/config/enforcement.php)

[Lines 1–7](web/config/enforcement.php#L1-L7)

```diff
+<?php
+
+return [
+    // Enable only after the Hub accepts actor_id and generates evidence IDs in PostgreSQL.
+    // RoadSafe v2 — Default false keeps the existing Hub payload unchanged.
+    'procedure_contract' => env('ENFORCEMENT_PROCEDURE_CONTRACT', false),
+];
```

### backups.blade.php

[web/resources/views/it/backups.blade.php](web/resources/views/it/backups.blade.php)

[Lines 41–42](web/resources/views/it/backups.blade.php#L41-L42)

```diff
+                    {{-- RoadSafe v2 — Warn IT before confirmation that PostgreSQL recovery is separate. --}}
+                    <strong>Replaces eligible records</strong> with the copy you choose. The audit trail is kept. Traffic Enforcement requires separate recovery on the Ubuntu VM.</p>
```

[Lines 92–92](web/resources/views/it/backups.blade.php#L92-L92)

```diff
+                <p>Traffic Enforcement stays unchanged. Records in the other selected databases will be replaced. Anything added since that backup will be lost. Run a fresh backup first if you may need today's data.</p>
```

[Lines 94–94](web/resources/views/it/backups.blade.php#L94-L94)

```diff
+                    <input id="restore-confirm" type="checkbox" name="confirm" value="1" form="restore-form" class="size-5 accent-rs-red">I understand eligible records will be replaced</label>
```

### create.blade.php

[web/resources/views/police/patrols/create.blade.php](web/resources/views/police/patrols/create.blade.php)

[Lines 1–150](web/resources/views/police/patrols/create.blade.php#L1-L150)

```diff
+<x-layouts.portal title="Plan an activity" heading="Plan a patrol, roadblock or speed trap" subheading="Choose where and when, and who is on duty.">
+    <nav aria-label="Breadcrumb" class="-mt-1 mb-2 text-sm"><a href="{{ route('police.patrols.index') }}" class="font-semibold text-rs-blue underline">Enforcement</a>
+        <span class="text-rs-muted">/ New activity</span></nav>
+
+    @if ($errors->any())
+        @php($fields = collect($errors->keys())->unique(fn ($f) => $errors->first($f)))
+        <div class="notice notice-error mb-4" role="alert" tabindex="-1" id="error-summary">
+            <x-lucide-circle-alert aria-hidden="true" />
+            <div>
+                <p class="font-semibold">Nothing was saved. Fix {{ $fields->count() === 1 ? 'this' : 'these '.$fields->count() }} first:</p>
+                <ul class="mt-1 list-disc pl-5">
+                    @foreach ($fields as $field)
+                        <li><a href="#{{ $field === 'crew' ? 'leader' : $field }}" class="underline">{{ $errors->first($field) }}</a></li>
+                    @endforeach
+                </ul>
+            </div>
+        </div>
+        <script>document.getElementById('error-summary').focus();</script>
+    @endif
+
+    <form method="POST" action="{{ route('police.patrols.store') }}" class="grid gap-3 xl:grid-cols-[minmax(0,1.5fr)_minmax(300px,1fr)]" data-submitting="Saving..." novalidate>
+        @csrf
+        <div class="grid content-start gap-3">
+            <fieldset class="card grid gap-3 p-4">
+                <legend class="float-left mb-1 w-full font-display text-lg font-semibold">What and when</legend>
+                <div class="grid gap-3 sm:grid-cols-2">
+                    <div class="field">
+                        <label for="activity_type">Type <span class="text-rs-red" aria-hidden="true">*</span></label>
+                        <select id="activity_type" name="activity_type" class="input">
+                            @foreach ($types as $t)<option value="{{ $t }}" @selected(old('activity_type') === $t)>{{ $t }}</option>@endforeach
+                        </select>
+                    </div>
+                    <div class="field">
+                        <label for="road">Road or area <span class="text-rs-red" aria-hidden="true">*</span></label>
+                        <input id="road" name="road" type="text" maxlength="120" required class="input" value="{{ old('road') }}" placeholder="Jalan Ayer Keroh"
+                               @error('road') aria-invalid="true" aria-describedby="road-error" @enderror>
+                        @error('road') <p id="road-error" class="field-error">{{ $message }}</p> @enderror
+                    </div>
+                    <div class="field">
+                        <label for="start_time">Starts <span class="text-rs-red" aria-hidden="true">*</span></label>
+                        <input id="start_time" name="start_time" type="datetime-local" required class="input"
+                               value="{{ old('start_time', now()->addDay()->setTime(8, 0)->format('Y-m-d\TH:i')) }}"
+                               @error('start_time') aria-invalid="true" aria-describedby="start_time-error" @enderror>
+                        @error('start_time') <p id="start_time-error" class="field-error">{{ $message }}</p> @enderror
+                    </div>
+                    <div class="field">
+                        <label for="end_time">Ends <span class="text-rs-red" aria-hidden="true">*</span></label>
+                        <input id="end_time" name="end_time" type="datetime-local" required class="input"
+                               value="{{ old('end_time', now()->addDay()->setTime(12, 0)->format('Y-m-d\TH:i')) }}"
+                               @error('end_time') aria-invalid="true" aria-describedby="end_time-error" @enderror>
+                        @error('end_time') <p id="end_time-error" class="field-error">{{ $message }}</p> @enderror
+                    </div>
+                </div>
+                <div class="field">
+                    <label for="description">Briefing notes</label>
+                    <textarea id="description" name="description" rows="3" maxlength="500" class="input"
+                              placeholder="What to watch for, e.g. speeding towards the toll in the evening rush">{{ old('description') }}</textarea>
+                </div>
+            </fieldset>
+
+            <fieldset class="card grid gap-3 p-4">
+                <legend class="float-left mb-1 w-full font-display text-lg font-semibold">Where</legend>
+                <div class="field">
+                    <span class="label" id="map-label">Pin the location <span class="text-rs-red" aria-hidden="true">*</span></span>
+                    <p class="field-help" id="map-help">Tap the map, or use one of the suggested roads.</p>
+                    <div id="report-map" class="h-72 rounded-md border border-rs-line" role="application" aria-labelledby="map-label" aria-describedby="map-help"></div>
+                    <p id="location-status" class="mt-2 text-sm text-rs-muted" role="status" aria-live="polite"></p>
+                </div>
+                <div class="grid gap-3 sm:grid-cols-2">
+                    <div class="field">
+                        <label for="latitude">Latitude</label>
+                        <input id="latitude" name="latitude" type="number" step="0.0000001" class="input" value="{{ old('latitude') }}"
+                               @error('latitude') aria-invalid="true" aria-describedby="latitude-error" @enderror>
+                        @error('latitude') <p id="latitude-error" class="field-error">{{ $message }}</p> @enderror
+                    </div>
+                    <div class="field">
+                        <label for="longitude">Longitude</label>
+                        <input id="longitude" name="longitude" type="number" step="0.0000001" class="input" value="{{ old('longitude') }}">
+                    </div>
+                </div>
+            </fieldset>
+        </div>
+
+        <div class="grid content-start gap-3">
+            {{-- Hotspot data feeding the plan (DFD: Accident Hotspot Data, D3 to 5.0). --}}
+            <section class="card" aria-labelledby="spots-heading">
+                <div class="card-head">
+                    <h2 id="spots-heading">{{ $predicted->isNotEmpty() ? 'Highest predicted risk' : 'Most accidents, last 180 days' }}</h2>
+
+                </div>
+                @php($spots = $predicted->isNotEmpty() ? $predicted : $busiest)
+                @if ($busiestError && $spots->isEmpty())
+                    <x-db-error :message="$busiestError" />
+                @elseif ($spots->isEmpty())
+                    <p class="p-3 text-sm text-rs-muted">No verified accidents in the last 180 days to suggest from.</p>
+                @else
+                    <ul class="p-2">
+                        @foreach ($spots as $spot)
+                            <li>
+                                <button type="button" class="flex min-h-11 w-full items-center justify-between gap-3 rounded-md px-2 py-2 text-left hover:bg-rs-canvas"
+                                        data-spot data-lat="{{ $spot->lat }}" data-lng="{{ $spot->lng }}" data-label="{{ \Illuminate\Support\Str::before($spot->label, ',') }}">
+                                    <span class="min-w-0"><span class="block font-semibold">{{ $spot->label }}</span>
+                                        <span class="block text-sm text-rs-muted">
+                                            @isset($spot->accidents){{ $spot->accidents }} verified {{ \Illuminate\Support\Str::plural('accident', $spot->accidents) }}@else{{ $spot->risk_level }} risk, {{ round($spot->risk_score * 100) }}%@endisset
+                                        </span></span>
+                                    <span class="shrink-0 text-sm font-semibold text-rs-blue">Use</span>
+                                </button>
+                            </li>
+                        @endforeach
+                    </ul>
+                @endif
+            </section>
+
+            <fieldset class="card grid gap-3 p-4">
+                <legend class="float-left mb-1 w-full font-display text-lg font-semibold">Crew</legend>
+                @if ($officersError)
+                    <x-db-error :message="$officersError" class="m-0" />
+                @else
+                    <div class="field">
+                        <label for="leader">Team leader <span class="text-rs-red" aria-hidden="true">*</span></label>
+                        <select id="leader" name="leader" class="input" @error('leader') aria-invalid="true" aria-describedby="leader-error" @enderror
+                                @error('crew') aria-invalid="true" aria-describedby="leader-error" @enderror>
+                            @foreach ($officers as $id => $name)
+                                <option value="{{ $id }}" @selected(old('leader', auth()->id()) === $id)>{{ $name }}</option>
+                            @endforeach
+                        </select>
+                        @error('leader') <p id="leader-error" class="field-error">{{ $message }}</p> @enderror
+                        @error('crew') <p id="leader-error" class="field-error">{{ $message }}</p> @enderror
+                    </div>
+                    <div>
+                        <p class="text-sm font-semibold">Other officers</p>
+                        <ul class="mt-1 grid gap-1">
+                            @foreach ($officers as $id => $name)
+                                <li>
+                                    <label for="crew-{{ $id }}" class="flex min-h-11 items-center gap-2.5">
+                                        <input id="crew-{{ $id }}" type="checkbox" name="crew[]" value="{{ $id }}" class="size-5 accent-rs-navy"
+                                               @checked(in_array($id, old('crew', []), true))>
+                                        {{ $name }}
+                                    </label>
+                                </li>
+                            @endforeach
+                        </ul>
+                    </div>
+                @endif
+            </fieldset>
+
+            <button type="submit" class="btn btn-primary w-full"><x-lucide-calendar-plus aria-hidden="true" /><span data-label>Plan this activity</span></button>
+        </div>
+    </form>
+</x-layouts.portal>
```

### EnforcementHubTest.php

[web/tests/Feature/EnforcementHubTest.php](web/tests/Feature/EnforcementHubTest.php)

[Lines 1–35](web/tests/Feature/EnforcementHubTest.php#L1-L35)

```diff
+<?php
+
+namespace Tests\Feature;
+
+use App\Services\HubApiService;
+use Illuminate\Http\Request;
+use Illuminate\Support\Facades\Http;
+use Tests\TestCase;
+
+class EnforcementHubTest extends TestCase
+{
+    // RoadSafe v2 — Verify both formats using fake HTTP and different actor and crew IDs.
+    public function test_crew_action_separates_actor_and_target_in_both_modes(): void
+    {
+        config(['services.roadsafe_hub.url' => 'https://hub.test', 'services.roadsafe_hub.key' => 'fake']);
+        Http::preventStrayRequests();
+        Http::fake(['hub.test/*' => Http::response(['ok' => true, 'returned' => 'removed'])]);
+        $request = Request::create('/', 'DELETE', ['actor_id' => 'forged']);
+        $request->setUserResolver(fn () => new class {
+            public string $user_id = 'TEST_A';
+            public string $account_status = 'Active';
+            public function roleKey(): string { return 'police'; }
+        });
+        $payload = ['activity_id' => 'ENF0010', 'officer_id' => 'TEST_B'];
+        foreach ([false, true] as $enabled) {
+            config(['enforcement.procedure_contract' => $enabled]);
+            app(HubApiService::class)->enforcementAction($request, 'remove_enforcement_crew', $payload);
+        }
+        Http::assertSentInOrder([
+            fn ($r) => $r->url() === 'https://hub.test/api/pg/action/remove_enforcement_crew'
+                && $r->method() === 'POST' && $r->data() === $payload,
+            fn ($r) => $r->data() === ($payload + ['actor_id' => 'TEST_A']),
+        ]);
+    }
+}
```

## PostgreSQL

The [original scripts](https://github.com/njbnzm/roadsafe-melaka/tree/main/database/enforcement_pgsql) already provided six tables with constraints and four explicit indexes (01), sample rows (02) and a reporting function fn_enforcement_summary (03). Despite the filename 03_procedures.sql, that function returns a report. The eight write procedures are additions. Leave 01–03 alone on the existing VM. Rerunning 01 drops tables.

All paths below are in [database/enforcement_pgsql](database/enforcement_pgsql). No new schema, owner transfer or separate role hierarchy is needed. The existing API account receives grants on the new objects. Its existing table rights still allow direct writes, so procedure use depends on the updated Hub.

| File | What it adds and why |
|---|---|
| check_triggers.sql | Read-only inventory of existing user triggers before and after installation |
| install.sql, 04_preflight.sql | Check the existing database and run 04–07 together once |
| 05_audit.sql | enforcement_audit_log, trigger function and six row triggers for INSERT, UPDATE and DELETE, including direct SQL. The login is recorded even when the application actor is missing |
| 06_writes.sql | seq_enforcement_id, ID and actor helpers, eight procedures covering the existing actions. Crew removal performs DELETE. There is no generic delete endpoint for every table |
| 07_views.sql | vw_enforcement_summary, vw_violation_details and vw_violation_statistics for reusable reporting |
| 08_demo.sql, 09_manual_audit.sql | Rollback demonstration and read-only review of committed events, seven-day totals, triggers and signatures |
| 10_status_times.sql, 11_status_demo.sql | Six-argument status overload handles times and stale updates. The original v2 three-argument signature remains. Script 11 tests the upgrade |
| 12_hub_crew.sql | Replaces both crew procedures to demote a previous leader, promote the earliest remaining assignment on removal and protect the final officer |
| backup.sh, roadsafe-enforcement.service and .timer | PostgreSQL dumps at midnight Malaysia time only. Keep seven successful daily dumps. Manual dumps are separate |
| recover.sh | Verify checksum and restore to a separate recovery database without overwriting the source |

All files below are additions to the original scripts 01–03. Expand only the file you need.

<details><summary>🟩 04_preflight.sql</summary>

[Open source](database/enforcement_pgsql/04_preflight.sql)

```diff
+-- No additional schema, role or ownership change. Run through install.sql.
+SET LOCAL search_path = pg_catalog,pg_temp;
+DO $$
+BEGIN
+ IF to_regnamespace('enf') IS NOT NULL OR to_regclass('public.enforcement_audit_log') IS NOT NULL THEN
+  RAISE EXCEPTION 'Existing installation detected. Stop and review before migrating.';
+ END IF;
+ IF to_regrole('roadsafe_najib') IS NULL THEN RAISE EXCEPTION 'Existing API login roadsafe_najib is required'; END IF;
+ IF NOT has_schema_privilege('roadsafe_najib','public','USAGE') THEN RAISE EXCEPTION 'API login lacks public schema usage'; END IF;
+END $$;
```

</details>

<details><summary>🟩 05_audit.sql</summary>

[Open source](database/enforcement_pgsql/05_audit.sql)

```diff
+CREATE TABLE public.enforcement_audit_log (
+ audit_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
+ recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
+ db_login name NOT NULL DEFAULT session_user,
+ actor text, client_ip inet DEFAULT inet_client_addr(),
+ transaction_id bigint DEFAULT txid_current(),
+ relation_name text NOT NULL, operation text NOT NULL,
+ before_row jsonb, after_row jsonb
+);
+CREATE INDEX idx_enforcement_audit_time ON public.enforcement_audit_log(recorded_at);
+-- Only the audit trigger writes with its owner’s rights so existing writers need no audit-table access.
+CREATE FUNCTION public.fn_audit_enforcement_change() RETURNS trigger
+LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ INSERT INTO public.enforcement_audit_log(actor,relation_name,operation,before_row,after_row)
+ VALUES (nullif(current_setting('roadsafe.actor',true),''),TG_TABLE_NAME,TG_OP,
+         to_jsonb(OLD),to_jsonb(NEW));
+ RETURN NULL;
+END $$;
+REVOKE EXECUTE ON FUNCTION public.fn_audit_enforcement_change() FROM PUBLIC;
+DO $$
+DECLARE t text;
+BEGIN
+ FOREACH t IN ARRAY ARRAY['violation_type','enforcement_activity','enforcement_assignment',
+ 'traffic_violation','violation_evidence','enforcement_outcome'] LOOP
+ EXECUTE format('CREATE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON public.%I
+ FOR EACH ROW EXECUTE FUNCTION public.fn_audit_enforcement_change()', 'trg_audit_'||t,t);
+ END LOOP;
+END $$;
```

</details>

<details><summary>🟩 06_writes.sql</summary>

[Open source](database/enforcement_pgsql/06_writes.sql)

```diff
+-- Shared sequence preserves prefixes and never truncates longer numbers.
+CREATE SEQUENCE public.seq_enforcement_id MAXVALUE 99999999999999999;
+SELECT setval('public.seq_enforcement_id', greatest(1,coalesce(max(substring(id from 4)::bigint),0)+1),false)
+FROM (SELECT activity_id id FROM public.enforcement_activity
+ UNION ALL SELECT violation_id FROM public.traffic_violation
+ UNION ALL SELECT violation_evidence_id FROM public.violation_evidence
+ UNION ALL SELECT outcome_id FROM public.enforcement_outcome) s
+WHERE id ~ '^(ENF|VIO|VEV|OUT)[0-9]+$';
+CREATE FUNCTION public.fn_generate_enforcement_id(prefix text) RETURNS text LANGUAGE sql AS $$
+ SELECT prefix||lpad(n,greatest(4,length(n)),'0') FROM
+ (SELECT nextval('public.seq_enforcement_id')::text n) x
+$$;
+CREATE FUNCTION public.fn_set_enforcement_actor(id text) RETURNS void LANGUAGE plpgsql AS $$
+BEGIN
+ IF nullif(btrim(id),'') IS NULL OR length(id)>20 THEN RAISE EXCEPTION 'Invalid officer'; END IF;
+ PERFORM set_config('roadsafe.actor',id,true);
+END $$;
+
+CREATE PROCEDURE public.sp_plan_enforcement_activity(officer text, title text, kind text, starts timestamp, ends timestamp, lat numeric, lon numeric, notes text, crew text[], OUT id text)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ IF coalesce(cardinality(crew),0)=0 OR EXISTS(SELECT FROM unnest(crew) x WHERE nullif(trim(x),'') IS NULL) THEN RAISE EXCEPTION 'Crew required'; END IF;
+ id := public.fn_generate_enforcement_id('ENF');
+ INSERT INTO public.enforcement_activity(activity_id,activity_name,activity_type,start_time,end_time,latitude,longitude,description,status,assigned_by_traffic_police_id)
+ VALUES(id,title,kind,starts,ends,lat,lon,notes,'Planned',officer);
+ INSERT INTO public.enforcement_assignment(traffic_police_id,activity_id,assigned_date,role)
+ SELECT member,id,localtimestamp,CASE WHEN pos=1 THEN 'Team leader' ELSE 'Officer' END
+ FROM unnest(crew) WITH ORDINALITY AS c(member,pos);
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+
+CREATE PROCEDURE public.sp_update_enforcement_activity_status(officer text, patrol text, new_status text)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ UPDATE public.enforcement_activity SET status=new_status
+ WHERE activity_id=patrol AND ((status='Planned' AND new_status IN ('Ongoing','Cancelled'))
+ OR (status='Ongoing' AND new_status IN ('Completed','Cancelled')));
+ IF NOT FOUND THEN RAISE EXCEPTION 'Unknown patrol or invalid transition'; END IF;
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+
+CREATE PROCEDURE public.sp_add_enforcement_crew(officer text, patrol text, member text, crew_role text)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ PERFORM FROM public.enforcement_activity WHERE activity_id=patrol FOR UPDATE;
+ IF NOT FOUND OR crew_role NOT IN ('Officer','Team leader') OR nullif(trim(member),'') IS NULL THEN RAISE EXCEPTION 'Invalid assignment'; END IF;
+ IF crew_role='Team leader' AND EXISTS(SELECT FROM public.enforcement_assignment WHERE activity_id=patrol AND role='Team leader') THEN RAISE EXCEPTION 'Leader already assigned'; END IF;
+ INSERT INTO public.enforcement_assignment(traffic_police_id,activity_id,assigned_date,role) VALUES(member,patrol,localtimestamp,crew_role);
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+
+CREATE PROCEDURE public.sp_remove_enforcement_crew(officer text, patrol text, member text)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ DELETE FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member AND role='Officer';
+ IF NOT FOUND THEN RAISE EXCEPTION 'Missing officer or protected leader'; END IF;
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+
+CREATE PROCEDURE public.sp_record_patrol_violation(officer text, source_id text, kind text, person text, happened timestamp, notes text, OUT id text)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ IF nullif(trim(source_id),'') IS NULL OR nullif(trim(person),'') IS NULL THEN RAISE EXCEPTION 'Missing source or person'; END IF;
+ id := public.fn_generate_enforcement_id('VIO');
+ INSERT INTO public.traffic_violation(violation_id,case_id,violation_type_id,identity_id,activity_id,violation_date,description)
+ VALUES(id,NULL,kind,person,source_id,happened,notes);
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+
+CREATE PROCEDURE public.sp_record_case_violation(officer text, source_id text, kind text, person text, happened timestamp, notes text, OUT id text)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ IF nullif(trim(source_id),'') IS NULL OR nullif(trim(person),'') IS NULL THEN RAISE EXCEPTION 'Missing source or person'; END IF;
+ id := public.fn_generate_enforcement_id('VIO');
+ INSERT INTO public.traffic_violation(violation_id,case_id,violation_type_id,identity_id,activity_id,violation_date,description)
+ VALUES(id,source_id,kind,person,NULL,happened,notes);
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+
+CREATE PROCEDURE public.sp_record_violation_evidence(officer text, violation text, notes text, path text, kind text, uploaded timestamp, OUT id text)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ id := public.fn_generate_enforcement_id('VEV');
+ INSERT INTO public.violation_evidence(violation_evidence_id,violation_id,description,file_path,evidence_type,uploaded_at)
+ VALUES(id,violation,notes,path,kind,uploaded);
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+
+CREATE PROCEDURE public.sp_record_enforcement_outcome(officer text, violation text, kind text, recorded timestamp, notes text, OUT id text)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ IF kind NOT IN ('Summons issued','Warning','Vehicle impounded','Referred to court') THEN RAISE EXCEPTION 'Invalid outcome'; END IF;
+ id := public.fn_generate_enforcement_id('OUT');
+ INSERT INTO public.enforcement_outcome(outcome_id,outcome_type,outcome_date,outcome_status,description,recorded_by_traffic_police_id,violation_id)
+ VALUES(id,kind,recorded,'Pending',notes,officer,violation);
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+
+GRANT USAGE ON SEQUENCE public.seq_enforcement_id TO roadsafe_najib;
+GRANT EXECUTE ON FUNCTION public.fn_generate_enforcement_id(text) TO roadsafe_najib;
+GRANT EXECUTE ON FUNCTION public.fn_set_enforcement_actor(text) TO roadsafe_najib;
+GRANT EXECUTE ON PROCEDURE public.sp_plan_enforcement_activity(text, text, text, timestamp, timestamp, numeric, numeric, text, text[]) TO roadsafe_najib;
+GRANT EXECUTE ON PROCEDURE public.sp_update_enforcement_activity_status(text, text, text) TO roadsafe_najib;
+GRANT EXECUTE ON PROCEDURE public.sp_add_enforcement_crew(text, text, text, text) TO roadsafe_najib;
+GRANT EXECUTE ON PROCEDURE public.sp_remove_enforcement_crew(text, text, text) TO roadsafe_najib;
+GRANT EXECUTE ON PROCEDURE public.sp_record_patrol_violation(text, text, text, text, timestamp, text) TO roadsafe_najib;
+GRANT EXECUTE ON PROCEDURE public.sp_record_case_violation(text, text, text, text, timestamp, text) TO roadsafe_najib;
+GRANT EXECUTE ON PROCEDURE public.sp_record_violation_evidence(text, text, text, text, text, timestamp) TO roadsafe_najib;
+GRANT EXECUTE ON PROCEDURE public.sp_record_enforcement_outcome(text, text, text, timestamp, text) TO roadsafe_najib;
```

</details>

<details><summary>🟩 07_views.sql</summary>

[Open source](database/enforcement_pgsql/07_views.sql)

```diff
+CREATE VIEW public.vw_enforcement_summary AS
+ SELECT a.activity_id,a.activity_name,a.start_time,a.status,
+ (SELECT count(*) FROM public.enforcement_assignment e WHERE e.activity_id=a.activity_id) crew_count,
+ (SELECT count(*) FROM public.traffic_violation v WHERE v.activity_id=a.activity_id) violation_count
+ FROM public.enforcement_activity a;
+CREATE VIEW public.vw_violation_details AS
+ SELECT v.violation_id,v.violation_date,v.case_id,v.activity_id,t.violation_name,
+ (SELECT count(*) FROM public.violation_evidence e WHERE e.violation_id=v.violation_id) evidence_count,
+ (SELECT o.outcome_type FROM public.enforcement_outcome o WHERE o.violation_id=v.violation_id
+ ORDER BY o.outcome_date DESC,o.outcome_id DESC LIMIT 1) latest_outcome
+ FROM public.traffic_violation v JOIN public.violation_type t USING(violation_type_id);
+CREATE VIEW public.vw_violation_statistics AS
+ SELECT violation_name,count(*) AS total FROM public.vw_violation_details GROUP BY violation_name;
+GRANT SELECT ON public.vw_enforcement_summary, public.vw_violation_details, public.vw_violation_statistics TO roadsafe_najib;
```

</details>

<details><summary>🟩 08_demo.sql</summary>

[Open source](database/enforcement_pgsql/08_demo.sql)

```diff
+\set ON_ERROR_STOP on
+BEGIN;
+DO $$
+DECLARE a text;
+BEGIN
+ CALL public.sp_plan_enforcement_activity('DEMO_A','Demo','Patrol',localtimestamp,NULL,2.2,102.2,NULL,ARRAY['DEMO_A'],a);
+ CALL public.sp_add_enforcement_crew('DEMO_A',a,'DEMO_B','Officer');
+ CALL public.sp_remove_enforcement_crew('DEMO_A',a,'DEMO_B');
+ BEGIN
+  CALL public.sp_remove_enforcement_crew('DEMO_A',a,'DEMO_A');
+  RAISE EXCEPTION 'Unprotected leader' USING ERRCODE='23514';
+ EXCEPTION WHEN raise_exception OR SQLSTATE 'RS003' THEN RAISE NOTICE 'Leader protected';
+ END;
+ CALL public.sp_update_enforcement_activity_status('DEMO_A',a,'Ongoing');
+ PERFORM set_config('demo.patrol',a,true);
+END $$;
+SELECT set_config('demo.type',(SELECT violation_type_id FROM public.violation_type LIMIT 1),true);
+DO $$
+DECLARE a text:=current_setting('demo.patrol'); typ text:=current_setting('demo.type');
+ v text; other_id text; attachment text; result_id text;
+BEGIN
+ CALL public.sp_record_patrol_violation('DEMO_A',a,typ,'DEMO_PERSON',localtimestamp,NULL,v);
+ CALL public.sp_record_case_violation('DEMO_A','DEMO_CASE',typ,'DEMO_PERSON',localtimestamp,NULL,other_id);
+ CALL public.sp_record_violation_evidence('DEMO_A',v,NULL,'demo/example.jpg','Photo',localtimestamp,attachment);
+ CALL public.sp_record_enforcement_outcome('DEMO_A',v,'Warning',localtimestamp,NULL,result_id);
+ IF NOT EXISTS(SELECT FROM public.vw_violation_details WHERE violation_id=v AND evidence_count=1 AND latest_outcome='Warning')
+ OR NOT EXISTS(SELECT FROM public.vw_enforcement_summary WHERE activity_id=a AND crew_count=1 AND violation_count=1 AND status='Ongoing')
+ THEN RAISE EXCEPTION 'Unexpected view results'; END IF;
+END $$;
+SELECT operation,relation_name,actor,before_row->>'status' AS old_status,after_row->>'status' AS new_status
+ FROM public.enforcement_audit_log WHERE transaction_id=txid_current() ORDER BY audit_id;
+DO $$ BEGIN
+ IF (SELECT count(*) FROM public.enforcement_audit_log WHERE transaction_id=txid_current() AND actor='DEMO_A')<>9
+ THEN RAISE EXCEPTION 'Expected nine audit entries'; END IF;
+END $$;
+ROLLBACK;
```

</details>

<details><summary>🟩 09_manual_audit.sql</summary>

[Open source](database/enforcement_pgsql/09_manual_audit.sql)

```diff
+BEGIN READ ONLY;
+SELECT audit_id,recorded_at,db_login,actor,relation_name,operation,
+ before_row->>'status' AS old_status,after_row->>'status' AS new_status
+FROM public.enforcement_audit_log ORDER BY audit_id DESC LIMIT 50;
+SELECT relation_name,operation,count(*) AS changes,
+ count(*) FILTER(WHERE actor IS NULL) AS unattributed
+FROM public.enforcement_audit_log WHERE recorded_at >= now()-interval '7 days'
+GROUP BY relation_name,operation ORDER BY 1,2;
+SELECT tgrelid::regclass,tgname,tgenabled FROM pg_trigger WHERE tgfoid=to_regprocedure('public.fn_audit_enforcement_change()') AND NOT tgisinternal;
+SELECT proname AS procedure_name, pg_get_function_identity_arguments(oid) AS arguments
+FROM pg_proc WHERE pronamespace='public'::regnamespace AND prokind='p'
+ AND proname IN ('sp_plan_enforcement_activity', 'sp_update_enforcement_activity_status', 'sp_add_enforcement_crew', 'sp_remove_enforcement_crew', 'sp_record_patrol_violation', 'sp_record_case_violation', 'sp_record_violation_evidence', 'sp_record_enforcement_outcome') ORDER BY 1,2;
+COMMIT;
```

</details>

<details><summary>🟩 10_status_times.sql</summary>

[Open source](database/enforcement_pgsql/10_status_times.sql)

```diff
+-- Apply once after install.sql using the same administrator.
+-- Preserve the original three-argument version for the existing demo.
+\set ON_ERROR_STOP on
+BEGIN;
+DO $$ BEGIN
+ IF current_database() <> 'roadsafe_enforcement' THEN RAISE EXCEPTION 'Wrong database'; END IF;
+END $$;
+-- RoadSafe v2 — Check the expected status and update both times in one write. Keep the original signature.
+CREATE PROCEDURE public.sp_update_enforcement_activity_status(
+ officer text, patrol text, new_status text, expected_status text,
+ starts timestamp, ends timestamp
+)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ UPDATE public.enforcement_activity
+ SET status=new_status,start_time=starts,end_time=ends
+ WHERE activity_id=patrol AND status=expected_status
+ AND ((status='Planned' AND new_status IN ('Ongoing','Cancelled'))
+   OR (status='Ongoing' AND new_status IN ('Completed','Cancelled')));
+ IF NOT FOUND THEN RAISE EXCEPTION 'Missing patrol, stale status or invalid transition'; END IF;
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+GRANT EXECUTE ON PROCEDURE public.sp_update_enforcement_activity_status(text, text, text, text, timestamp, timestamp) TO roadsafe_najib;
+COMMIT;
```

</details>

<details><summary>🟩 11_status_demo.sql</summary>

[Open source](database/enforcement_pgsql/11_status_demo.sql)

```diff
+\set ON_ERROR_STOP on
+-- RoadSafe v2 — Simulate two competing updates and roll back the synthetic patrol after checking the times.
+BEGIN;
+DO $$
+DECLARE a text;
+BEGIN
+ CALL public.sp_plan_enforcement_activity('TEST_A','Time demo','Patrol','2026-01-01 12:00','2026-01-01 15:00',NULL,NULL,NULL,ARRAY['TEST_A'],a);
+ CALL public.sp_update_enforcement_activity_status('TEST_A',a,'Ongoing','Planned','2026-01-01 11:30','2026-01-01 15:00');
+ BEGIN
+  CALL public.sp_update_enforcement_activity_status('TEST_A',a,'Completed','Planned','2026-01-01 11:30','2026-01-01 14:00');
+  RAISE EXCEPTION 'Stale update accepted' USING ERRCODE='23514';
+ EXCEPTION WHEN raise_exception THEN RAISE NOTICE 'Stale update blocked'; END;
+ CALL public.sp_update_enforcement_activity_status('TEST_A',a,'Completed','Ongoing','2026-01-01 11:30','2026-01-01 14:00');
+ PERFORM set_config('demo.id',a,true);
+END $$;
+DO $$ BEGIN
+ IF NOT EXISTS(SELECT FROM public.enforcement_activity WHERE activity_id=current_setting('demo.id')
+ AND status='Completed' AND start_time='2026-01-01 11:30' AND end_time='2026-01-01 14:00')
+ THEN RAISE EXCEPTION 'Unexpected patrol times'; END IF;
+END $$;
+ROLLBACK;
```

</details>

<details><summary>🟩 12_hub_crew.sql</summary>

[Open source](database/enforcement_pgsql/12_hub_crew.sql)

```diff
+-- Run after 10_status_times.sql. Keep the Hub's existing leader handover rules.
+\set ON_ERROR_STOP on
+BEGIN;
+SET LOCAL lock_timeout='5s';
+DO $$ BEGIN
+ IF current_database() <> 'roadsafe_enforcement' OR
+    to_regprocedure('public.sp_update_enforcement_activity_status(text,text,text,text,timestamp,timestamp)') IS NULL
+ THEN RAISE EXCEPTION 'Check the database and apply script 10 first'; END IF;
+END $$;
+CREATE OR REPLACE PROCEDURE public.sp_add_enforcement_crew(officer text, patrol text, member text, crew_role text)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ PERFORM FROM public.enforcement_activity WHERE activity_id=patrol FOR UPDATE;
+ IF NOT FOUND OR EXISTS(SELECT FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member)
+ THEN RAISE EXCEPTION 'Missing activity or duplicate officer' USING ERRCODE='RS001'; END IF;
+ IF crew_role IS NULL OR crew_role NOT IN ('Officer','Team leader') OR nullif(trim(member),'') IS NULL
+ THEN RAISE EXCEPTION 'Invalid assignment'; END IF;
+ IF crew_role='Team leader' THEN
+  UPDATE public.enforcement_assignment SET role='Officer' WHERE activity_id=patrol AND role='Team leader';
+ END IF;
+ INSERT INTO public.enforcement_assignment(traffic_police_id,activity_id,assigned_date,role)
+ VALUES(member,patrol,localtimestamp,crew_role);
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+
+CREATE OR REPLACE PROCEDURE public.sp_remove_enforcement_crew(officer text, patrol text, member text)
+LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+DECLARE old_role text; replacement text;
+BEGIN
+ PERFORM public.fn_set_enforcement_actor(officer);
+ PERFORM FROM public.enforcement_activity WHERE activity_id=patrol FOR UPDATE;
+ SELECT role INTO old_role FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member;
+ IF NOT FOUND THEN RAISE EXCEPTION 'Missing officer' USING ERRCODE='RS002'; END IF;
+ SELECT traffic_police_id INTO replacement FROM public.enforcement_assignment
+ WHERE activity_id=patrol AND traffic_police_id<>member ORDER BY assigned_date,traffic_police_id LIMIT 1;
+ IF NOT FOUND THEN RAISE EXCEPTION 'Last officer' USING ERRCODE='RS003'; END IF;
+ DELETE FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member;
+ IF old_role='Team leader' THEN
+  UPDATE public.enforcement_assignment SET role='Team leader' WHERE activity_id=patrol AND traffic_police_id=replacement;
+ END IF;
+ PERFORM set_config('roadsafe.actor','',true);
+END $$;
+COMMIT;
```

</details>

<details><summary>🟩 backup.sh</summary>

[Open source](database/enforcement_pgsql/backup.sh)

```diff
+#!/bin/bash
+set -euo pipefail
+umask 077
+root=${BACKUP_DIR:-/var/backups/roadsafe/enforcement}
+mode=${1:-manual}
+case "$mode" in manual|daily) ;; *) exit 2;; esac
+mkdir -p "$root/$mode"
+cd "$root/$mode"
+exec 9>.lock
+flock -n 9 || exit 1
+name="roadsafe_$(date -u +%Y%m%dT%H%M%S%NZ).dump"
+tmp=$(mktemp .partial.XXXXXXXX)
+trap 'rm -f -- "$tmp"' EXIT
+pg_dump -w -Fc -d roadsafe_enforcement -f "$tmp"
+pg_restore --list "$tmp" >/dev/null
+pg_restore --file=/dev/null "$tmp"
+mv "$tmp" "$name"
+sha256sum "$name" > "$name.sha256"
+echo "Verified archive $PWD/$name"
+if [[ $mode != manual ]]; then
+ keep=7
+ mapfile -t files < <(find . -maxdepth 1 -name 'roadsafe_*.dump.sha256' -type f | LC_ALL=C sort -r)
+ for hash in "${files[@]:keep}"; do
+   rm -- "${hash%.sha256}" "$hash"
+ done
+fi
```

</details>

<details><summary>🟩 check_triggers.sql</summary>

[Open source](database/enforcement_pgsql/check_triggers.sql)

```diff
+-- Read-only. Run before and after installation on roadsafe_enforcement.
+SELECT c.relname AS table_name, t.tgname AS trigger_name,
+       CASE t.tgenabled WHEN 'O' THEN 'enabled' WHEN 'D' THEN 'disabled'
+            WHEN 'R' THEN 'replica only' WHEN 'A' THEN 'always' END AS state,
+       pg_get_triggerdef(t.oid) AS definition
+FROM pg_trigger t
+JOIN pg_class c ON c.oid = t.tgrelid
+WHERE c.relnamespace = 'public'::regnamespace
+  AND c.relname IN ('violation_type','enforcement_activity','enforcement_assignment',
+                    'traffic_violation','violation_evidence','enforcement_outcome')
+  AND NOT t.tgisinternal
+ORDER BY 1,2;
```

</details>

<details><summary>🟩 install.sql</summary>

[Open source](database/enforcement_pgsql/install.sql)

```diff
+\set ON_ERROR_STOP on
+BEGIN;
+SET LOCAL lock_timeout = '5s';
+DO $$ BEGIN
+ IF current_database() <> 'roadsafe_enforcement' THEN RAISE EXCEPTION 'Wrong database'; END IF;
+END $$;
+\ir 04_preflight.sql
+\ir 05_audit.sql
+\ir 06_writes.sql
+\ir 07_views.sql
+COMMIT;
```

</details>

<details><summary>🟩 recover.sh</summary>

[Open source](database/enforcement_pgsql/recover.sh)

```diff
+#!/bin/bash
+set -euo pipefail
+file=$(realpath -e "${1:?Pass a trusted .dump path}")
+cd "$(dirname "$file")"
+name=$(basename "$file")
+[[ $name =~ ^roadsafe_[0-9]+T[0-9]+Z[.]dump$ ]] || exit 2
+expected=$(sha256sum "$name")
+[[ $expected == "$(cat "$name.sha256")" ]] || { echo 'Checksum mismatch' >&2; exit 1; }
+target="roadsafe_recovery_$(date -u +%Y%m%d_%H%M%S)_$$"
+createdb -w -T template0 "$target"
+echo "Recovery target $target"
+pg_restore -w --exit-on-error --single-transaction -d "$target" "$name"
+psql -X -w -v ON_ERROR_STOP=1 -d "$target" <<'SQL'
+SELECT current_database(),(SELECT count(*) FROM public.enforcement_activity) patrols,
+ (SELECT count(*) FROM public.traffic_violation) violations,
+ (SELECT count(*) FROM public.enforcement_assignment) crew,
+ (SELECT count(*) FROM public.violation_evidence) evidence,
+ (SELECT count(*) FROM public.enforcement_outcome) outcomes,
+ (SELECT count(*) FROM public.violation_type) types;
+SELECT count(*) AS procedures FROM pg_proc WHERE pronamespace='public'::regnamespace AND prokind='p'
+ AND proname IN ('sp_plan_enforcement_activity', 'sp_update_enforcement_activity_status', 'sp_add_enforcement_crew', 'sp_remove_enforcement_crew', 'sp_record_patrol_violation', 'sp_record_case_violation', 'sp_record_violation_evidence', 'sp_record_enforcement_outcome');
+SELECT count(*) AS audit_triggers FROM pg_trigger WHERE tgfoid=to_regprocedure('public.fn_audit_enforcement_change()') AND NOT tgisinternal;
+SQL
```

</details>

<details><summary>🟩 roadsafe-enforcement.service</summary>

[Open source](database/enforcement_pgsql/roadsafe-enforcement.service)

```diff
+[Unit]
+Description=RoadSafe enforcement PostgreSQL backup
+After=postgresql.service
+[Service]
+Type=oneshot
+User=postgres
+UMask=0077
+ExecStart=/opt/roadsafe/backup.sh daily
```

</details>

<details><summary>🟩 roadsafe-enforcement.timer</summary>

[Open source](database/enforcement_pgsql/roadsafe-enforcement.timer)

```diff
+[Unit]
+Description=Daily RoadSafe backup at 00:00 Malaysia time
+[Timer]
+OnCalendar=*-*-* 00:00:00 Asia/Kuala_Lumpur
+Persistent=false
+AccuracySec=1s
+[Install]
+WantedBy=timers.target
```

</details>
