# What changed in RoadSafe v2?
**Hub update** — See [the DB5 integration guide](../hub/README.md). Script 12 preserves the original team leader handover rules.


**Latest update** — 04_preflight.sql replaces 04_schema.sql. All new objects use public. Procedures use sp_, functions fn_, views vw_ and triggers trg_audit_. The Hub API action names stay unchanged. Scripts 05–11 and install.sql no longer depend on custom PostgreSQL roles. The procedure demos check business rules and audit history. The website and backup schedule are unchanged.

## Historical comparison

[GitHub comparison of the first two uploads](https://github.com/njbnzm/roadsafe_v2/compare/dd2bf2e...0f71e21)

The first upload had 13 files. The second edited the root README and added 14 files. It left all 12 original files inside database/enforcement_pgsql intact at that time. No existing SQL, timer or backup script needs to be reinstalled for the second upload. The timer still uses midnight in Malaysia. The following explanatory commit d91ae7c added comments and documentation only.

## Which files do I need?

| Files | What to do |
|---|---|
| database/enforcement_pgsql/install.sql and 04–07 | Base installation once on Ubuntu. Skip if already installed. |
| 08_demo.sql and 09_manual_audit.sql | Demonstrate and review the base installation. |
| backup.sh, recover.sh and both systemd files | Keep the original backup and recovery setup. |
| 10_status_times.sql | New optional upgrade for early starts, early finishes and stale status checks. Apply once after the base install when preparing Hub integration. |
| 11_status_demo.sql | Optional test of 10 on a test copy. It rolls back. |
| web/config/enforcement.php | New switch, disabled until the Hub is ready. |
| web/resources/views/police/patrols/create.blade.php | Recovered from roadsafe-melaka. Missing from the Drive snapshot. Keep an equivalent working page. |
| web/tests/Feature/EnforcementHubTest.php | Optional Laravel test with simulated HTTP. |
| checks/enforcement.php | Optional standalone test. Skip for installation. |
| docs/APPLICATION_CHANGES.md and docs/HUB_API_REQUIREMENTS.md | Instructions for the Laravel and Hub developers. |
| Six files below | Compare with the main Laravel project before merging. No changes to the nested app/app copy. |

## Exact changes to the six existing Laravel files

GitHub shows whole files in green because this repository originally contained no website. Below, minus lines are from the unzipped Drive copy. Plus lines are from commit 0f71e21. Trailing spaces are ignored. Search for **RoadSafe v2** in the current source for explanations beside the edits.

### [DashboardController.php](../web/app/Http/Controllers/Police/DashboardController.php)

```diff
--- Drive/web/app/Http/Controllers/Police/DashboardController.php
+++ 0f71e21/web/app/Http/Controllers/Police/DashboardController.php
@@ -55,12 +55,15 @@

         try {
-    $patrolResponse = $hub->query('pg', 'dashboard_planned_patrols');
-
-    $patrols = collect($patrolResponse['rows'] ?? []);
-    $patrolsError = null;
-} catch (\Throwable $e) {
-    $patrols = collect();
-    $patrolsError = $e->getMessage();
-}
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
```

### [PatrolController.php](../web/app/Http/Controllers/Police/PatrolController.php)

```diff
--- Drive/web/app/Http/Controllers/Police/PatrolController.php
+++ 0f71e21/web/app/Http/Controllers/Police/PatrolController.php
@@ -155,5 +155,5 @@
             }

-            $result = $hub->postAction('pg', 'plan_enforcement_activity', [
+            $result = $hub->enforcementAction($request, 'plan_enforcement_activity', [
                 'activity_name' => $data['activity_type'].', '.$data['road'],
                 'activity_type' => $data['activity_type'],
@@ -266,5 +266,5 @@

         try {
-            $result = $hub->postAction('pg', 'update_enforcement_activity_status', [
+            $result = $hub->enforcementAction($request, 'update_enforcement_activity_status', [
                 'status' => $data['status'],
                 'start_time' => $startTime->toDateTimeString(),
@@ -310,5 +310,5 @@
         }

-        $result = $hub->postAction('pg', 'add_enforcement_crew', [
+        $result = $hub->enforcementAction($request, 'add_enforcement_crew', [
             'officer_id' => $data['traffic_police_id'],
             'role' => $data['role'],
@@ -335,7 +335,7 @@
 }

-    public function removeCrew(string $activityId, string $officerId, HubApiService $hub): RedirectResponse {
+    public function removeCrew(Request $request, string $activityId, string $officerId, HubApiService $hub): RedirectResponse {
     try {
-        $result = $hub->postAction('pg', 'remove_enforcement_crew', [
+        $result = $hub->enforcementAction($request, 'remove_enforcement_crew', [
             'activity_id' => $activityId,
             'officer_id' => $officerId,
```

### [ViolationController.php](../web/app/Http/Controllers/Police/ViolationController.php)

```diff
--- Drive/web/app/Http/Controllers/Police/ViolationController.php
+++ 0f71e21/web/app/Http/Controllers/Police/ViolationController.php
@@ -7,4 +7,5 @@
 use App\Support\Databases;
 use App\Support\Identity;
+use App\Support\NextId;
 use App\Support\Offenders;
 use App\Support\People;
@@ -342,5 +343,5 @@
         });

-        $response = $hub->postAction('pg', 'record_patrol_violation', [
+        $response = $hub->enforcementAction($request, 'record_patrol_violation', [
             'violation_type_id' => $data['violation_type_id'],
             'identity_id' => $identityId,
@@ -395,5 +396,5 @@

         try {
-            $result = $hub->postAction('pg', 'record_case_violation', [
+            $result = $hub->enforcementAction($request, 'record_case_violation', [
                 'case_id' => $caseId,
                 'violation_type_id' => $data['violation_type_id'],
@@ -438,14 +439,17 @@
     try {
         $hub = app(\App\Services\HubApiService::class);
-        $idResponse = $hub->query('pg', 'generate_violation_evidence_id');
-        $evidenceId = $idResponse['rows'][0]['violation_evidence_id'] ?? null;
-
-        if (! ($idResponse['ok'] ?? false) || ! is_string($evidenceId) || $evidenceId === '') {
-            throw new \RuntimeException('The hub did not return an evidence ID.');
+        $evidenceId = null;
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

@@ -454,5 +458,5 @@
         }

-        $response = $hub->postAction('pg', 'record_violation_evidence', [
+        $response = $hub->enforcementAction($request, 'record_violation_evidence', [
             'violation_evidence_id' => $evidenceId,
             'violation_id' => $violationId,
@@ -468,4 +472,11 @@
         }

+        if ($hub->procedureContract()) {
+            $evidenceId = $response['returned'] ?? null;
+            if (! is_string($evidenceId) || trim($evidenceId) === '') {
+                throw new \RuntimeException('Missing evidence ID after upload.');
+            }
+        }
+
         if (empty($response['returned'])) {
             Storage::disk('local')->delete($path);
@@ -554,5 +565,5 @@
         $hub = app(\App\Services\HubApiService::class);

-        $response = $hub->postAction('pg', 'record_enforcement_outcome', [
+        $response = $hub->enforcementAction($request, 'record_enforcement_outcome', [
             'outcome_type' => $data['outcome_type'],
             'outcome_status' => self::OUTCOME_STATUS_STORED,
@@ -618,24 +629,3 @@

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
+++ 0f71e21/web/app/Services/HubApiService.php
@@ -2,4 +2,5 @@
 namespace App\Services;

+use Illuminate\Http\Request;
 use Illuminate\Support\Facades\Http;

@@ -14,4 +15,27 @@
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

```

### [Backups.php](../web/app/Support/Backups.php)

```diff
--- Drive/web/app/Support/Backups.php
+++ 0f71e21/web/app/Support/Backups.php
@@ -15,5 +15,5 @@
  *
  * This copies data only. Tables and procedures come from the SQL scripts in database/,
- * so after losing a whole server: run 01_schema.sql and 03_procedures.sql, then restore.
+ * use the VM dump for enforcement recovery, including its audit history and routines.
  */
 class Backups
@@ -141,5 +141,5 @@

     /**
-     * Replaces each database's records with the copy in the file. Each database is restored in its own
+     * Excludes enforcement. Replaces each other database's records with the copy in the file. Each database is restored in its own
      * transaction: if one fails, that database is left exactly as it was and the others still restore.
      *
@@ -154,4 +154,9 @@
         foreach ($payload['databases'] ?? [] as $connection => $section) {
             if (! isset(self::TABLES[$connection])) {
+                continue;
+            }
+            // A JSON snapshot cannot recover the audit table, routines or ID sequence.
+            if ($connection === 'enforcement') {
+                $failed[] = 'Traffic Enforcement (use the VM recovery script)';
                 continue;
             }
```

### [backups.blade.php](../web/resources/views/it/backups.blade.php)

```diff
--- Drive/web/resources/views/it/backups.blade.php
+++ 0f71e21/web/resources/views/it/backups.blade.php
@@ -39,5 +39,5 @@
             @else
                 <p class="mt-3 w-full rounded-md border border-[#f5d77a] bg-rs-amber-100 px-3 py-2 text-left text-sm text-rs-amber-ink">
-                    <strong>Replaces current records</strong> with the copy you choose. The audit trail is kept.</p>
+                    <strong>Replaces eligible records</strong> with the copy you choose. The audit trail is kept. Traffic Enforcement requires separate recovery on the Ubuntu VM.</p>
                 <form method="POST" action="{{ route('it.backups.restore') }}" id="restore-form" class="mt-4 grid w-full gap-3 text-left" data-submitting="Restoring...">
                     @csrf
@@ -89,7 +89,7 @@
         <x-dialog id="restore-dialog" title="Restore this backup?">
             <div class="grid gap-3 p-4">
-                <p>Every record will be replaced with the copy you chose. Anything added since that backup will be lost. Run a fresh backup first if you may need today's data.</p>
+                <p>Traffic Enforcement stays unchanged. Records in the other selected databases will be replaced. Anything added since that backup will be lost. Run a fresh backup first if you may need today's data.</p>
                 <label for="restore-confirm" class="flex min-h-11 items-center gap-2.5 font-semibold">
-                    <input id="restore-confirm" type="checkbox" name="confirm" value="1" form="restore-form" class="size-5 accent-rs-red">I understand the current records will be replaced</label>
+                    <input id="restore-confirm" type="checkbox" name="confirm" value="1" form="restore-form" class="size-5 accent-rs-red">I understand eligible records will be replaced</label>
                 <div class="flex flex-wrap justify-end gap-3">
                     <button type="button" class="btn btn-outline" data-dialog-close autofocus>Keep current records</button>
```
