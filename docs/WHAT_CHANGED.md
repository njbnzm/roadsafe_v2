# Original RoadSafe sources compared with v2

[🟥 🟩 See every Hub change in main.py, queries.py and enforcement_api.py](../hub/CHANGES.md)

[Start-to-finish installation](../README.md) · [Changes inside v2 since its first upload](https://github.com/njbnzm/roadsafe_v2/compare/dd2bf2e...df0b763)

The comparison below starts earlier than the GitHub history of this repository. It uses the original PostgreSQL scripts, the outer unzipped Drive web project and the WS2 Live Query Kit (2) upload. The target is the application code at [df0b763](https://github.com/njbnzm/roadsafe_v2/tree/df0b763). This describes source files. Verify what is actually installed using the walkthrough.

## PostgreSQL on Ubuntu

The [original scripts](https://github.com/njbnzm/roadsafe-melaka/tree/main/database/enforcement_pgsql) already provided six tables with constraints and four explicit indexes (01), sample rows (02) and a reporting function fn_enforcement_summary (03). Despite the filename 03_procedures.sql, that function returns a report. The eight write procedures are additions. Leave 01–03 alone on the existing VM. Rerunning 01 drops tables.

All paths below are in [database/enforcement_pgsql](../database/enforcement_pgsql). No new schema, owner transfer or separate role hierarchy is needed. The existing API account receives grants on the new objects. Its existing table rights still allow direct writes, so procedure use depends on the updated Hub.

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

## Hub on Windows

Original files came from ws2-kit/host-api inside the uploaded kit. The original queries.py pg action block issued direct SQL. The updated flow is Laravel → Hub → CALL → procedure → trigger. The Laravel website sends an HTTP action, and the Python backend executes CALL using the PostgreSQL connection.

| File | Difference |
|---|---|
| [hub/prepare.py](../hub/prepare.py) | New offline generator checks both original source versions and creates a separate output folder. See step 9 for local diffs |
| host-api/queries.py | Generated copy replaces the eight pg write definitions. Existing reads, pg2 and mssql stay in place |
| host-api/main.py | Generated handler binds DB5 parameters, handles procedure results and maps database errors |
| [host-api/enforcement_api.py](../hub/enforcement_api.py) | New adapter supplies CALL statements and actor handling. The signed-in officer can differ from the officer being assigned |

| Existing HTTP action | PostgreSQL procedure |
|---|---|
| plan_enforcement_activity | sp_plan_enforcement_activity |
| update_enforcement_activity_status | sp_update_enforcement_activity_status |
| add_enforcement_crew | sp_add_enforcement_crew |
| remove_enforcement_crew | sp_remove_enforcement_crew |
| record_patrol_violation | sp_record_patrol_violation |
| record_case_violation | sp_record_case_violation |
| record_violation_evidence | sp_record_violation_evidence |
| record_enforcement_outcome | sp_record_enforcement_outcome |

The private .env supplies connection settings. Keep the original kit, environment, gateway and API key checks. The repository omits secrets and dependencies.

## Laravel on the website computer

| Relative path | Change |
|---|---|
| app/Services/HubApiService.php | Checks active police identity and prepares the eight enforcement actions |
| config/enforcement.php | New setting, off by default |
| app/Http/Controllers/Police/PatrolController.php | Routes four actions through the checked method |
| app/Http/Controllers/Police/ViolationController.php | Routes four actions, fixes NextId import, removes unused direct insert and supports database evidence IDs |
| app/Http/Controllers/Police/DashboardController.php | Converts Hub result rows into objects for Blade and distinguishes failure from zero patrols |
| resources/views/police/patrols/create.blade.php | Original planning form recovered from njbnzm/roadsafe-melaka. Keep your version if already present and compatible |
| app/Support/Backups.php | Skips direct JSON recovery of enforcement and reports it as unchanged |
| resources/views/it/backups.blade.php | Explains the exception before restore |
| tests/Feature/EnforcementHubTest.php | Simulates Hub transport for both formats |

The original website already recorded selected actions via Audit::log in MySQL AUDIT_LOG. The IT page keeps reading that history. The PostgreSQL triggers add independent row history. [See how to check both](AUDIT_TRAIL.md).

The new request format sends the acting officer and uses the database-generated evidence ID with a UUID-based filename. Switch the flag and Hub together. Person and vehicle operations in the separate Cases database remain separate transactions. The existing Laravel JSON scheduler remains independent. DB5 recovery now uses PostgreSQL archives.

The only paths supplied under web are the nine above. Six matched the Drive snapshot. The config and feature test are new. The planning form was recovered separately. The nested app/app directory and zipped copy are outside the update. The checks directory is optional developer verification.

## Line-by-line changes to the six matched files

Minus lines show Drive and plus lines show v2, including comments. Line endings and trailing whitespace are normalized.

### [DashboardController.php](../web/app/Http/Controllers/Police/DashboardController.php)

```diff
--- Drive/web/app/Http/Controllers/Police/DashboardController.php
+++ df0b763/web/app/Http/Controllers/Police/DashboardController.php
@@ -54,14 +54,18 @@
         });

         try {
-    $patrolResponse = $hub->query('pg', 'dashboard_planned_patrols');
-
-    $patrols = collect($patrolResponse['rows'] ?? []);
-    $patrolsError = null;
-} catch (\Throwable $e) {
-    $patrols = collect();
-    $patrolsError = $e->getMessage();
-}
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

         $patrolCount = $patrols->count();
         $patrols = $patrols->take(4);
```

### [PatrolController.php](../web/app/Http/Controllers/Police/PatrolController.php)

```diff
--- Drive/web/app/Http/Controllers/Police/PatrolController.php
+++ df0b763/web/app/Http/Controllers/Police/PatrolController.php
@@ -154,7 +154,8 @@
                 ]);
             }

-            $result = $hub->postAction('pg', 'plan_enforcement_activity', [
+            // RoadSafe v2 — Keep the planner and leader separate. The first crew member leads the patrol.
+            $result = $hub->enforcementAction($request, 'plan_enforcement_activity', [
                 'activity_name' => $data['activity_type'].', '.$data['road'],
                 'activity_type' => $data['activity_type'],
                 'start_time' => Carbon::parse($data['start_time'])->toDateTimeString(),
@@ -265,7 +266,8 @@
         }

         try {
-            $result = $hub->postAction('pg', 'update_enforcement_activity_status', [
+            // RoadSafe v2 — Send the previous status and adjusted times so the Hub can reject stale updates.
+            $result = $hub->enforcementAction($request, 'update_enforcement_activity_status', [
                 'status' => $data['status'],
                 'start_time' => $startTime->toDateTimeString(),
                 'end_time' => $endTime->toDateTimeString(),
@@ -309,7 +311,8 @@
             ], 'crew');
         }

-        $result = $hub->postAction('pg', 'add_enforcement_crew', [
+        // RoadSafe v2 — officer_id is the new member. The signed-in officer performs the action.
+        $result = $hub->enforcementAction($request, 'add_enforcement_crew', [
             'officer_id' => $data['traffic_police_id'],
             'role' => $data['role'],
             'activity_id' => $activityId,
@@ -334,9 +337,10 @@
     return back()->with('success', "{$officer->full_name} joined the crew as {$data['role']}.");
 }

-    public function removeCrew(string $activityId, string $officerId, HubApiService $hub): RedirectResponse {
+    public function removeCrew(Request $request, string $activityId, string $officerId, HubApiService $hub): RedirectResponse {
     try {
-        $result = $hub->postAction('pg', 'remove_enforcement_crew', [
+        // RoadSafe v2 — The request identifies who removed the member named by the route.
+        $result = $hub->enforcementAction($request, 'remove_enforcement_crew', [
             'activity_id' => $activityId,
             'officer_id' => $officerId,
         ]);
```

### [ViolationController.php](../web/app/Http/Controllers/Police/ViolationController.php)

```diff
--- Drive/web/app/Http/Controllers/Police/ViolationController.php
+++ df0b763/web/app/Http/Controllers/Police/ViolationController.php
@@ -6,6 +6,8 @@
 use App\Support\Audit;
 use App\Support\Databases;
 use App\Support\Identity;
+// RoadSafe v2 — Resolve the existing helper for person IDs in the separate case database.
+use App\Support\NextId;
 use App\Support\Offenders;
 use App\Support\People;
 use Illuminate\Http\RedirectResponse;
@@ -341,7 +343,8 @@
             return $id;
         });

-        $response = $hub->postAction('pg', 'record_patrol_violation', [
+        // RoadSafe v2 — Keep the case database person ID separate from the officer who records the offence.
+        $response = $hub->enforcementAction($request, 'record_patrol_violation', [
             'violation_type_id' => $data['violation_type_id'],
             'identity_id' => $identityId,
             'activity_id' => $activityId,
@@ -394,7 +397,8 @@
             ->value('full_name');

         try {
-            $result = $hub->postAction('pg', 'record_case_violation', [
+            // RoadSafe v2 — Use the checked Hub action for case violations. The unused direct insert helper was removed.
+            $result = $hub->enforcementAction($request, 'record_case_violation', [
                 'case_id' => $caseId,
                 'violation_type_id' => $data['violation_type_id'],
                 'identity_id' => $data['identity_id'],
@@ -437,23 +441,28 @@

     try {
         $hub = app(\App\Services\HubApiService::class);
-        $idResponse = $hub->query('pg', 'generate_violation_evidence_id');
-        $evidenceId = $idResponse['rows'][0]['violation_evidence_id'] ?? null;
-
-        if (! ($idResponse['ok'] ?? false) || ! is_string($evidenceId) || $evidenceId === '') {
-            throw new \RuntimeException('The hub did not return an evidence ID.');
+        $evidenceId = null;
+        // RoadSafe v2 — Only the legacy Hub reserves evidence IDs before upload.
+        if (! $hub->procedureContract()) {
+            $idResponse = $hub->query('pg', 'generate_violation_evidence_id');
+            $evidenceId = $idResponse['rows'][0]['violation_evidence_id'] ?? null;
+
+            if (! ($idResponse['ok'] ?? false) || ! is_string($evidenceId) || $evidenceId === '') {
+                throw new \RuntimeException('The hub did not return an evidence ID.');
+            }
         }

         $description = json_encode($data['description'] ?? null, JSON_THROW_ON_ERROR);
         $file = $request->file('file');
-        $filename = $evidenceId.'-'.Str::uuid().'.'.$file->extension();
+        $filename = ($evidenceId === null ? '' : $evidenceId.'-').Str::uuid().'.'.$file->extension();
         $path = $file->storeAs("violations/{$violationId}", $filename, 'local');

         if (! $path) {
             throw new \RuntimeException('The evidence file could not be stored.');
         }

-        $response = $hub->postAction('pg', 'record_violation_evidence', [
+        // RoadSafe v2 — The service omits the preallocated ID when PostgreSQL assigns it.
+        $response = $hub->enforcementAction($request, 'record_violation_evidence', [
             'violation_evidence_id' => $evidenceId,
             'violation_id' => $violationId,
             'description_json' => $description,
@@ -467,6 +476,14 @@
             throw new \RuntimeException('The hub did not confirm the evidence write.');
         }

+        // RoadSafe v2 — Show the actual ID returned by PostgreSQL. An uncertain reply must not erase the upload.
+        if ($hub->procedureContract()) {
+            $evidenceId = $response['returned'] ?? null;
+            if (! is_string($evidenceId) || trim($evidenceId) === '') {
+                throw new \RuntimeException('Missing evidence ID after upload.');
+            }
+        }
+
         if (empty($response['returned'])) {
             Storage::disk('local')->delete($path);

@@ -553,7 +570,8 @@
     try {
         $hub = app(\App\Services\HubApiService::class);

-        $response = $hub->postAction('pg', 'record_enforcement_outcome', [
+        // RoadSafe v2 — Bind the audit actor to the logged-in officer for outcomes too.
+        $response = $hub->enforcementAction($request, 'record_enforcement_outcome', [
             'outcome_type' => $data['outcome_type'],
             'outcome_status' => self::OUTCOME_STATUS_STORED,
             'outcome_date' => now()->toDateTimeString(),
@@ -617,25 +635,4 @@
 }

     private const RULE_MESSAGES = ['description.required' => 'Describe the offence: it is required when the offence is Others.'];
-
-    private function create($db, array $data): string
-    {
-        $id = $db->transaction(function ($db) use ($data) {
-            $id = NextId::for($db, 'traffic_violation', 'violation_id', 'VIO');
-            $db->table('traffic_violation')->insert([
-                'violation_id' => $id,
-                'case_id' => $data['case_id'],
-                'violation_type_id' => $data['violation_type_id'],
-                'identity_id' => $data['identity_id'],
-                'activity_id' => $data['activity_id'],
-                'violation_date' => Carbon::parse($data['violation_date']),
-                'description' => $data['description'] ?? null,
-            ]);
-
-            return $id;
-        });
-        Audit::log('Record violation', 'Traffic Enforcement', $id, $data['offender_name']);
-
-        return $id;
-    }
-}
+}
```

### [HubApiService.php](../web/app/Services/HubApiService.php)

```diff
--- Drive/web/app/Services/HubApiService.php
+++ df0b763/web/app/Services/HubApiService.php
@@ -1,6 +1,7 @@
 <?php
 namespace App\Services;

+use Illuminate\Http\Request;
 use Illuminate\Support\Facades\Http;

 class HubApiService
@@ -13,6 +14,30 @@
                 'Accept' => 'application/json',
             ])
             ->timeout(15);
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
     }

     public function health()
```

### [Backups.php](../web/app/Support/Backups.php)

```diff
--- Drive/web/app/Support/Backups.php
+++ df0b763/web/app/Support/Backups.php
@@ -14,7 +14,7 @@
  * File names look like roadsafe-20261124-000000-auto.json.
  *
  * This copies data only. Tables and procedures come from the SQL scripts in database/,
- * so after losing a whole server: run 01_schema.sql and 03_procedures.sql, then restore.
+ * use the VM dump for enforcement recovery, including its audit history and routines.
  */
 class Backups
 {
@@ -140,7 +140,7 @@
     }

     /**
-     * Replaces each database's records with the copy in the file. Each database is restored in its own
+     * Excludes enforcement. Replaces each other database's records with the copy in the file. Each database is restored in its own
      * transaction: if one fails, that database is left exactly as it was and the others still restore.
      *
      * @return array{restored: array<string,int>, failed: array<int,string>}
@@ -153,6 +153,12 @@

         foreach ($payload['databases'] ?? [] as $connection => $section) {
             if (! isset(self::TABLES[$connection])) {
+                continue;
+            }
+            // A JSON snapshot cannot recover the audit table, routines or ID sequence.
+            // RoadSafe v2 — Skip this section before opening a write connection. Other databases still restore.
+            if ($connection === 'enforcement') {
+                $failed[] = 'Traffic Enforcement (use the VM recovery script)';
                 continue;
             }
             $tables = array_values(array_diff(self::TABLES[$connection], self::KEEP_ON_RESTORE));
```

### [backups.blade.php](../web/resources/views/it/backups.blade.php)

```diff
--- Drive/web/resources/views/it/backups.blade.php
+++ df0b763/web/resources/views/it/backups.blade.php
@@ -38,7 +38,8 @@
                 <p class="mt-3 w-full rounded-md border border-rs-line bg-rs-canvas px-3 py-2 text-sm text-rs-muted">No backups yet. Run a backup first.</p>
             @else
                 <p class="mt-3 w-full rounded-md border border-[#f5d77a] bg-rs-amber-100 px-3 py-2 text-left text-sm text-rs-amber-ink">
-                    <strong>Replaces current records</strong> with the copy you choose. The audit trail is kept.</p>
+                    {{-- RoadSafe v2 — Warn IT before confirmation that PostgreSQL recovery is separate. --}}
+                    <strong>Replaces eligible records</strong> with the copy you choose. The audit trail is kept. Traffic Enforcement requires separate recovery on the Ubuntu VM.</p>
                 <form method="POST" action="{{ route('it.backups.restore') }}" id="restore-form" class="mt-4 grid w-full gap-3 text-left" data-submitting="Restoring...">
                     @csrf
                     <div class="field">
@@ -88,9 +89,9 @@
     @if ($files->isNotEmpty())
         <x-dialog id="restore-dialog" title="Restore this backup?">
             <div class="grid gap-3 p-4">
-                <p>Every record will be replaced with the copy you chose. Anything added since that backup will be lost. Run a fresh backup first if you may need today's data.</p>
+                <p>Traffic Enforcement stays unchanged. Records in the other selected databases will be replaced. Anything added since that backup will be lost. Run a fresh backup first if you may need today's data.</p>
                 <label for="restore-confirm" class="flex min-h-11 items-center gap-2.5 font-semibold">
-                    <input id="restore-confirm" type="checkbox" name="confirm" value="1" form="restore-form" class="size-5 accent-rs-red">I understand the current records will be replaced</label>
+                    <input id="restore-confirm" type="checkbox" name="confirm" value="1" form="restore-form" class="size-5 accent-rs-red">I understand eligible records will be replaced</label>
                 <div class="flex flex-wrap justify-end gap-3">
                     <button type="button" class="btn btn-outline" data-dialog-close autofocus>Keep current records</button>
                     <button type="submit" form="restore-form" class="btn btn-danger">Restore</button>
```
