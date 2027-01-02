# RoadSafe • Code review

[Enforcement and violations](#enforcement-and-violations) · [Enforcement Planning](#enforcement-planning)

## Synthetic demo data for 2024–2026

| File | 🟥 Old lines removed | 🟩 New lines added |
|---|---:|---:|
| [01_users.sql](database/demo_2024_2026/01_users.sql#L1-L1184) | 0 | 1,184 |
| [01_users_check.sql](database/demo_2024_2026/01_users_check.sql#L1-L172) | 0 | 172 |
| [01_users_verify.sql](database/demo_2024_2026/01_users_verify.sql#L1-L170) | 0 | 170 |
| [02_reports.sql](database/demo_2024_2026/02_reports.sql#L1-L3145) | 0 | 3,145 |
| [02_reports_check.sql](database/demo_2024_2026/02_reports_check.sql#L1-L3) | 0 | 3 |
| [02_reports_verify.sql](database/demo_2024_2026/02_reports_verify.sql#L1-L3) | 0 | 3 |
| [03_cases.sql](database/demo_2024_2026/03_cases.sql#L1-L9940) | 0 | 9,940 |
| [03_cases_check.sql](database/demo_2024_2026/03_cases_check.sql#L1-L365) | 0 | 365 |
| [03_cases_verify.sql](database/demo_2024_2026/03_cases_verify.sql#L1-L359) | 0 | 359 |
| [04_inspections.sql](database/demo_2024_2026/04_inspections.sql#L1-L1125) | 0 | 1,125 |
| [04_inspections_check.sql](database/demo_2024_2026/04_inspections_check.sql#L1-L3) | 0 | 3 |
| [04_inspections_verify.sql](database/demo_2024_2026/04_inspections_verify.sql#L1-L3) | 0 | 3 |
| [05_enforcement.sql](database/demo_2024_2026/05_enforcement.sql#L1-L5466) | 0 | 5,466 |
| [05_enforcement_check.sql](database/demo_2024_2026/05_enforcement_check.sql#L1-L5) | 0 | 5 |
| [05_enforcement_verify.sql](database/demo_2024_2026/05_enforcement_verify.sql#L1-L4) | 0 | 4 |
| [06_case_metadata.sql](database/demo_2024_2026/06_case_metadata.sql#L1-L2951) | 0 | 2,951 |
| [06_case_metadata_check.sql](database/demo_2024_2026/06_case_metadata_check.sql#L1-L2) | 0 | 2 |
| [06_case_metadata_verify.sql](database/demo_2024_2026/06_case_metadata_verify.sql#L1-L2) | 0 | 2 |
| [07_violation_metadata.sql](database/demo_2024_2026/07_violation_metadata.sql#L1-L920) | 0 | 920 |
| [07_violation_metadata_check.sql](database/demo_2024_2026/07_violation_metadata_check.sql#L1-L1) | 0 | 1 |
| [07_violation_metadata_verify.sql](database/demo_2024_2026/07_violation_metadata_verify.sql#L1-L1) | 0 | 1 |
| [README.md](database/demo_2024_2026/README.md#L1-L86) | 0 | 86 |

- 🟩 **Added** five database imports, two optional metadata imports, read-only checks and a [team import and recovery guide](database/demo_2024_2026/README.md).
- 🟨 **Changed** this review to link each new file and its line range. Existing application and schema files are unchanged.
- 🟥 **Removed** nothing. The imports preserve existing accounts and records.

## Enforcement and violations

### Record a violation

| File | 🟥 Old lines removed | 🟩 New lines added |
|---|---:|---:|
| [patrols/show.blade.php](web/resources/views/police/patrols/show.blade.php#L170-L219) | 9 | 14 |
| [ViolationController.php](web/app/Http/Controllers/Police/ViolationController.php#L279-L361) | 0 | 5 |

- 🟩 **Added** optional IC number below Full name. The form formats MyKad numbers and the controller validates and saves them to INVOLVED_PERSON.ic_number.
- 🟨 **Changed** Vehicle type to the left and Vehicle plate to the right with equal control heights. They stack on narrow screens.
- 🟥 **Removed** the Person stopped heading and Vehicle type help text. Validation errors still appear.


### Violation details

- 🟨 [Layout fix, lines 11–30](web/resources/views/police/violations/show.blade.php#L11-L30) defines the desktop columns, padding, equal heights and scroll regions in the view. The deployed CSS bundle lacked these utilities. Only the Blade file needs replacing for this fix if the previous controller is installed.

<details open>
<summary>🟨 Updated · violations/show.blade.php and ViolationController.php</summary>

| File | 🟥 Old lines removed | 🟩 New lines added |
|---|---:|---:|
| [Violation detail view](web/resources/views/police/violations/show.blade.php) | 90 | 120 |
| [Violation controller](web/app/Http/Controllers/Police/ViolationController.php) | 0 | 3 |

- 🟨 [NEW 31–106](web/resources/views/police/violations/show.blade.php#L31-L106) uses the violation ID, timestamp and latest outcome above Offender, Vehicle and Offence. Officer notes show the original violation description.
- 🟩 [NEW 193–207](web/app/Http/Controllers/Police/ViolationController.php#L193-L207) retrieves the IC number and vehicle type. People without a vehicle remain visible.
- 🟨 [NEW 107–188](web/resources/views/police/violations/show.blade.php#L107-L188) places the linked case or enforcement activity across the middle. Evidence and Outcome scroll independently in equal 192px cards. Upload, Open and outcome actions remain available.
- 🟥 [OLD layout](https://github.com/njbnzm/roadsafe_v2/blob/577d8da/web/resources/views/police/violations/show.blade.php) removed the combined Details card and unequal columns.

For a first installation, deploy both files together in the full Laravel site. The view is based on [Weixiang’s template](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/violations/show.blade.php). This update requires no SQL or Hub changes.

</details>

### Traffic violations list

🟨 [Filter labels](web/resources/views/police/violations/index.blade.php#L5-L28) · Offence, Found during and Outcome default to All. Search stays on the right.

```diff
- OLD 15 | Accident cases
+ NEW 15 | Accident case
- OLD 18 | Speedtrap
+ NEW 18 | Speed trap
```

[Table](web/resources/views/police/violations/index.blade.php#L47-L62) · Offender, Violation, Date, Found during, Outcome and Open. The first two columns show names only.

### Enforcement Activity Details

<details open>
<summary>🟨 Updated · show.blade.php · latest layout −19 / +19</summary>

- 🟥 [OLD 9–60](https://github.com/njbnzm/roadsafe_v2/blob/e84f894/web/resources/views/police/patrols/show.blade.php#L9-L60) removed the duplicate heading and separate Status and Location cards.
- 🟩 [NEW 20–84](web/resources/views/police/patrols/show.blade.php#L20-L84) shows the ID in the breadcrumb. The summary pairs the status badge and activity controls with Road above Date beside Type and Time beside Planned by. Description spans both columns below. Location stays on the right on wide screens.
- 🟨 [NEW 86–164](web/resources/views/police/patrols/show.blade.php#L86-L164) places Team and Violations recorded side by side from 48rem. Both panels now use a [fixed height of 14.5rem](web/resources/views/police/patrols/show.blade.php#L10-L18), down from [24rem](https://github.com/njbnzm/roadsafe_v2/blob/7417239/web/resources/views/police/patrols/show.blade.php#L11). Each list scrolls independently under its yellow header. They stack on smaller screens.
- 🟨 [NEW 144–160](web/resources/views/police/patrols/show.blade.php#L144-L160) shows Offender and Violation with a separate **Open** button on each row.

</details>

### Patrol team eligibility

<details>
<summary>🟨 Updated · PatrolController.php · −4 / +4</summary>

Active Traffic Police and Senior Traffic Police officers are eligible for team selection and validation. The eight Team wording changes remain in place.

🟨 Planning dropdown · [OLD 103](https://github.com/njbnzm/roadsafe_v2/blob/347bbf8/web/app/Http/Controllers/Police/PatrolController.php#L103) · [NEW 103](web/app/Http/Controllers/Police/PatrolController.php#L103)

```diff
- OLD 103 | ->where('role_id', User::ROLE_POLICE)->where('account_status', 'Active')
+ NEW 103 | ->whereIn('role_id', User::POLICE_ROLES)->where('account_status', 'Active')
```

🟨 Plan validation · [OLD 147](https://github.com/njbnzm/roadsafe_v2/blob/347bbf8/web/app/Http/Controllers/Police/PatrolController.php#L147) · [NEW 147](web/app/Http/Controllers/Police/PatrolController.php#L147)

```diff
- OLD 147 | ->where('role_id', User::ROLE_POLICE)
+ NEW 147 | ->whereIn('role_id', User::POLICE_ROLES)
```

🟨 Available officers on an existing activity · [OLD 218](https://github.com/njbnzm/roadsafe_v2/blob/347bbf8/web/app/Http/Controllers/Police/PatrolController.php#L218) · [NEW 218](web/app/Http/Controllers/Police/PatrolController.php#L218)

```diff
- OLD 218 | ->where('role_id', User::ROLE_POLICE)->where('account_status', 'Active')
+ NEW 218 | ->whereIn('role_id', User::POLICE_ROLES)->where('account_status', 'Active')
```

🟨 Add officer validation · [OLD 304](https://github.com/njbnzm/roadsafe_v2/blob/347bbf8/web/app/Http/Controllers/Police/PatrolController.php#L304) · [NEW 304](web/app/Http/Controllers/Police/PatrolController.php#L304)

```diff
- OLD 304 | ->where('role_id', User::ROLE_POLICE)
+ NEW 304 | ->whereIn('role_id', User::POLICE_ROLES)
```

</details>

### Shared VS Code controller merge

<details>
<summary>🟨 Updated · ViolationController.php · −1 / +5</summary>

The 642-line shared controller and the enforcement changes now total 649 lines. The full Laravel project supplies `CaseProgress` and `CaseController::CLOSED`.

🟩 [NEW 7](web/app/Http/Controllers/Police/ViolationController.php#L7) and [NEW 435](web/app/Http/Controllers/Police/ViolationController.php#L435) restore case progress updates after a successful save.

```diff
+ NEW   7 | use App\Support\CaseProgress;
+ NEW 435 | CaseProgress::afterSave($cases, $caseId);
```

🟨 [OLD 392](https://github.com/njbnzm/roadsafe_v2/blob/e49a385/web/app/Http/Controllers/Police/ViolationController.php#L392) · [NEW 393–395](web/app/Http/Controllers/Police/ViolationController.php#L393-L395) checks for missing and closed cases before checking officer assignment.

```diff
- OLD 392 | abort_unless($cases->table('ACCIDENT_CASE')->where('case_id', $caseId)->exists(), 404);
+ NEW 393 | $case = $cases->table('ACCIDENT_CASE')->where('case_id', $caseId)->first();
+ NEW 394 | abort_unless($case, 404);
+ NEW 395 | abort_if($case->case_status_id === CaseController::CLOSED, 403);
```

</details>

### Shared Hub update

[Weixiang’s host](https://github.com/weixiang44/road_safeW2/tree/f41215d/host) maps to [ws2-kit/host-api](ws2-kit/host-api). Use the current branch files for deployment. The comparisons below describe the earlier enforcement edits.

| File | 🟥 Old lines removed | 🟩 New lines added |
|---|---:|---:|
| [main.py](ws2-kit/host-api/main.py) | 0 | 0 |
| [queries.py](ws2-kit/host-api/queries.py) | 0 | 82 |

- 🟩 [NEW 312–370](ws2-kit/host-api/queries.py#L312-L370) restores the inspector audit log, saved reports, severity summary and report trend.
- 🟩 [NEW 1081–1103](ws2-kit/host-api/queries.py#L1081-L1103) restores save and delete actions for inspection reports.
- 🟨 [Line 31](ws2-kit/host-api/queries.py#L31) retains the enforcement activity type for Found during. This is the only difference from the upstream Hub.

### Enforcement screen changes

**OLD** [2a0d5fe](https://github.com/njbnzm/roadsafe_v2/tree/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a) · **NEW** [ebf6900](https://github.com/njbnzm/roadsafe_v2/tree/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea) · [Compare application changes](https://github.com/njbnzm/roadsafe_v2/compare/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a...ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea)

- 🟨 **Enforcement list** groups date and time under Road. Planned by, Type, Status and Open follow.
- 🟥 **Removed from display** activity IDs in the list, repeated activity types in Status, member IDs, violation IDs and plate numbers. Links still use the underlying keys.
- 🟩 **Record a violation** uses Role and adds Passenger. None disables the plate and model for passengers and pedestrians. Drivers and riders still require a plate.
- 🟨 **Traffic violations** shows Offender, Violation, Date, Found during and Outcome. Offence, Found during and Outcome default to All. Found during distinguishes accident cases, patrols, roadblocks and speed traps.

**Deployment** — Merge the five Laravel files below into the full site, then run `npm run build` in `web`. Update the Hub's `queries.py` and restart the Hub for the explicit activity type. Older Hubs use the activity name prefix. The existing Hub query returns the latest 50 rows before filtering. No database migration is included.

The three views were absent from this module package. Their OLD lines below refer to [the full site at f41215d](https://github.com/weixiang44/road_safeW2/tree/f41215d). Controller and Hub comparisons use this branch's previous commit.

| File | 🟥 Old lines removed | 🟩 New lines added |
|---|---:|---:|
| [web/app/Http/Controllers/Police/PatrolController.php](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/PatrolController.php) | 8 | 8 |
| [web/app/Http/Controllers/Police/ViolationController.php](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/ViolationController.php) | 7 | 14 |
| [web/resources/views/police/patrols/index.blade.php](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/index.blade.php) | 7 | 12 |
| [web/resources/views/police/patrols/show.blade.php](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php) | 111 | 143 |
| [web/resources/views/police/violations/index.blade.php](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/violations/index.blade.php) | 14 | 16 |
| [ws2-kit/host-api/queries.py](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/ws2-kit/host-api/queries.py) | 0 | 1 |

<details>
<summary>🟨 Updated · web/app/Http/Controllers/Police/PatrolController.php · −8 / +8</summary>

🟨 Changed · [OLD 153–153](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/PatrolController.php#L153-L153) · [NEW 153–153](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/PatrolController.php#L153-L153)

```diff
- OLD  153 |                     'crew' => 'Every crew member must be an active traffic police officer.',
+ NEW  153 |                     'crew' => 'Every team member must be an active traffic police officer.',
```

🟨 Changed · [OLD 186–186](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/PatrolController.php#L186-L186) · [NEW 186–186](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/PatrolController.php#L186-L186)

```diff
- OLD  186 |             ->with('success', "{$activityId} planned. The crew can see it on their dashboard.");
+ NEW  186 |             ->with('success', "{$activityId} planned. The team can see it on their dashboard.");
```

🟨 Changed · [OLD 328–328](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/PatrolController.php#L328-L328) · [NEW 328–328](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/PatrolController.php#L328-L328)

```diff
- OLD  328 |                 'traffic_police_id' => 'The officer is already in the crew or the activity no longer exists.',
+ NEW  328 |                 'traffic_police_id' => 'The officer is already in the team or the activity no longer exists.',
```

🟨 Changed · [OLD 334–334](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/PatrolController.php#L334-L334) · [NEW 334–334](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/PatrolController.php#L334-L334)

```diff
- OLD  334 |         return back()->with('error', 'Adding the officer could not be confirmed. Reload the crew list before retrying.');
+ NEW  334 |         return back()->with('error', 'Adding the officer could not be confirmed. Reload the team list before retrying.');
```

🟨 Changed · [OLD 337–337](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/PatrolController.php#L337-L337) · [NEW 337–337](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/PatrolController.php#L337-L337)

```diff
- OLD  337 |     return back()->with('success', "{$officer->full_name} joined the crew as {$data['role']}.");
+ NEW  337 |     return back()->with('success', "{$officer->full_name} joined the team as {$data['role']}.");
```

🟨 Changed · [OLD 359–359](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/PatrolController.php#L359-L359) · [NEW 359–359](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/PatrolController.php#L359-L359)

```diff
- OLD  359 |             'Removal could not be confirmed. Reload the crew list before retrying.'
+ NEW  359 |             'Removal could not be confirmed. Reload the team list before retrying.'
```

🟨 Changed · [OLD 364–364](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/PatrolController.php#L364-L364) · [NEW 364–364](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/PatrolController.php#L364-L364)

```diff
- OLD  364 |         'removed' => back()->with('success', 'Officer removed from the crew.'),
+ NEW  364 |         'removed' => back()->with('success', 'Officer removed from the team.'),
```

🟨 Changed · [OLD 366–366](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/PatrolController.php#L366-L366) · [NEW 366–366](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/PatrolController.php#L366-L366)

```diff
- OLD  366 |         'not_found' => back()->with('error', 'That officer is no longer on this crew.'),
+ NEW  366 |         'not_found' => back()->with('error', 'That officer is no longer on this team.'),
```

</details>

<details>
<summary>🟨 Updated · web/app/Http/Controllers/Police/ViolationController.php · −7 / +14</summary>

🟨 Changed · [OLD 44–44](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/ViolationController.php#L44-L44) · [NEW 44–44](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/ViolationController.php#L44-L44)

```diff
- OLD   44 |     $source = in_array($request->query('source'), ['patrol', 'case'], true)
+ NEW   44 |     $source = in_array($request->query('source'), ['case', 'patrol', 'roadblock', 'speedtrap'], true)
```

🟨 Changed · [OLD 80–82](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/ViolationController.php#L80-L82) · [NEW 80–80](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/ViolationController.php#L80-L80)

```diff
- OLD   80 |         if ($source === 'patrol') {
- OLD   81 |             $violations = $violations->filter(fn ($v) => ! empty($v->activity_id));
- OLD   82 |         } elseif ($source === 'case') {
+ NEW   80 |         if ($source === 'case') {
```

🟩 Added · [NEW 82–89](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/ViolationController.php#L82-L89)

```diff
+ NEW   82 |         } elseif ($source) {
+ NEW   83 |             $violations = $violations->filter(function ($v) use ($source) {
+ NEW   84 |                 // Older Hub versions only return the "Type, Road" display name.
+ NEW   85 |                 $activityType = $v->activity_type ?? Str::before((string) $v->activity_name, ',');
+ NEW   86 |
+ NEW   87 |                 return ! empty($v->activity_id)
+ NEW   88 |                     && strtolower(str_replace(' ', '', $activityType)) === $source;
+ NEW   89 |             });
```

🟨 Changed · [OLD 283–283](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/ViolationController.php#L283-L283) · [NEW 289–289](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/ViolationController.php#L289-L289)

```diff
- OLD  283 |         'person_role' => ['required', Rule::in(['Driver', 'Rider', 'Pedestrian'])],
+ NEW  289 |         'person_role' => ['required', Rule::in(['Driver', 'Rider', 'Passenger', 'Pedestrian'])],
```

🟨 Changed · [OLD 286–286](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/ViolationController.php#L286-L286) · [NEW 292–292](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/ViolationController.php#L292-L292)

```diff
- OLD  286 |             Rule::requiredIf($request->input('person_role') !== 'Pedestrian'),
+ NEW  292 |             Rule::requiredIf(in_array($request->input('person_role'), ['Driver', 'Rider'], true)),
```

🟨 Changed · [OLD 290–290](https://github.com/njbnzm/roadsafe_v2/blob/2a0d5fe40bb4a4c8e10fa90b81eecef80911931a/web/app/Http/Controllers/Police/ViolationController.php#L290-L290) · [NEW 296–296](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/ViolationController.php#L296-L296)

```diff
- OLD  290 |             Rule::requiredIf($newVehicle),
+ NEW  296 |             Rule::requiredIf($plate !== '' && ($newVehicle || $request->has('vehicle_type_id'))),
```

🟩 Added · [NEW 314–314](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/app/Http/Controllers/Police/ViolationController.php#L314-L314)

```diff
+ NEW  314 |         'vehicle_type_id.required' => 'Choose a vehicle type for this plate.',
```

</details>

<details>
<summary>🟩 Added to module · web/resources/views/police/patrols/index.blade.php · −7 / +12</summary>

🟨 Changed · [OLD 37–37](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/index.blade.php#L37-L37) · [NEW 37–37](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/index.blade.php#L37-L37)

```diff
- OLD   37 |                     <thead><tr><th scope="col">Activity</th><th scope="col">Type</th><th scope="col">When</th><th scope="col">Planned by</th><th scope="col">Violations</th><th scope="col">Status</th><th scope="col"><span class="sr-only">Open</span></th></tr></thead>
+ NEW   37 |                     <thead><tr><th scope="col">Road</th><th scope="col">Planned by</th><th scope="col">Type</th><th scope="col">Status</th><th scope="col"><span class="sr-only">Open</span></th></tr></thead>
```

🟨 Changed · [OLD 42–43](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/index.blade.php#L42-L43) · [NEW 42–51](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/index.blade.php#L42-L51)

```diff
- OLD   42 |                             <td><span class="id">{{ $p->activity_id }}</span>
- OLD   43 |                                 <span class="block min-w-48 font-semibold">{{ $p->activity_name }}</span></td>
+ NEW   42 |                             <td class="min-w-48">
+ NEW   43 |                                 <span class="block font-semibold">{{ Str::after($p->activity_name, $p->activity_type.', ') }}</span>
+ NEW   44 |                                 <span class="mt-1 flex items-center gap-1 text-xs text-rs-muted">
+ NEW   45 |                                     <x-lucide-calendar class="size-4" aria-hidden="true" />{{ $start->format('j M Y') }}
+ NEW   46 |                                 </span>
+ NEW   47 |                                 <span class="mt-1 flex items-center gap-1 text-xs text-rs-muted">
+ NEW   48 |                                     <x-lucide-clock class="size-4" aria-hidden="true" />{{ $start->format('g:i a') }} – {{ Carbon::parse($p->end_time)->format('g:i a') }}
+ NEW   49 |                                 </span>
+ NEW   50 |                             </td>
+ NEW   51 |                             <td class="min-w-36">{{ $planners[$p->assigned_by_traffic_police_id] ?? 'Unknown officer' }}</td>
```

🟥 Removed · [OLD 45–47](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/index.blade.php#L45-L47)

```diff
- OLD   45 |                             <td class="whitespace-nowrap">{{ $start->format('D j M Y') }}<span class="block text-xs text-rs-muted">{{ $start->format('g:i a') }} to {{ Carbon::parse($p->end_time)->format('g:i a') }}</span></td>
- OLD   46 |                             <td class="min-w-36">{{ $planners[$p->assigned_by_traffic_police_id] ?? $p->assigned_by_traffic_police_id }}</td>
- OLD   47 |                             <td class="tabular-nums">{{ $p->violations }}</td>
```

🟨 Changed · [OLD 49–49](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/index.blade.php#L49-L49) · [NEW 54–54](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/index.blade.php#L54-L54)

```diff
- OLD   49 |                             <td class="text-right"><x-open-button :href="route('police.patrols.show', $p->activity_id)" :label="$p->activity_id" /></td>
+ NEW   54 |                             <td class="text-right"><x-open-button :href="route('police.patrols.show', $p->activity_id)" :label="$p->activity_name" /></td>
```

</details>

<details>
<summary>🟩 Added to module · web/resources/views/police/patrols/show.blade.php · −111 / +143</summary>

🟨 Changed · [OLD 8–11](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/show.blade.php#L8-L11) · [NEW 8–23](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L8-L23)

```diff
- OLD    8 | <x-layouts.portal :title="$activity->activity_id" :heading="$activity->activity_name"
- OLD    9 |                   :subheading="$activity->activity_id.' · '.$start->format('D j M Y, g:i a').' to '.$end->format('g:i a')">
- OLD   10 |     <nav aria-label="Breadcrumb" class="-mt-1 mb-2 text-sm"><a href="{{ route('police.patrols.index') }}" class="font-semibold text-rs-blue underline">Enforcement</a>
- OLD   11 |         <span class="text-rs-muted">/ {{ $activity->activity_id }}</span></nav>
+ NEW    8 | <x-layouts.portal :title="$activity->activity_id">
+ NEW    9 |     <header class="mb-3 flex flex-wrap items-start justify-between gap-3 font-display text-xl font-bold text-rs-navy">
+ NEW   10 |         <h1 class="min-w-0 break-words">
+ NEW   11 |             <span class="block">{{ $activity->activity_type }}</span>
+ NEW   12 |             <span class="block">{{ Str::after($activity->activity_name, $activity->activity_type.', ') }}</span>
+ NEW   13 |             <span class="block">{{ $activity->activity_id }}</span>
+ NEW   14 |         </h1>
+ NEW   15 |         <div class="ml-auto text-right">
+ NEW   16 |             <p>{{ $start->format('D j M Y') }}</p>
+ NEW   17 |             <p>{{ $start->format('g:i a') }} – {{ $end->format($start->isSameDay($end) ? 'g:i a' : 'j M Y, g:i a') }}</p>
+ NEW   18 |         </div>
+ NEW   19 |     </header>
+ NEW   20 |     <nav aria-label="Breadcrumb" class="mb-2 text-sm">
+ NEW   21 |         <a href="{{ route('police.patrols.index') }}" class="font-semibold text-rs-blue underline">Enforcement</a>
+ NEW   22 |         <span class="text-rs-muted">/ Activity details</span>
+ NEW   23 |     </nav>
```

🟨 Changed · [OLD 13–16](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/show.blade.php#L13-L16) · [NEW 25–28](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L25-L28)

```diff
- OLD   13 |     <section class="card mb-4 flex flex-wrap items-center justify-between gap-3 p-4" aria-labelledby="status-heading">
- OLD   14 |         <div>
- OLD   15 |             <h2 id="status-heading" class="text-sm font-semibold text-rs-muted">Status</h2>
- OLD   16 |             <div class="mt-1.5 flex flex-wrap items-center gap-3">
+ NEW   25 |     <section class="card mb-3 overflow-hidden" aria-labelledby="status-heading">
+ NEW   26 |         <div class="card-head border-rs-navy bg-rs-amber text-rs-navy"><h2 id="status-heading">Status</h2></div>
+ NEW   27 |         <div class="flex flex-wrap items-center justify-between gap-3 p-4">
+ NEW   28 |             <div class="flex flex-wrap items-center gap-3">
```

🟨 Changed · [OLD 18–18](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/show.blade.php#L18-L18) · [NEW 30–30](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L30-L30)

```diff
- OLD   18 |                 <span class="text-sm text-rs-muted">{{ $activity->activity_type }} · planned by {{ $names[$activity->assigned_by_traffic_police_id] ?? $activity->assigned_by_traffic_police_id }}</span>
+ NEW   30 |                 <span class="text-sm text-rs-muted">Planned by {{ $names[$activity->assigned_by_traffic_police_id] ?? 'Unknown officer' }}</span>
```

🟩 Added · [NEW 32–47](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L32-L47)

```diff
+ NEW   32 |             @if ($next)
+ NEW   33 |                 <div class="flex flex-wrap gap-3">
+ NEW   34 |                     @foreach ($next as $status)
+ NEW   35 |                         @php([$label, $class, $icon] = $statusButtons[$status])
+ NEW   36 |                         @if ($status === 'Cancelled')
+ NEW   37 |                             <button type="button" class="btn {{ $class }}" data-dialog-open="cancel-dialog"><x-dynamic-component :component="'lucide-'.$icon" aria-hidden="true" />{{ $label }}</button>
+ NEW   38 |                         @else
+ NEW   39 |                             <form method="POST" action="{{ route('police.patrols.status', $activity->activity_id) }}" data-submitting="Saving...">
+ NEW   40 |                                 @csrf
+ NEW   41 |                                 <input type="hidden" name="status" value="{{ $status }}">
+ NEW   42 |                                 <button type="submit" class="btn {{ $class }}"><x-dynamic-component :component="'lucide-'.$icon" aria-hidden="true" /><span data-label>{{ $label }}</span></button>
+ NEW   43 |                             </form>
+ NEW   44 |                         @endif
+ NEW   45 |                     @endforeach
+ NEW   46 |                 </div>
+ NEW   47 |             @endif
```

🟨 Changed · [OLD 21–33](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/show.blade.php#L21-L33) · [NEW 49–76](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L49-L76)

```diff
- OLD   21 |         @if ($next)
- OLD   22 |             <div class="flex flex-wrap gap-3">
- OLD   23 |                 @foreach ($next as $status)
- OLD   24 |                     @php([$label, $class, $icon] = $statusButtons[$status])
- OLD   25 |                     @if ($status === 'Cancelled')
- OLD   26 |                         <button type="button" class="btn {{ $class }}" data-dialog-open="cancel-dialog"><x-dynamic-component :component="'lucide-'.$icon" aria-hidden="true" />{{ $label }}</button>
- OLD   27 |                     @else
- OLD   28 |                         <form method="POST" action="{{ route('police.patrols.status', $activity->activity_id) }}" data-submitting="Saving...">
- OLD   29 |                             @csrf
- OLD   30 |                             <input type="hidden" name="status" value="{{ $status }}">
- OLD   31 |                             <button type="submit" class="btn {{ $class }}"><x-dynamic-component :component="'lucide-'.$icon" aria-hidden="true" /><span data-label>{{ $label }}</span></button>
- OLD   32 |                         </form>
- OLD   33 |                     @endif
+ NEW   49 |     </section>
+ NEW   50 |
+ NEW   51 |     <div class="mb-3 grid gap-3 lg:grid-cols-2">
+ NEW   52 |         <section class="card overflow-hidden" aria-labelledby="where-heading">
+ NEW   53 |             <div class="card-head border-rs-navy bg-rs-amber text-rs-navy"><h2 id="where-heading">Location</h2></div>
+ NEW   54 |             <div data-point-map data-lat="{{ $activity->latitude }}" data-lng="{{ $activity->longitude }}" class="h-56" role="region"
+ NEW   55 |                  aria-label="Map pin for {{ $activity->activity_name }}"></div>
+ NEW   56 |             @if ($activity->description)
+ NEW   57 |                 <div class="p-4 text-sm"><p class="font-semibold">Descriptions</p><p class="mt-1 whitespace-pre-line">{{ $activity->description }}</p></div>
+ NEW   58 |             @endif
+ NEW   59 |         </section>
+ NEW   60 |
+ NEW   61 |         <section class="card overflow-hidden" aria-labelledby="crew-heading">
+ NEW   62 |             <div class="card-head border-rs-navy bg-rs-amber text-rs-navy"><h2 id="crew-heading">Team</h2></div>
+ NEW   63 |             <ul class="px-3">
+ NEW   64 |                 @foreach ($crew as $member)
+ NEW   65 |                     <li class="flex items-center justify-between gap-2 border-t border-rs-line py-2 first:border-t-0">
+ NEW   66 |                         <div>
+ NEW   67 |                             <p class="font-semibold">{{ $names[$member->traffic_police_id] ?? 'Unknown officer' }}</p>
+ NEW   68 |                             <p class="text-sm text-rs-muted">{{ $member->role }}</p>
+ NEW   69 |                         </div>
+ NEW   70 |                         @if (in_array($activity->status, ['Planned', 'Ongoing'], true) && $crew->count() > 1)
+ NEW   71 |                             <form method="POST" action="{{ route('police.patrols.crew.remove', [$activity->activity_id, $member->traffic_police_id]) }}">
+ NEW   72 |                                 @csrf @method('DELETE')
+ NEW   73 |                                 <button type="submit" class="btn btn-outline btn-sm">Remove<span class="sr-only"> {{ $names[$member->traffic_police_id] ?? 'Unknown officer' }}</span></button>
+ NEW   74 |                             </form>
+ NEW   75 |                         @endif
+ NEW   76 |                     </li>
```

🟩 Added · [NEW 78–130](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L78-L130)

```diff
+ NEW   78 |             </ul>
+ NEW   79 |             @if (in_array($activity->status, ['Planned', 'Ongoing'], true) && $available->isNotEmpty())
+ NEW   80 |                 <form method="POST" action="{{ route('police.patrols.crew', $activity->activity_id) }}" class="grid gap-3 border-t border-rs-line p-4" data-submitting="Adding...">
+ NEW   81 |                     @csrf
+ NEW   82 |                     <div class="field">
+ NEW   83 |                         <label for="traffic_police_id">Add an officer</label>
+ NEW   84 |                         <select id="traffic_police_id" name="traffic_police_id" class="input" @error('traffic_police_id', 'crew') aria-invalid="true" aria-describedby="crew-error" @enderror>
+ NEW   85 |                             @foreach ($available as $id => $name)<option value="{{ $id }}">{{ $name }}</option>@endforeach
+ NEW   86 |                         </select>
+ NEW   87 |                         @error('traffic_police_id', 'crew') <p id="crew-error" class="field-error">{{ $message }}</p> @enderror
+ NEW   88 |                     </div>
+ NEW   89 |                     <div class="field">
+ NEW   90 |                         <label for="crew-role">Role</label>
+ NEW   91 |                         <select id="crew-role" name="role" class="input">
+ NEW   92 |                             <option value="Officer">Officer</option>
+ NEW   93 |                             <option value="Team leader">Team leader (replaces the current leader)</option>
+ NEW   94 |                         </select>
+ NEW   95 |                     </div>
+ NEW   96 |                     <div><button type="submit" class="btn btn-outline"><span data-label>Add to team</span></button></div>
+ NEW   97 |                 </form>
+ NEW   98 |             @endif
+ NEW   99 |         </section>
+ NEW  100 |     </div>
+ NEW  101 |
+ NEW  102 |     <section class="card min-w-0 overflow-hidden" aria-labelledby="violations-heading">
+ NEW  103 |         <div class="card-head border-rs-navy bg-rs-amber text-rs-navy">
+ NEW  104 |             <h2 id="violations-heading">Violations recorded</h2>
+ NEW  105 |             @if ($canRecord)
+ NEW  106 |                 <button type="button" class="btn btn-primary btn-sm" data-dialog-open="violation-dialog"><x-lucide-ticket aria-hidden="true" />Record a violation</button>
+ NEW  107 |             @endif
+ NEW  108 |         </div>
+ NEW  109 |         @if (! $canRecord && $violations->isEmpty())
+ NEW  110 |             <p class="p-3 text-sm text-rs-muted">
+ NEW  111 |                 {{ $activity->status === 'Planned' ? 'Start the activity on the day to record violations here.' : 'This activity was cancelled.' }}
+ NEW  112 |             </p>
+ NEW  113 |         @elseif ($violations->isEmpty())
+ NEW  114 |             <p class="p-3 text-sm text-rs-muted">No violations recorded yet.</p>
+ NEW  115 |         @else
+ NEW  116 |             <div class="table-wrap">
+ NEW  117 |                 <table class="data-table">
+ NEW  118 |                     <thead><tr><th scope="col">Violation</th><th scope="col">Offender</th><th scope="col">Time</th><th scope="col">Outcome</th><th scope="col"><span class="sr-only">Open</span></th></tr></thead>
+ NEW  119 |                     <tbody>
+ NEW  120 |                     @foreach ($violations as $v)
+ NEW  121 |                         <tr>
+ NEW  122 |                             <td><span class="block min-w-40">{{ $v->violation_name }}</span></td>
+ NEW  123 |                             <td class="min-w-36">{{ $v->offender_name }}</td>
+ NEW  124 |                             <td class="whitespace-nowrap">{{ Carbon::parse($v->violation_date)->format('g:i a') }}</td>
+ NEW  125 |                             <td>@if ($v->outcome_type){{ $v->outcome_type }}@else<span class="text-rs-muted">Not recorded</span>@endif</td>
+ NEW  126 |                             <td class="text-right"><a href="{{ route('police.violations.show', $v->violation_id) }}" class="btn btn-outline btn-sm">Open<span class="sr-only"> {{ $v->violation_name }} · {{ $v->offender_name }}</span></a></td>
+ NEW  127 |                         </tr>
+ NEW  128 |                     @endforeach
+ NEW  129 |                     </tbody>
+ NEW  130 |                 </table>
```

🟥 Removed · [OLD 38–123](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/show.blade.php#L38-L123)

```diff
- OLD   38 |
- OLD   39 |     <div class="grid gap-3 xl:grid-cols-[minmax(0,1.6fr)_minmax(300px,1fr)]">
- OLD   40 |         <section class="card min-w-0 self-start" aria-labelledby="violations-heading">
- OLD   41 |             <div class="card-head">
- OLD   42 |                 <h2 id="violations-heading">Violations recorded</h2>
- OLD   43 |                 @if ($canRecord)
- OLD   44 |                     <button type="button" class="btn btn-primary btn-sm" data-dialog-open="violation-dialog"><x-lucide-ticket aria-hidden="true" />Record a violation</button>
- OLD   45 |                 @endif
- OLD   46 |             </div>
- OLD   47 |             @if (! $canRecord && $violations->isEmpty())
- OLD   48 |                 <p class="p-3 text-sm text-rs-muted">
- OLD   49 |                     {{ $activity->status === 'Planned' ? 'Start the activity on the day to record violations here.' : 'This activity was cancelled.' }}
- OLD   50 |                 </p>
- OLD   51 |             @elseif ($violations->isEmpty())
- OLD   52 |                 <p class="p-3 text-sm text-rs-muted">No violations recorded yet.</p>
- OLD   53 |             @else
- OLD   54 |                 <div class="table-wrap">
- OLD   55 |                     <table class="data-table">
- OLD   56 |                         <thead><tr><th scope="col">Violation</th><th scope="col">Offender</th><th scope="col">Time</th><th scope="col">Outcome</th><th scope="col"><span class="sr-only">Open</span></th></tr></thead>
- OLD   57 |                         <tbody>
- OLD   58 |                         @foreach ($violations as $v)
- OLD   59 |                             <tr>
- OLD   60 |                                 <td><span class="id">{{ $v->violation_id }}</span><span class="block min-w-40">{{ $v->violation_name }}</span></td>
- OLD   61 |                                 <td class="min-w-36">{{ $v->offender_name }}@if ($v->vehicle_plate)<span class="block text-xs text-rs-muted">{{ $v->vehicle_plate }}</span>@endif</td>
- OLD   62 |                                 <td class="whitespace-nowrap">{{ Carbon::parse($v->violation_date)->format('g:i a') }}</td>
- OLD   63 |                                 <td>@if ($v->outcome_type){{ $v->outcome_type }}@else<span class="text-rs-muted">Not recorded</span>@endif</td>
- OLD   64 |                                 <td class="text-right"><a href="{{ route('police.violations.show', $v->violation_id) }}" class="btn btn-outline btn-sm">Open<span class="sr-only"> {{ $v->violation_id }}</span></a></td>
- OLD   65 |                             </tr>
- OLD   66 |                         @endforeach
- OLD   67 |                         </tbody>
- OLD   68 |                     </table>
- OLD   69 |                 </div>
- OLD   70 |             @endif
- OLD   71 |         </section>
- OLD   72 |
- OLD   73 |         <div class="grid content-start gap-3">
- OLD   74 |             <section class="card overflow-hidden" aria-labelledby="where-heading">
- OLD   75 |                 <div class="card-head"><h2 id="where-heading">Location</h2></div>
- OLD   76 |                 <div data-point-map data-lat="{{ $activity->latitude }}" data-lng="{{ $activity->longitude }}" class="h-56" role="region"
- OLD   77 |                      aria-label="Map pin for {{ $activity->activity_name }}"></div>
- OLD   78 |                 @if ($activity->description)
- OLD   79 |                     <div class="p-4 text-sm"><p class="font-semibold">Briefing notes</p><p class="mt-1 whitespace-pre-line">{{ $activity->description }}</p></div>
- OLD   80 |                 @endif
- OLD   81 |             </section>
- OLD   82 |
- OLD   83 |             <section class="card" aria-labelledby="crew-heading">
- OLD   84 |                 <div class="card-head"><h2 id="crew-heading">Crew</h2></div>
- OLD   85 |                 <ul class="px-3">
- OLD   86 |                     @foreach ($crew as $member)
- OLD   87 |                         <li class="flex items-center justify-between gap-2 border-t border-rs-line py-2 first:border-t-0">
- OLD   88 |                             <div>
- OLD   89 |                                 <p class="font-semibold">{{ $names[$member->traffic_police_id] ?? $member->traffic_police_id }}</p>
- OLD   90 |                                 <p class="text-sm text-rs-muted">{{ $member->role }} · {{ $member->traffic_police_id }}</p>
- OLD   91 |                             </div>
- OLD   92 |                             @if (in_array($activity->status, ['Planned', 'Ongoing'], true) && $crew->count() > 1)
- OLD   93 |                                 <form method="POST" action="{{ route('police.patrols.crew.remove', [$activity->activity_id, $member->traffic_police_id]) }}">
- OLD   94 |                                     @csrf @method('DELETE')
- OLD   95 |                                     <button type="submit" class="btn btn-outline btn-sm">Remove<span class="sr-only"> {{ $names[$member->traffic_police_id] ?? $member->traffic_police_id }}</span></button>
- OLD   96 |                                 </form>
- OLD   97 |                             @endif
- OLD   98 |                         </li>
- OLD   99 |                     @endforeach
- OLD  100 |                 </ul>
- OLD  101 |                 @if (in_array($activity->status, ['Planned', 'Ongoing'], true) && $available->isNotEmpty())
- OLD  102 |                     <form method="POST" action="{{ route('police.patrols.crew', $activity->activity_id) }}" class="grid gap-3 border-t border-rs-line p-4" data-submitting="Adding...">
- OLD  103 |                         @csrf
- OLD  104 |                         <div class="field">
- OLD  105 |                             <label for="traffic_police_id">Add an officer</label>
- OLD  106 |                             <select id="traffic_police_id" name="traffic_police_id" class="input" @error('traffic_police_id', 'crew') aria-invalid="true" aria-describedby="crew-error" @enderror>
- OLD  107 |                                 @foreach ($available as $id => $name)<option value="{{ $id }}">{{ $name }}</option>@endforeach
- OLD  108 |                             </select>
- OLD  109 |                             @error('traffic_police_id', 'crew') <p id="crew-error" class="field-error">{{ $message }}</p> @enderror
- OLD  110 |                         </div>
- OLD  111 |                         <div class="field">
- OLD  112 |                             <label for="crew-role">Role</label>
- OLD  113 |                             <select id="crew-role" name="role" class="input">
- OLD  114 |                                 <option value="Officer">Officer</option>
- OLD  115 |                                 <option value="Team leader">Team leader (replaces the current leader)</option>
- OLD  116 |                             </select>
- OLD  117 |                         </div>
- OLD  118 |                         <div><button type="submit" class="btn btn-outline"><span data-label>Add to crew</span></button></div>
- OLD  119 |                     </form>
- OLD  120 |                 @endif
- OLD  121 |             </section>
- OLD  122 |         </div>
- OLD  123 |     </div>
```

🟨 Changed · [OLD 139–139](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/show.blade.php#L139-L139) · [NEW 149–149](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L149-L149)

```diff
- OLD  139 |                         <label for="person_role">Stopped as</label>
+ NEW  149 |                         <label for="person_role">Role</label>
```

🟨 Changed · [OLD 141–141](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/show.blade.php#L141-L141) · [NEW 151–151](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L151-L151)

```diff
- OLD  141 |                             @foreach (['Driver', 'Rider', 'Pedestrian'] as $r)<option value="{{ $r }}" @selected(old('person_role') === $r)>{{ $r }}</option>@endforeach
+ NEW  151 |                             @foreach (['Driver', 'Rider', 'Passenger', 'Pedestrian'] as $r)<option value="{{ $r }}" @selected(old('person_role') === $r)>{{ $r }}</option>@endforeach
```

🟩 Added · [NEW 171–171](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L171-L171)

```diff
+ NEW  171 |                             <option value="" @selected(old('vehicle_type_id', 'initial') === null)>None</option>
```

🟩 Added · [NEW 173–173](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L173-L173)

```diff
+ NEW  173 |                         <p class="field-help">For a passenger or pedestrian without a vehicle, select None and leave the plate and model blank.</p>
```

🟩 Added · [NEW 203–222](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L203-L222)

```diff
+ NEW  203 |         <script>
+ NEW  204 |             (() => {
+ NEW  205 |                 const role = document.getElementById('person_role');
+ NEW  206 |                 const type = document.getElementById('vehicle_type_id');
+ NEW  207 |                 const none = type.querySelector('option[value=""]');
+ NEW  208 |                 function syncVehicle() {
+ NEW  209 |                     none.disabled = ['Driver', 'Rider'].includes(role.value);
+ NEW  210 |                     if (none.disabled && !type.value) type.selectedIndex = 0;
+ NEW  211 |                     for (const id of ['vehicle_plate', 'vehicle_model']) {
+ NEW  212 |                         document.getElementById(id).disabled = !type.value;
+ NEW  213 |                     }
+ NEW  214 |                 }
+ NEW  215 |                 role.addEventListener('change', () => {
+ NEW  216 |                     if (role.value === 'Pedestrian') type.value = '';
+ NEW  217 |                     syncVehicle();
+ NEW  218 |                 });
+ NEW  219 |                 type.addEventListener('change', syncVehicle);
+ NEW  220 |                 syncVehicle();
+ NEW  221 |             })();
+ NEW  222 |         </script>
```

🟨 Changed · [OLD 198–198](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/patrols/show.blade.php#L198-L198) · [NEW 230–230](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/patrols/show.blade.php#L230-L230)

```diff
- OLD  198 |                 <p>The crew will see it as cancelled. A cancelled activity cannot be restarted; plan a new one instead.</p>
+ NEW  230 |                 <p>The team will see it as cancelled. A cancelled activity cannot be restarted; plan a new one instead.</p>
```

</details>

<details>
<summary>🟩 Added to module · web/resources/views/police/violations/index.blade.php · −14 / +16</summary>

🟨 Changed · [OLD 7–7](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/violations/index.blade.php#L7-L7) · [NEW 7–7](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/violations/index.blade.php#L7-L7)

```diff
- OLD    7 |                 <option value="">All offences</option>
+ NEW    7 |                 <option value="">All</option>
```

🟩 Added · [NEW 9–18](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/violations/index.blade.php#L9-L18)

```diff
+ NEW    9 |             </select>
+ NEW   10 |         </div>
+ NEW   11 |         <div class="field min-w-44">
+ NEW   12 |             <label for="source">Found during</label>
+ NEW   13 |             <select id="source" name="source" class="input">
+ NEW   14 |                 <option value="">All</option>
+ NEW   15 |                 <option value="case" @selected($source === 'case')>Accident cases</option>
+ NEW   16 |                 <option value="patrol" @selected($source === 'patrol')>Patrol</option>
+ NEW   17 |                 <option value="roadblock" @selected($source === 'roadblock')>Roadblock</option>
+ NEW   18 |                 <option value="speedtrap" @selected($source === 'speedtrap')>Speedtrap</option>
```

🟨 Changed · [OLD 14–14](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/violations/index.blade.php#L14-L14) · [NEW 24–24](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/violations/index.blade.php#L24-L24)

```diff
- OLD   14 |                 <option value="">Any outcome</option>
+ NEW   24 |                 <option value="">All</option>
```

🟥 Removed · [OLD 17–24](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/violations/index.blade.php#L17-L24)

```diff
- OLD   17 |             </select>
- OLD   18 |         </div>
- OLD   19 |         <div class="field min-w-44">
- OLD   20 |             <label for="source">Found during</label>
- OLD   21 |             <select id="source" name="source" class="input">
- OLD   22 |                 <option value="">Patrols and cases</option>
- OLD   23 |                 <option value="patrol" @selected($source === 'patrol')>Patrols and roadblocks</option>
- OLD   24 |                 <option value="case" @selected($source === 'case')>Accident cases</option>
```

🟨 Changed · [OLD 45–45](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/violations/index.blade.php#L45-L45) · [NEW 47–47](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/violations/index.blade.php#L47-L47)

```diff
- OLD   45 |                     <thead><tr><th scope="col">Violation</th><th scope="col">Offender</th><th scope="col">Date</th><th scope="col">Found during</th><th scope="col">Outcome</th><th scope="col"><span class="sr-only">Open</span></th></tr></thead>
+ NEW   47 |                     <thead><tr><th scope="col">Offender</th><th scope="col">Violation</th><th scope="col">Date</th><th scope="col">Found during</th><th scope="col">Outcome</th><th scope="col"><span class="sr-only">Open</span></th></tr></thead>
```

🟨 Changed · [OLD 49–50](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/violations/index.blade.php#L49-L50) · [NEW 51–52](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/violations/index.blade.php#L51-L52)

```diff
- OLD   49 |                             <td><span class="id">{{ $v->violation_id }}</span><span class="block min-w-40">{{ $v->violation_name }}</span></td>
- OLD   50 |                             <td class="min-w-40">{{ $v->offender_name }}@if ($v->vehicle_plate)<span class="block text-xs text-rs-muted">{{ $v->vehicle_plate }}</span>@endif</td>
+ NEW   51 |                             <td class="min-w-40">{{ $v->offender_name }}</td>
+ NEW   52 |                             <td><span class="block min-w-40">{{ $v->violation_name }}</span></td>
```

🟨 Changed · [OLD 60–60](https://github.com/weixiang44/road_safeW2/blob/f41215d/web/resources/views/police/violations/index.blade.php#L60-L60) · [NEW 62–62](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/web/resources/views/police/violations/index.blade.php#L62-L62)

```diff
- OLD   60 |                             <td class="text-right"><a href="{{ route('police.violations.show', $v->violation_id) }}" class="btn btn-outline btn-sm">Open<span class="sr-only"> {{ $v->violation_id }}</span></a></td>
+ NEW   62 |                             <td class="text-right"><a href="{{ route('police.violations.show', $v->violation_id) }}" class="btn btn-outline btn-sm">Open<span class="sr-only"> {{ $v->violation_name }} · {{ $v->offender_name }}</span></a></td>
```

</details>

<details>
<summary>🟨 Updated · ws2-kit/host-api/queries.py · −0 / +1</summary>

🟩 Added · [NEW 31–31](https://github.com/njbnzm/roadsafe_v2/blob/ebf6900e5023a4c6b5cfa85dd2e7e6253cfe9cea/ws2-kit/host-api/queries.py#L31-L31)

```diff
+ NEW   31 |             ea.activity_type,
```

</details>

## Enforcement Planning

### Planning layout and member confirmation

| File | 🟥 Old lines removed | 🟩 New lines added |
|---|---:|---:|
| [Planning view](web/resources/views/police/patrols/create.blade.php) · [Previous version](https://github.com/njbnzm/roadsafe_v2/blob/e03ddb9/web/resources/views/police/patrols/create.blade.php) | 45 | 170 |

- 🟨 **Changed** lines 2–207. Details and Team share a fixed-height row, as do Location and AI Recommendation. Added header icons and a compact map. Cards stack on small screens.
- 🟩 **Added** lines 104–149 and 211–346. Search for officers and confirm each addition by name. Cancel leaves the team unchanged. Long lists scroll inside Team.
- 🟥 **Removed** immediate assignment on dropdown selection. Latitude and longitude remain read-only and follow the map pin, including when selecting a recommended road.

### Earlier planning changes

**OLD** [c78ab05](https://github.com/njbnzm/roadsafe_v2/tree/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c) · **NEW** [587ef4b](https://github.com/njbnzm/roadsafe_v2/tree/587ef4b0a50d0999f41f2359010c9020d079e58a) · [Compare application changes](https://github.com/njbnzm/roadsafe_v2/compare/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c...587ef4b0a50d0999f41f2359010c9020d079e58a)

For the planning screen alone, replace the planning Blade file in the full Laravel site. Rebuild the site's Tailwind assets with `npm run build`. The planning screen itself requires no Hub changes.

- 🟨 **Moved Confirm plan** to the upper-right page header. It submits the same form and displays Saving... while disabled.
- 🟨 **Changed** the page title, field labels and confirmation button. Details and Team share the first row. Location and AI Recommendation share the second. Yellow headers have a dividing line.
- 🟩 **Added** a member dropdown with removal controls and a scrolling list. The leader and selected officers cannot be added twice. The form still submits `crew[]`.
- 🟨 **Changed** latitude and longitude to read-only fields filled by the map or a suggested road.
- 🟩 **Added** the model subtitle for predicted results. [DBSCAN groups locations and Random Forest predicts risk](https://github.com/weixiang44/road_safeW2/blob/bbb0d88/ai/predict_hotspots.py). The 180-day historical fallback keeps its own heading.
- 🟥 **Removed** the checkbox list, TEAMMATE.md and its links from README.md and this review. Installation steps remain in README.md.

| File | 🟥 Old lines removed | 🟩 New lines added |
|---|---:|---:|
| [README.md](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/README.md) | 2 | 0 |
| [TEAMMATE.md](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/TEAMMATE.md) | 106 | 0 |
| [web/resources/views/police/patrols/create.blade.php](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php) | 57 | 132 |

<details>
<summary>🟨 Updated · README.md · −2 / +0</summary>

🟥 Removed · [OLD 2–3](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/README.md#L2-L3)

```diff
- OLD    2 |
- OLD    3 | **Hub and website teammate** — [Use this separate checklist](TEAMMATE.md). Skip the Ubuntu steps.
```

</details>

<details>
<summary>🟥 Removed · TEAMMATE.md · −106 / +0</summary>

🟥 Removed · [OLD 1–106](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/TEAMMATE.md#L1-L106)

The original installation checklist is available at the OLD link above.

</details>

<details>
<summary>🟨 Updated · create.blade.php · −57 / +132</summary>

🟨 Changed · [OLD 1–1](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L1-L1) · [NEW 1–6](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L1-L6)

```diff
- OLD    1 | <x-layouts.portal title="Plan an activity" heading="Plan a patrol, roadblock or speed trap" subheading="Choose where and when, and who is on duty.">
+ NEW    1 | <x-layouts.portal title="Enforcement Planning" heading="Enforcement Planning" subheading="Choose where and when, and who is on duty.">
+ NEW    2 |     <style>header > div:has(> button[form="enforcement-plan"]) { margin-inline-start: auto; }</style>
+ NEW    3 |     <x-slot:actions>
+ NEW    4 |         <button type="submit" form="enforcement-plan" class="btn btn-primary"><x-lucide-calendar-plus aria-hidden="true" /><span data-label>Confirm plan</span></button>
+ NEW    5 |     </x-slot:actions>
+ NEW    6 |
```

🟨 Changed · [OLD 21–21](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L21-L21) · [NEW 26–26](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L26-L26)

```diff
- OLD   21 |     <form method="POST" action="{{ route('police.patrols.store') }}" class="grid gap-3 xl:grid-cols-[minmax(0,1.5fr)_minmax(300px,1fr)]" data-submitting="Saving..." novalidate>
+ NEW   26 |     <form id="enforcement-plan" method="POST" action="{{ route('police.patrols.store') }}" class="grid gap-3 xl:grid-cols-[minmax(0,1.5fr)_minmax(340px,1fr)]" data-submitting="Saving..." novalidate>
```

🟨 Changed · [OLD 23–25](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L23-L25) · [NEW 28–32](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L28-L32)

```diff
- OLD   23 |         <div class="grid content-start gap-3">
- OLD   24 |             <fieldset class="card grid gap-3 p-4">
- OLD   25 |                 <legend class="float-left mb-1 w-full font-display text-lg font-semibold">What and when</legend>
+ NEW   28 |         <section class="card flex min-w-0 flex-col overflow-hidden h-[34rem] sm:h-[25rem]" aria-labelledby="details-heading">
+ NEW   29 |             <header class="flex min-h-16 shrink-0 flex-col justify-center border-b border-rs-navy bg-rs-amber px-4 py-2 text-rs-navy">
+ NEW   30 |                 <h2 id="details-heading" class="font-display text-lg font-semibold">Details</h2>
+ NEW   31 |             </header>
+ NEW   32 |             <div class="min-h-0 flex-1 overflow-y-auto grid content-start gap-3 p-4">
```

🟨 Changed · [OLD 55–56](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L55-L56) · [NEW 62–63](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L62-L63)

```diff
- OLD   55 |                     <label for="description">Briefing notes</label>
- OLD   56 |                     <textarea id="description" name="description" rows="3" maxlength="500" class="input"
+ NEW   62 |                     <label for="description">Descriptions</label>
+ NEW   63 |                     <textarea id="description" name="description" rows="3" maxlength="500" class="input resize-none"
```

🟨 Changed · [OLD 59–59](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L59-L59) · [NEW 66–67](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L66-L67)

```diff
- OLD   59 |             </fieldset>
+ NEW   66 |             </div>
+ NEW   67 |         </section>
```

🟨 Changed · [OLD 61–62](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L61-L62) · [NEW 69–116](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L69-L116)

```diff
- OLD   61 |             <fieldset class="card grid gap-3 p-4">
- OLD   62 |                 <legend class="float-left mb-1 w-full font-display text-lg font-semibold">Where</legend>
+ NEW   69 |         <section class="card flex min-w-0 flex-col overflow-hidden h-[25rem]" aria-labelledby="team-heading">
+ NEW   70 |             <header class="flex min-h-16 shrink-0 flex-col justify-center border-b border-rs-navy bg-rs-amber px-4 py-2 text-rs-navy">
+ NEW   71 |                 <h2 id="team-heading" class="font-display text-lg font-semibold">Team</h2>
+ NEW   72 |             </header>
+ NEW   73 |             <div class="min-h-0 flex-1 overflow-y-auto flex flex-col gap-3 p-4">
+ NEW   74 |                 @if ($officersError)
+ NEW   75 |                     <x-db-error :message="$officersError" class="m-0" />
+ NEW   76 |                 @else
+ NEW   77 |                     <div class="field">
+ NEW   78 |                         <label for="leader">Team leader <span class="text-rs-red" aria-hidden="true">*</span></label>
+ NEW   79 |                         <select id="leader" name="leader" class="input" @error('leader') aria-invalid="true" aria-describedby="leader-error" @enderror
+ NEW   80 |                                 @error('crew') aria-invalid="true" aria-describedby="leader-error" @enderror>
+ NEW   81 |                             @foreach ($officers as $id => $name)
+ NEW   82 |                                 <option value="{{ $id }}" @selected((string) old('leader', auth()->id()) === (string) $id)>{{ $name }}</option>
+ NEW   83 |                             @endforeach
+ NEW   84 |                         </select>
+ NEW   85 |                         @error('leader') <p id="leader-error" class="field-error">{{ $message }}</p> @enderror
+ NEW   86 |                         @error('crew') <p id="leader-error" class="field-error">{{ $message }}</p> @enderror
+ NEW   87 |                     </div>
+ NEW   88 |                     <div class="field">
+ NEW   89 |                         <label for="member">Team members</label>
+ NEW   90 |                         <select id="member" class="input">
+ NEW   91 |                             <option value="">Select an officer to add</option>
+ NEW   92 |                             @foreach ($officers as $id => $name)
+ NEW   93 |                                 <option value="{{ $id }}">{{ $name }}</option>
+ NEW   94 |                             @endforeach
+ NEW   95 |                         </select>
+ NEW   96 |                     </div>
+ NEW   97 |                     <ul id="members" class="min-h-0 flex-1 overflow-y-auto" aria-label="Selected officers" aria-live="polite">
+ NEW   98 |                         @foreach ($officers as $id => $name)
+ NEW   99 |                             <li hidden>
+ NEW  100 |                                 <input type="hidden" value="{{ $id }}" @disabled(!in_array($id, (array) old('crew', [])))>
+ NEW  101 |                                 <div class="flex items-center justify-between gap-2 border-b border-rs-line py-1">
+ NEW  102 |                                     <span>{{ $name }}</span>
+ NEW  103 |                                     <button type="button" class="btn btn-sm btn-outline" aria-label="Remove {{ $name }}">Remove</button>
+ NEW  104 |                                 </div>
+ NEW  105 |                             </li>
+ NEW  106 |                         @endforeach
+ NEW  107 |                     </ul>
+ NEW  108 |                 @endif
+ NEW  109 |             </div>
+ NEW  110 |         </section>
+ NEW  111 |
+ NEW  112 |         <section class="card flex min-w-0 flex-col overflow-hidden h-[41rem] sm:h-[34rem]" aria-labelledby="location-heading">
+ NEW  113 |             <header class="flex min-h-16 shrink-0 flex-col justify-center border-b border-rs-navy bg-rs-amber px-4 py-2 text-rs-navy">
+ NEW  114 |                 <h2 id="location-heading" class="font-display text-lg font-semibold">Location</h2>
+ NEW  115 |             </header>
+ NEW  116 |             <div class="min-h-0 flex-1 overflow-y-auto grid content-start gap-3 p-4">
```

🟨 Changed · [OLD 72–72](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L72-L72) · [NEW 126–126](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L126-L126)

```diff
- OLD   72 |                         <input id="latitude" name="latitude" type="number" step="0.0000001" class="input" value="{{ old('latitude') }}"
+ NEW  126 |                         <input id="latitude" name="latitude" type="text" readonly class="input bg-rs-canvas text-rs-muted" value="{{ old('latitude') }}"
```

🟨 Changed · [OLD 78–78](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L78-L78) · [NEW 132–132](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L132-L132)

```diff
- OLD   78 |                         <input id="longitude" name="longitude" type="number" step="0.0000001" class="input" value="{{ old('longitude') }}">
+ NEW  132 |                         <input id="longitude" name="longitude" type="text" readonly class="input bg-rs-canvas text-rs-muted" value="{{ old('longitude') }}">
```

🟨 Changed · [OLD 81–82](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L81-L82) · [NEW 135–136](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L135-L136)

```diff
- OLD   81 |             </fieldset>
- OLD   82 |         </div>
+ NEW  135 |             </div>
+ NEW  136 |         </section>
```

🟨 Changed · [OLD 84–90](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L84-L90) · [NEW 138–145](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L138-L145)

```diff
- OLD   84 |         <div class="grid content-start gap-3">
- OLD   85 |             {{-- Hotspot data feeding the plan (DFD: Accident Hotspot Data, D3 to 5.0). --}}
- OLD   86 |             <section class="card" aria-labelledby="spots-heading">
- OLD   87 |                 <div class="card-head">
- OLD   88 |                     <h2 id="spots-heading">{{ $predicted->isNotEmpty() ? 'Highest predicted risk' : 'Most accidents, last 180 days' }}</h2>
- OLD   89 |
- OLD   90 |                 </div>
+ NEW  138 |         <section class="card flex min-w-0 flex-col overflow-hidden h-[34rem]" aria-labelledby="spots-heading">
+ NEW  139 |             <header class="flex min-h-16 shrink-0 flex-col justify-center border-b border-rs-navy bg-rs-amber px-4 py-2 text-rs-navy">
+ NEW  140 |                 <h2 id="spots-heading" class="font-display text-lg font-semibold">{{ $predicted->isNotEmpty() ? 'AI Recommendation' : 'Most accidents, last 180 days' }}</h2>
+ NEW  141 |                 @if ($predicted->isNotEmpty())
+ NEW  142 |                     <p class="text-xs">DBSCAN <span aria-hidden="true" class="mx-1">•</span> Random Forest Model</p>
+ NEW  143 |                 @endif
+ NEW  144 |             </header>
+ NEW  145 |             <div class="min-h-0 flex-1 overflow-y-auto">
```

🟨 Changed · [OLD 112–112](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L112-L112) · [NEW 167–168](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L167-L168)

```diff
- OLD  112 |             </section>
+ NEW  167 |             </div>
+ NEW  168 |         </section>
```

🟨 Changed · [OLD 114–145](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L114-L145) · [NEW 170–183](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L170-L183)

```diff
- OLD  114 |             <fieldset class="card grid gap-3 p-4">
- OLD  115 |                 <legend class="float-left mb-1 w-full font-display text-lg font-semibold">Crew</legend>
- OLD  116 |                 @if ($officersError)
- OLD  117 |                     <x-db-error :message="$officersError" class="m-0" />
- OLD  118 |                 @else
- OLD  119 |                     <div class="field">
- OLD  120 |                         <label for="leader">Team leader <span class="text-rs-red" aria-hidden="true">*</span></label>
- OLD  121 |                         <select id="leader" name="leader" class="input" @error('leader') aria-invalid="true" aria-describedby="leader-error" @enderror
- OLD  122 |                                 @error('crew') aria-invalid="true" aria-describedby="leader-error" @enderror>
- OLD  123 |                             @foreach ($officers as $id => $name)
- OLD  124 |                                 <option value="{{ $id }}" @selected(old('leader', auth()->id()) === $id)>{{ $name }}</option>
- OLD  125 |                             @endforeach
- OLD  126 |                         </select>
- OLD  127 |                         @error('leader') <p id="leader-error" class="field-error">{{ $message }}</p> @enderror
- OLD  128 |                         @error('crew') <p id="leader-error" class="field-error">{{ $message }}</p> @enderror
- OLD  129 |                     </div>
- OLD  130 |                     <div>
- OLD  131 |                         <p class="text-sm font-semibold">Other officers</p>
- OLD  132 |                         <ul class="mt-1 grid gap-1">
- OLD  133 |                             @foreach ($officers as $id => $name)
- OLD  134 |                                 <li>
- OLD  135 |                                     <label for="crew-{{ $id }}" class="flex min-h-11 items-center gap-2.5">
- OLD  136 |                                         <input id="crew-{{ $id }}" type="checkbox" name="crew[]" value="{{ $id }}" class="size-5 accent-rs-navy"
- OLD  137 |                                                @checked(in_array($id, old('crew', []), true))>
- OLD  138 |                                         {{ $name }}
- OLD  139 |                                     </label>
- OLD  140 |                                 </li>
- OLD  141 |                             @endforeach
- OLD  142 |                         </ul>
- OLD  143 |                     </div>
- OLD  144 |                 @endif
- OLD  145 |             </fieldset>
+ NEW  170 |     </form>
+ NEW  171 |     <script>
+ NEW  172 |         (() => {
+ NEW  173 |             // The portal header sits outside the form, beyond the shared submit handler.
+ NEW  174 |             const form = document.getElementById('enforcement-plan');
+ NEW  175 |             const confirmPlan = document.querySelector('button[form="enforcement-plan"]');
+ NEW  176 |             form.addEventListener('submit', () => {
+ NEW  177 |                 confirmPlan.disabled = true;
+ NEW  178 |                 confirmPlan.querySelector('[data-label]').textContent = form.dataset.submitting;
+ NEW  179 |             });
+ NEW  180 |             window.addEventListener('pageshow', () => {
+ NEW  181 |                 confirmPlan.disabled = false;
+ NEW  182 |                 confirmPlan.querySelector('[data-label]').textContent = 'Confirm plan';
+ NEW  183 |             });
```

🟨 Changed · [OLD 147–149](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L147-L149) · [NEW 185–224](https://github.com/njbnzm/roadsafe_v2/blob/587ef4b0a50d0999f41f2359010c9020d079e58a/web/resources/views/police/patrols/create.blade.php#L185-L224)

```diff
- OLD  147 |             <button type="submit" class="btn btn-primary w-full"><x-lucide-calendar-plus aria-hidden="true" /><span data-label>Plan this activity</span></button>
- OLD  148 |         </div>
- OLD  149 |     </form>
+ NEW  185 |             const picker = document.getElementById('member');
+ NEW  186 |             if (!picker) return;
+ NEW  187 |             const leader = document.getElementById('leader');
+ NEW  188 |             const list = document.getElementById('members');
+ NEW  189 |             const rows = new Map([...list.querySelectorAll('input')].map(input => [input.value, input]));
+ NEW  190 |
+ NEW  191 |             function refresh() {
+ NEW  192 |                 for (const option of picker.options) {
+ NEW  193 |                     if (!option.value) continue;
+ NEW  194 |                     const input = rows.get(option.value);
+ NEW  195 |                     const isLeader = option.value === leader.value;
+ NEW  196 |                     if (isLeader) input.disabled = true;
+ NEW  197 |                     // The shared checkbox handler targets named crew inputs. Leave unused rows unnamed.
+ NEW  198 |                     if (input.disabled) input.removeAttribute('name');
+ NEW  199 |                     else input.name = 'crew[]';
+ NEW  200 |                     input.closest('li').hidden = input.disabled;
+ NEW  201 |                     option.disabled = isLeader || !input.disabled;
+ NEW  202 |                 }
+ NEW  203 |                 picker.value = '';
+ NEW  204 |             }
+ NEW  205 |
+ NEW  206 |             picker.addEventListener('change', () => {
+ NEW  207 |                 const input = rows.get(picker.value);
+ NEW  208 |                 if (!input) return;
+ NEW  209 |                 input.disabled = false;
+ NEW  210 |                 list.append(input.closest('li'));
+ NEW  211 |                 refresh();
+ NEW  212 |                 list.scrollTop = list.scrollHeight;
+ NEW  213 |             });
+ NEW  214 |             list.addEventListener('click', event => {
+ NEW  215 |                 const button = event.target.closest('button');
+ NEW  216 |                 if (!button) return;
+ NEW  217 |                 button.closest('li').querySelector('input').disabled = true;
+ NEW  218 |                 refresh();
+ NEW  219 |                 picker.focus();
+ NEW  220 |             });
+ NEW  221 |             leader.addEventListener('change', refresh);
+ NEW  222 |             refresh();
+ NEW  223 |         })();
+ NEW  224 |     </script>
```

</details>
