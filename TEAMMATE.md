# RoadSafe Melaka • Hub and website setup

[Hub laptop](#2-hub-laptop) · [Laravel server](#3-laravel-server) · [Activation](#4-activation) · [Website checks](#5-website-checks) · [Troubleshooting](#6-troubleshooting)

| Where | Your task |
|---|---|
| **Hub laptop** | Replace two Python files in `ws2-kit/host-api`. |
| **Website server** | Merge seven Laravel files, check the patrol form and enable one setting. |
| **Browser** | Test a patrol and a violation with Najib. |

> [!IMPORTANT]
> Najib handles PostgreSQL and backups. Skip the `database` folder. Coordinate the Hub and Laravel update with him so the website sends the officer ID when the updated Hub starts accepting requests.

## 1. Before you start

- [ ] Download [the repository](https://github.com/njbnzm/roadsafe_v2) using **Code → Download ZIP**. Extract it once so both systems use matching files.
- [ ] Save private copies of the existing Hub, website and configuration outside the public website folder.
- [ ] Check for teammate edits since the original shared files. Merge newer edits before replacing anything. [Review the colour-coded changes](CHANGES.md).
- [ ] Rehearse with a staging website, test Hub, test databases and test storage.
- [ ] Confirm the database upgrade is ready with Najib. Agree on a time to pause enforcement writes for the update.

## 2. Hub laptop

Stop the Hub. Open the existing **`ws2-kit/host-api`** folder in File Explorer and replace these two files together.

| File | What it does |
|---|---|
| [main.py](ws2-kit/host-api/main.py) | Checks the officer ID and handles procedure results. |
| [queries.py](ws2-kit/host-api/queries.py) | Calls the eight PostgreSQL procedures. |

Keep the existing `.env`, `requirements.txt`, launcher and Python environment. Leave the Hub stopped until [activation](#4-activation).

## 3. Laravel server

Find the existing website folder containing `artisan` and `composer.json`. Copy or merge each file from the downloaded `web` folder into the matching path below. Use the outer `app` folder. Leave `app/app` and the rest of the website intact.

### Required files

| Destination inside the website | Purpose |
|---|---|
| [config/enforcement.php](web/config/enforcement.php) | Reads the setting that enables the officer ID. |
| [app/Services/HubApiService.php](web/app/Services/HubApiService.php) | Sends the signed-in officer’s ID to the Hub. |
| [app/Http/Controllers/Police/PatrolController.php](web/app/Http/Controllers/Police/PatrolController.php) | Handles patrol and crew changes. |
| [app/Http/Controllers/Police/ViolationController.php](web/app/Http/Controllers/Police/ViolationController.php) | Handles violations, evidence and outcomes. |
| [app/Http/Controllers/Police/DashboardController.php](web/app/Http/Controllers/Police/DashboardController.php) | Displays patrol results and reports connection failures. |
| [app/Support/Backups.php](web/app/Support/Backups.php) | Protects enforcement data during website JSON recovery. |
| [resources/views/it/backups.blade.php](web/resources/views/it/backups.blade.php) | Explains the recovery exception on the IT page. |

### Check before copying

| File | When to copy |
|---|---|
| [resources/views/police/patrols/create.blade.php](web/resources/views/police/patrols/create.blade.php) | **If missing.** Keep an existing compatible patrol form. |
| [tests/Feature/EnforcementHubTest.php](web/tests/Feature/EnforcementHubTest.php) | **Optional on staging.** Skip on the live server. |

## 4. Activation

**On the Laravel server**, confirm the private `.env` points to the intended Hub URL and API key. Add or update this line once in Laravel’s `.env`.

```dotenv
ENFORCEMENT_PROCEDURE_CONTRACT=true
```

In the folder containing `artisan`, run both commands. If you lack terminal access, ask the hosting administrator to clear these caches.

```bash
php artisan config:clear
php artisan view:clear
```

Restart long-running Laravel workers. **On the Hub laptop**, start the usual launcher and tunnel. Check for startup errors before allowing users back.

<details>
<summary>Optional staging test with EnforcementHubTest.php</summary>

Run this in the Laravel folder if you copied the test file.

```bash
php artisan test --filter=EnforcementHubTest
```

This test simulates Hub responses. Use the browser checks below to verify the actual connection.

</details>

## 5. Website checks

Sign in **on staging** as an active police officer.

- [ ] Load the dashboard, open the planning form and create a patrol.
- [ ] Start the patrol. Add and remove a crew member and check the leader.
- [ ] Record patrol and case violations. Upload evidence and reopen it.
- [ ] Record an outcome, complete the patrol and refresh the details.
- [ ] Check the IT audit page and the enforcement warning on the restore page. Leave the restore button untouched.
- [ ] Give Najib the record IDs and time so he can check the PostgreSQL audit. The IT page shows separate website history.

> [!TIP]
> **Going live** · Repeat steps 1–4 with the live settings after staging passes. Verify the screens and one authorized transaction with Najib before reopening normal writes. Keep dummy records off the live site.

## 6. Troubleshooting

| Problem | What to do |
|---|---|
| Hub reports a missing `actor_id` | Check `config/enforcement.php`, the Laravel flag and the configuration cache. |
| A request times out | Check whether the record or upload already exists before retrying. |
| The update needs to be reversed | Pause writes. Restore both Hub files and the matching Laravel files and settings together. Clear both caches and restart the services. Ask Najib to verify ID generation before reopening writes with the old Hub. |
