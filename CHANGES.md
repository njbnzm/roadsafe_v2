# RoadSafe • Code review

[Enforcement Planning](#enforcement-planning) · [Hub](#hub) · [Laravel website](#laravel-website) · [PostgreSQL and backup scripts](#postgresql)

## Enforcement Planning

**OLD** [c78ab05](https://github.com/njbnzm/roadsafe_v2/tree/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c) · **NEW** [41fb75f](https://github.com/njbnzm/roadsafe_v2/tree/41fb75f45e479c39647132a8a393e3d2882c2b82) · [Compare application changes](https://github.com/njbnzm/roadsafe_v2/compare/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c...41fb75f45e479c39647132a8a393e3d2882c2b82)

Only the planning Blade file needs replacing in the full Laravel site. Rebuild the site's Tailwind assets with `npm run build`. The Hub, database and shared map script are unchanged.

- 🟨 **Changed** the page title, field labels and confirmation button. Details and Team share the first row. Location and AI Recommendation share the second. Yellow headers have a dividing line.
- 🟩 **Added** a member dropdown with removal controls and a scrolling list. The leader and selected officers cannot be added twice. The form still submits `crew[]`.
- 🟨 **Changed** latitude and longitude to read-only fields filled by the map or a suggested road.
- 🟩 **Added** the model subtitle for predicted results. [DBSCAN groups locations and Random Forest predicts risk](https://github.com/weixiang44/road_safeW2/blob/bbb0d88/ai/predict_hotspots.py). The 180-day historical fallback keeps its own heading.
- 🟥 **Removed** the checkbox list, TEAMMATE.md and its links from README.md and this review. Installation steps remain in README.md.

| File | 🟥 Old lines removed | 🟩 New lines added |
|---|---:|---:|
| [README.md](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/README.md) | 2 | 0 |
| [TEAMMATE.md](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/TEAMMATE.md) | 106 | 0 |
| [web/resources/views/police/patrols/create.blade.php](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php) | 57 | 116 |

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
<summary>🟨 Updated · create.blade.php · −57 / +116</summary>

🟨 Changed · [OLD 1–1](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L1-L1) · [NEW 1–1](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L1-L1)

```diff
- OLD    1 | <x-layouts.portal title="Plan an activity" heading="Plan a patrol, roadblock or speed trap" subheading="Choose where and when, and who is on duty.">
+ NEW    1 | <x-layouts.portal title="Enforcement Planning" heading="Enforcement Planning" subheading="Choose where and when, and who is on duty.">
```

🟨 Changed · [OLD 21–21](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L21-L21) · [NEW 21–21](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L21-L21)

```diff
- OLD   21 |     <form method="POST" action="{{ route('police.patrols.store') }}" class="grid gap-3 xl:grid-cols-[minmax(0,1.5fr)_minmax(300px,1fr)]" data-submitting="Saving..." novalidate>
+ NEW   21 |     <form method="POST" action="{{ route('police.patrols.store') }}" class="grid gap-3 xl:grid-cols-[minmax(0,1.5fr)_minmax(340px,1fr)]" data-submitting="Saving..." novalidate>
```

🟨 Changed · [OLD 23–25](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L23-L25) · [NEW 23–27](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L23-L27)

```diff
- OLD   23 |         <div class="grid content-start gap-3">
- OLD   24 |             <fieldset class="card grid gap-3 p-4">
- OLD   25 |                 <legend class="float-left mb-1 w-full font-display text-lg font-semibold">What and when</legend>
+ NEW   23 |         <section class="card flex min-w-0 flex-col overflow-hidden h-[34rem] sm:h-[25rem]" aria-labelledby="details-heading">
+ NEW   24 |             <header class="flex min-h-16 shrink-0 flex-col justify-center border-b border-rs-navy bg-rs-amber px-4 py-2 text-rs-navy">
+ NEW   25 |                 <h2 id="details-heading" class="font-display text-lg font-semibold">Details</h2>
+ NEW   26 |             </header>
+ NEW   27 |             <div class="min-h-0 flex-1 overflow-y-auto grid content-start gap-3 p-4">
```

🟨 Changed · [OLD 55–56](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L55-L56) · [NEW 57–58](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L57-L58)

```diff
- OLD   55 |                     <label for="description">Briefing notes</label>
- OLD   56 |                     <textarea id="description" name="description" rows="3" maxlength="500" class="input"
+ NEW   57 |                     <label for="description">Descriptions</label>
+ NEW   58 |                     <textarea id="description" name="description" rows="3" maxlength="500" class="input resize-none"
```

🟨 Changed · [OLD 59–59](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L59-L59) · [NEW 61–62](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L61-L62)

```diff
- OLD   59 |             </fieldset>
+ NEW   61 |             </div>
+ NEW   62 |         </section>
```

🟨 Changed · [OLD 61–62](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L61-L62) · [NEW 64–111](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L64-L111)

```diff
- OLD   61 |             <fieldset class="card grid gap-3 p-4">
- OLD   62 |                 <legend class="float-left mb-1 w-full font-display text-lg font-semibold">Where</legend>
+ NEW   64 |         <section class="card flex min-w-0 flex-col overflow-hidden h-[25rem]" aria-labelledby="team-heading">
+ NEW   65 |             <header class="flex min-h-16 shrink-0 flex-col justify-center border-b border-rs-navy bg-rs-amber px-4 py-2 text-rs-navy">
+ NEW   66 |                 <h2 id="team-heading" class="font-display text-lg font-semibold">Team</h2>
+ NEW   67 |             </header>
+ NEW   68 |             <div class="min-h-0 flex-1 overflow-y-auto flex flex-col gap-3 p-4">
+ NEW   69 |                 @if ($officersError)
+ NEW   70 |                     <x-db-error :message="$officersError" class="m-0" />
+ NEW   71 |                 @else
+ NEW   72 |                     <div class="field">
+ NEW   73 |                         <label for="leader">Team leader <span class="text-rs-red" aria-hidden="true">*</span></label>
+ NEW   74 |                         <select id="leader" name="leader" class="input" @error('leader') aria-invalid="true" aria-describedby="leader-error" @enderror
+ NEW   75 |                                 @error('crew') aria-invalid="true" aria-describedby="leader-error" @enderror>
+ NEW   76 |                             @foreach ($officers as $id => $name)
+ NEW   77 |                                 <option value="{{ $id }}" @selected((string) old('leader', auth()->id()) === (string) $id)>{{ $name }}</option>
+ NEW   78 |                             @endforeach
+ NEW   79 |                         </select>
+ NEW   80 |                         @error('leader') <p id="leader-error" class="field-error">{{ $message }}</p> @enderror
+ NEW   81 |                         @error('crew') <p id="leader-error" class="field-error">{{ $message }}</p> @enderror
+ NEW   82 |                     </div>
+ NEW   83 |                     <div class="field">
+ NEW   84 |                         <label for="member">Team members</label>
+ NEW   85 |                         <select id="member" class="input">
+ NEW   86 |                             <option value="">Select an officer to add</option>
+ NEW   87 |                             @foreach ($officers as $id => $name)
+ NEW   88 |                                 <option value="{{ $id }}">{{ $name }}</option>
+ NEW   89 |                             @endforeach
+ NEW   90 |                         </select>
+ NEW   91 |                     </div>
+ NEW   92 |                     <ul id="members" class="min-h-0 flex-1 overflow-y-auto" aria-label="Selected officers" aria-live="polite">
+ NEW   93 |                         @foreach ($officers as $id => $name)
+ NEW   94 |                             <li hidden>
+ NEW   95 |                                 <input type="hidden" value="{{ $id }}" @disabled(!in_array($id, (array) old('crew', [])))>
+ NEW   96 |                                 <div class="flex items-center justify-between gap-2 border-b border-rs-line py-1">
+ NEW   97 |                                     <span>{{ $name }}</span>
+ NEW   98 |                                     <button type="button" class="btn btn-sm btn-outline" aria-label="Remove {{ $name }}">Remove</button>
+ NEW   99 |                                 </div>
+ NEW  100 |                             </li>
+ NEW  101 |                         @endforeach
+ NEW  102 |                     </ul>
+ NEW  103 |                 @endif
+ NEW  104 |             </div>
+ NEW  105 |         </section>
+ NEW  106 |
+ NEW  107 |         <section class="card flex min-w-0 flex-col overflow-hidden h-[41rem] sm:h-[34rem]" aria-labelledby="location-heading">
+ NEW  108 |             <header class="flex min-h-16 shrink-0 flex-col justify-center border-b border-rs-navy bg-rs-amber px-4 py-2 text-rs-navy">
+ NEW  109 |                 <h2 id="location-heading" class="font-display text-lg font-semibold">Location</h2>
+ NEW  110 |             </header>
+ NEW  111 |             <div class="min-h-0 flex-1 overflow-y-auto grid content-start gap-3 p-4">
```

🟨 Changed · [OLD 72–72](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L72-L72) · [NEW 121–121](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L121-L121)

```diff
- OLD   72 |                         <input id="latitude" name="latitude" type="number" step="0.0000001" class="input" value="{{ old('latitude') }}"
+ NEW  121 |                         <input id="latitude" name="latitude" type="text" readonly class="input bg-rs-canvas text-rs-muted" value="{{ old('latitude') }}"
```

🟨 Changed · [OLD 78–78](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L78-L78) · [NEW 127–127](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L127-L127)

```diff
- OLD   78 |                         <input id="longitude" name="longitude" type="number" step="0.0000001" class="input" value="{{ old('longitude') }}">
+ NEW  127 |                         <input id="longitude" name="longitude" type="text" readonly class="input bg-rs-canvas text-rs-muted" value="{{ old('longitude') }}">
```

🟨 Changed · [OLD 81–82](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L81-L82) · [NEW 130–131](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L130-L131)

```diff
- OLD   81 |             </fieldset>
- OLD   82 |         </div>
+ NEW  130 |             </div>
+ NEW  131 |         </section>
```

🟨 Changed · [OLD 84–90](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L84-L90) · [NEW 133–140](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L133-L140)

```diff
- OLD   84 |         <div class="grid content-start gap-3">
- OLD   85 |             {{-- Hotspot data feeding the plan (DFD: Accident Hotspot Data, D3 to 5.0). --}}
- OLD   86 |             <section class="card" aria-labelledby="spots-heading">
- OLD   87 |                 <div class="card-head">
- OLD   88 |                     <h2 id="spots-heading">{{ $predicted->isNotEmpty() ? 'Highest predicted risk' : 'Most accidents, last 180 days' }}</h2>
- OLD   89 |
- OLD   90 |                 </div>
+ NEW  133 |         <section class="card flex min-w-0 flex-col overflow-hidden h-[34rem]" aria-labelledby="spots-heading">
+ NEW  134 |             <header class="flex min-h-16 shrink-0 flex-col justify-center border-b border-rs-navy bg-rs-amber px-4 py-2 text-rs-navy">
+ NEW  135 |                 <h2 id="spots-heading" class="font-display text-lg font-semibold">{{ $predicted->isNotEmpty() ? 'AI Recommendation' : 'Most accidents, last 180 days' }}</h2>
+ NEW  136 |                 @if ($predicted->isNotEmpty())
+ NEW  137 |                     <p class="text-xs">DBSCAN <span aria-hidden="true" class="mx-1">•</span> Random Forest Model</p>
+ NEW  138 |                 @endif
+ NEW  139 |             </header>
+ NEW  140 |             <div class="min-h-0 flex-1 overflow-y-auto">
```

🟨 Changed · [OLD 112–112](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L112-L112) · [NEW 162–163](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L162-L163)

```diff
- OLD  112 |             </section>
+ NEW  162 |             </div>
+ NEW  163 |         </section>
```

🟨 Changed · [OLD 114–145](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L114-L145) · [NEW 165–173](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L165-L173)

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
+ NEW  165 |         <button type="submit" class="btn btn-primary w-full xl:col-start-2"><x-lucide-calendar-plus aria-hidden="true" /><span data-label>Confirm plan</span></button>
+ NEW  166 |     </form>
+ NEW  167 |     <script>
+ NEW  168 |         (() => {
+ NEW  169 |             const picker = document.getElementById('member');
+ NEW  170 |             if (!picker) return;
+ NEW  171 |             const leader = document.getElementById('leader');
+ NEW  172 |             const list = document.getElementById('members');
+ NEW  173 |             const rows = new Map([...list.querySelectorAll('input')].map(input => [input.value, input]));
```

🟨 Changed · [OLD 147–149](https://github.com/njbnzm/roadsafe_v2/blob/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c/web/resources/views/police/patrols/create.blade.php#L147-L149) · [NEW 175–208](https://github.com/njbnzm/roadsafe_v2/blob/41fb75f45e479c39647132a8a393e3d2882c2b82/web/resources/views/police/patrols/create.blade.php#L175-L208)

```diff
- OLD  147 |             <button type="submit" class="btn btn-primary w-full"><x-lucide-calendar-plus aria-hidden="true" /><span data-label>Plan this activity</span></button>
- OLD  148 |         </div>
- OLD  149 |     </form>
+ NEW  175 |             function refresh() {
+ NEW  176 |                 for (const option of picker.options) {
+ NEW  177 |                     if (!option.value) continue;
+ NEW  178 |                     const input = rows.get(option.value);
+ NEW  179 |                     const isLeader = option.value === leader.value;
+ NEW  180 |                     if (isLeader) input.disabled = true;
+ NEW  181 |                     // The shared checkbox handler targets named crew inputs. Leave unused rows unnamed.
+ NEW  182 |                     if (input.disabled) input.removeAttribute('name');
+ NEW  183 |                     else input.name = 'crew[]';
+ NEW  184 |                     input.closest('li').hidden = input.disabled;
+ NEW  185 |                     option.disabled = isLeader || !input.disabled;
+ NEW  186 |                 }
+ NEW  187 |                 picker.value = '';
+ NEW  188 |             }
+ NEW  189 |
+ NEW  190 |             picker.addEventListener('change', () => {
+ NEW  191 |                 const input = rows.get(picker.value);
+ NEW  192 |                 if (!input) return;
+ NEW  193 |                 input.disabled = false;
+ NEW  194 |                 list.append(input.closest('li'));
+ NEW  195 |                 refresh();
+ NEW  196 |                 list.scrollTop = list.scrollHeight;
+ NEW  197 |             });
+ NEW  198 |             list.addEventListener('click', event => {
+ NEW  199 |                 const button = event.target.closest('button');
+ NEW  200 |                 if (!button) return;
+ NEW  201 |                 button.closest('li').querySelector('input').disabled = true;
+ NEW  202 |                 refresh();
+ NEW  203 |                 picker.focus();
+ NEW  204 |             });
+ NEW  205 |             leader.addEventListener('change', refresh);
+ NEW  206 |             refresh();
+ NEW  207 |         })();
+ NEW  208 |     </script>
```

</details>

## Previous review

The sections below compare the original WS2 Live Query Kit and Drive web folder with commit 1226f15.

## Hub

| File | 🟥 Old lines removed | 🟩 New lines added |
|---|---:|---:|
| [main.py](ws2-kit/host-api/main.py) | 9 | 77 |
| [queries.py](ws2-kit/host-api/queries.py) | 259 | 26 |

<details>
<summary>🟨 Updated · main.py · −9 / +77</summary>

[ws2-kit/host-api/main.py](ws2-kit/host-api/main.py)

Validates the signed-in officer ID, decodes inputs and handles procedure results and errors for pg writes.

🟩 Added · [NEW 25–25](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/main.py#L25-L25)

```diff
+ NEW   25 | import json
```

🟩 Added · [NEW 307–365](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/main.py#L307-L365)

```diff
+ NEW  307 | # RoadSafe DB5 — validate the acting officer and handle PostgreSQL CALL results.
+ NEW  308 | def bind_enforcement(spec, data):
+ NEW  309 |     # The shared API key authenticates the calling application, not the officer.
+ NEW  310 |     actor = data.get("actor_id")
+ NEW  311 |     if not isinstance(actor, str) or not actor.strip() or len(actor) > 20:
+ NEW  312 |         raise HTTPException(400, "Authenticated actor_id required")
+ NEW  313 |     for key in ("planner_id", "recorded_by_traffic_police_id"):
+ NEW  314 |         if data.get(key, actor) != actor:
+ NEW  315 |             raise HTTPException(400, "Officer mismatch")
+ NEW  316 |     if data.get("check_violation_id", data.get("violation_id")) != data.get("violation_id"):
+ NEW  317 |         raise HTTPException(400, "Violation mismatch")
+ NEW  318 |     if data.get("outcome_status", "Pending") != "Pending":
+ NEW  319 |         raise HTTPException(400, "Expected Pending")
+ NEW  320 |     values = pick_params(spec, data)
+ NEW  321 |     for i, field in enumerate(spec["params"]):
+ NEW  322 |         if field in ("description_json", "crew_json"):
+ NEW  323 |             try:
+ NEW  324 |                 value = json.loads(values[i])
+ NEW  325 |             except (ValueError, TypeError):
+ NEW  326 |                 raise HTTPException(400, "Invalid " + field) from None
+ NEW  327 |             if field == "crew_json":
+ NEW  328 |                 if not isinstance(value, list) or not value or not all(
+ NEW  329 |                     isinstance(x, str) and x.strip() and len(x) <= 20 for x in value
+ NEW  330 |                 ) or len(set(value)) != len(value):
+ NEW  331 |                     raise HTTPException(400, "Expected distinct crew IDs")
+ NEW  332 |             elif value is not None and not isinstance(value, str):
+ NEW  333 |                 raise HTTPException(400, "Expected text or null")
+ NEW  334 |             values[i] = value
+ NEW  335 |         elif isinstance(values[i], (dict, list, bool)):
+ NEW  336 |             raise HTTPException(400, "Invalid " + field)
+ NEW  337 |     return values
+ NEW  338 |
+ NEW  339 |
+ NEW  340 | def execute_enforcement(conn, spec, params, name, driver_sql):
+ NEW  341 |     try:
+ NEW  342 |         with conn.cursor() as cur:
+ NEW  343 |             cur.execute("SET LOCAL TIME ZONE 'Asia/Kuala_Lumpur'")
+ NEW  344 |             cur.execute(driver_sql, params)
+ NEW  345 |             if cur.description:
+ NEW  346 |                 result = cur.fetchone()[0]
+ NEW  347 |                 if not isinstance(result, str) or not result:
+ NEW  348 |                     raise ValueError("Expected procedure output ID")
+ NEW  349 |             else:
+ NEW  350 |                 result = {"add_enforcement_crew": params[2],
+ NEW  351 |                           "remove_enforcement_crew": "removed"}.get(name)
+ NEW  352 |         # CALL rowcount is unreliable for procedures without OUT parameters.
+ NEW  353 |         return 1, result
+ NEW  354 |     except Exception as exc:
+ NEW  355 |         conn.rollback()
+ NEW  356 |         code = getattr(exc, "pgcode", None)
+ NEW  357 |         if name == "add_enforcement_crew" and code == "RS001":
+ NEW  358 |             return 0, None
+ NEW  359 |         if name == "remove_enforcement_crew" and code in ("RS002", "RS003"):
+ NEW  360 |             return 0, "not_found" if code == "RS002" else "last_officer"
+ NEW  361 |         if name == "update_enforcement_activity_status" and code == "P0001":
+ NEW  362 |             return 0, None
+ NEW  363 |         raise
+ NEW  364 |
+ NEW  365 |
```

🟨 Changed · OLD 314–314 · [NEW 374–375](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/main.py#L374-L375)

```diff
- OLD  314 |     params = pick_params(spec, data)
+ NEW  374 |     params = (bind_enforcement(spec, data)
+ NEW  375 |               if source == "pg" else pick_params(spec, data))
```

🟨 Changed · OLD 321–322 · [NEW 382–388](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/main.py#L382-L388)

```diff
- OLD  321 |         cur = conn.cursor()
- OLD  322 |         cur.execute(to_driver_sql(src, spec["sql"]), params)
+ NEW  382 |         # RoadSafe DB5 — other sources keep their original cursor handling.
+ NEW  383 |         if source == "pg":
+ NEW  384 |             affected, returned = execute_enforcement(
+ NEW  385 |                 conn, spec, params, name, to_driver_sql(src, spec["sql"]))
+ NEW  386 |         else:
+ NEW  387 |             cur = conn.cursor()
+ NEW  388 |             cur.execute(to_driver_sql(src, spec["sql"]), params)
```

🟨 Changed · OLD 324–324 · [NEW 390–390](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/main.py#L390-L390)

```diff
- OLD  324 |         affected = cur.rowcount
+ NEW  390 |             affected = cur.rowcount
```

🟨 Changed · OLD 326–330 · [NEW 392–396](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/main.py#L392-L396)

```diff
- OLD  326 | # Read the result when the SQL statement uses RETURNING.
- OLD  327 |         if cur.description:
- OLD  328 |             row = cur.fetchone()
- OLD  329 |             if row:
- OLD  330 |                 returned = row[0]
+ NEW  392 |             # Read the result when the SQL statement uses RETURNING.
+ NEW  393 |             if cur.description:
+ NEW  394 |                 row = cur.fetchone()
+ NEW  395 |                 if row:
+ NEW  396 |                     returned = row[0]
```

🟩 Added · [NEW 409–410](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/main.py#L409-L410)

```diff
+ NEW  409 |         if source == "pg":
+ NEW  410 |             raise HTTPException(502, "Enforcement action failed. Check records before retrying.") from None
```

</details>

<details>
<summary>🟨 Updated · queries.py · −259 / +26</summary>

[ws2-kit/host-api/queries.py](ws2-kit/host-api/queries.py)

Replaces inline pg writes with eight CALL statements. Read queries and other members’ action definitions stay the same.

🟩 Added · [NEW 867–867](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/queries.py#L867-L867)

```diff
+ NEW  867 |     # RoadSafe DB5 — pass the acting officer first in every procedure call.
```

🟩 Added · [NEW 869–872](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/queries.py#L869-L872)

```diff
+ NEW  869 |         "plan_enforcement_activity": {
+ NEW  870 |             "sql": "CALL public.sp_plan_enforcement_activity(?, ?, ?, ?::timestamp, ?::timestamp, ?::numeric, ?::numeric, ?, ?::text[], NULL)",
+ NEW  871 |             "params": ['actor_id', 'activity_name', 'activity_type', 'start_time', 'end_time', 'latitude', 'longitude', 'description_json', 'crew_json'],
+ NEW  872 |         },
```

🟨 Changed · OLD 869–884 · [NEW 874–883](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/queries.py#L874-L883)

```diff
- OLD  869 |             "sql": """
- OLD  870 |                 UPDATE enforcement_activity
- OLD  871 |                 SET
- OLD  872 |                     status = ?,
- OLD  873 |                     start_time = ?,
- OLD  874 |                     end_time = ?
- OLD  875 |                 WHERE activity_id = ?
- OLD  876 |                   AND status = ?
- OLD  877 |             """,
- OLD  878 |             "params": [
- OLD  879 |                 "status",
- OLD  880 |                 "start_time",
- OLD  881 |                 "end_time",
- OLD  882 |                 "activity_id",
- OLD  883 |                 "current_status",
- OLD  884 |             ],
+ NEW  874 |             "sql": "CALL public.sp_update_enforcement_activity_status(?, ?, ?, ?, ?::timestamp, ?::timestamp)",
+ NEW  875 |             "params": ['actor_id', 'activity_id', 'status', 'current_status', 'start_time', 'end_time'],
+ NEW  876 |         },
+ NEW  877 |         "add_enforcement_crew": {
+ NEW  878 |             "sql": "CALL public.sp_add_enforcement_crew(?, ?, ?, ?)",
+ NEW  879 |             "params": ['actor_id', 'activity_id', 'officer_id', 'role'],
+ NEW  880 |         },
+ NEW  881 |         "remove_enforcement_crew": {
+ NEW  882 |             "sql": "CALL public.sp_remove_enforcement_crew(?, ?, ?)",
+ NEW  883 |             "params": ['actor_id', 'activity_id', 'officer_id'],
```

🟨 Changed · OLD 887–913 · [NEW 886–887](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/queries.py#L886-L887)

```diff
- OLD  887 |             "sql": """
- OLD  888 |                 LOCK TABLE traffic_violation IN SHARE ROW EXCLUSIVE MODE;
- OLD  889 |
- OLD  890 |                 WITH next_id AS (
- OLD  891 |                     SELECT COALESCE(
- OLD  892 |                         MAX(SUBSTRING(violation_id FROM 4)::bigint), 0
- OLD  893 |                     ) + 1 AS number
- OLD  894 |                     FROM traffic_violation
- OLD  895 |                     WHERE violation_id ~ '^VIO[0-9]+$'
- OLD  896 |                 )
- OLD  897 |                 INSERT INTO traffic_violation (
- OLD  898 |                     violation_id, case_id, violation_type_id, identity_id,
- OLD  899 |                     activity_id, violation_date, description
- OLD  900 |                 )
- OLD  901 |                 SELECT
- OLD  902 |                     'VIO' || LPAD(number::text, GREATEST(4, LENGTH(number::text)), '0'),
- OLD  903 |                     NULL, ?, ?, ?, ?, (?::jsonb #>> '{}')
- OLD  904 |                 FROM next_id
- OLD  905 |                 RETURNING violation_id;
- OLD  906 |             """,
- OLD  907 |             "params": [
- OLD  908 |                 "violation_type_id",
- OLD  909 |                 "identity_id",
- OLD  910 |                 "activity_id",
- OLD  911 |                 "violation_date",
- OLD  912 |                 "description_json",
- OLD  913 |             ],
+ NEW  886 |             "sql": "CALL public.sp_record_patrol_violation(?, ?, ?, ?, ?::timestamp, ?, NULL)",
+ NEW  887 |             "params": ['actor_id', 'activity_id', 'violation_type_id', 'identity_id', 'violation_date', 'description_json'],
```

🟨 Changed · OLD 915–1028 · [NEW 889–891](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/queries.py#L889-L891)

```diff
- OLD  915 | "record_enforcement_outcome": {
- OLD  916 |     "sql": """
- OLD  917 |         INSERT INTO enforcement_outcome (
- OLD  918 |             outcome_id,
- OLD  919 |             outcome_type,
- OLD  920 |             outcome_status,
- OLD  921 |             outcome_date,
- OLD  922 |             recorded_by_traffic_police_id,
- OLD  923 |             violation_id,
- OLD  924 |             description
- OLD  925 |         )
- OLD  926 |         SELECT
- OLD  927 |             'OUT' || LPAD(
- OLD  928 |                 (COALESCE(MAX(
- OLD  929 |                     CAST(SUBSTRING(outcome_id FROM 4) AS INTEGER)
- OLD  930 |                 ), 0) + 1)::TEXT,
- OLD  931 |                 4,
- OLD  932 |                 '0'
- OLD  933 |             ),
- OLD  934 |             ?,
- OLD  935 |             ?,
- OLD  936 |             ?,
- OLD  937 |             ?,
- OLD  938 |             ?,
- OLD  939 |             (?::jsonb #>> '{}')
- OLD  940 |         FROM enforcement_outcome
- OLD  941 |         WHERE EXISTS (
- OLD  942 |             SELECT 1
- OLD  943 |             FROM traffic_violation
- OLD  944 |             WHERE violation_id = ?
- OLD  945 |         )
- OLD  946 |         RETURNING outcome_id
- OLD  947 |     """,
- OLD  948 |     "params": [
- OLD  949 |         "outcome_type",
- OLD  950 |         "outcome_status",
- OLD  951 |         "outcome_date",
- OLD  952 |         "recorded_by_traffic_police_id",
- OLD  953 |         "violation_id",
- OLD  954 |         "description_json",
- OLD  955 |         "check_violation_id"
- OLD  956 |     ],
- OLD  957 | },
- OLD  958 | "record_violation_evidence": {
- OLD  959 |     "sql": """
- OLD  960 |         INSERT INTO violation_evidence (
- OLD  961 |             violation_evidence_id,
- OLD  962 |             violation_id,
- OLD  963 |             description,
- OLD  964 |             file_path,
- OLD  965 |             evidence_type,
- OLD  966 |             uploaded_at
- OLD  967 |         )
- OLD  968 |         SELECT
- OLD  969 |             ?,
- OLD  970 |             ?,
- OLD  971 |             (?::jsonb #>> '{}'),
- OLD  972 |             ?,
- OLD  973 |             ?,
- OLD  974 |             ?
- OLD  975 |         WHERE EXISTS (
- OLD  976 |             SELECT 1
- OLD  977 |             FROM traffic_violation
- OLD  978 |             WHERE violation_id = ?
- OLD  979 |         )
- OLD  980 |         RETURNING violation_evidence_id
- OLD  981 |     """,
- OLD  982 |     "params": [
- OLD  983 |         "violation_evidence_id",
- OLD  984 |         "violation_id",
- OLD  985 |         "description_json",
- OLD  986 |         "file_path",
- OLD  987 |         "evidence_type",
- OLD  988 |         "uploaded_at",
- OLD  989 |         "check_violation_id"
- OLD  990 |     ],
- OLD  991 | },
- OLD  992 |         "plan_enforcement_activity": {
- OLD  993 |             "sql": """
- OLD  994 |                 LOCK TABLE enforcement_activity IN SHARE ROW EXCLUSIVE MODE;
- OLD  995 |
- OLD  996 |                 WITH roster AS (
- OLD  997 |                     SELECT id, position
- OLD  998 |                     FROM jsonb_array_elements_text(?::jsonb)
- OLD  999 |                         WITH ORDINALITY AS officer(id, position)
- OLD 1000 |                 ), next_id AS (
- OLD 1001 |                     SELECT COALESCE(MAX(SUBSTRING(activity_id FROM 4)::bigint), 0) + 1 AS number
- OLD 1002 |                     FROM enforcement_activity
- OLD 1003 |                     WHERE activity_id ~ '^ENF[0-9]+$'
- OLD 1004 |                 ), activity AS (
- OLD 1005 |                     INSERT INTO enforcement_activity (
- OLD 1006 |                         activity_id, activity_name, activity_type, start_time, end_time,
- OLD 1007 |                         latitude, longitude, description, status, assigned_by_traffic_police_id
- OLD 1008 |                     )
- OLD 1009 |                     SELECT
- OLD 1010 |                         'ENF' || LPAD(number::text, GREATEST(4, LENGTH(number::text)), '0'),
- OLD 1011 |                         ?, ?, ?, ?, ?, ?, (?::jsonb #>> '{}'), 'Planned', ?
- OLD 1012 |                     FROM next_id
- OLD 1013 |                     WHERE EXISTS (SELECT 1 FROM roster)
- OLD 1014 |                     RETURNING activity_id
- OLD 1015 |                 ), assignments AS (
- OLD 1016 |                     INSERT INTO enforcement_assignment (
- OLD 1017 |                         traffic_police_id, activity_id, assigned_date, role
- OLD 1018 |                     )
- OLD 1019 |                     SELECT officer.id, activity.activity_id, ?,
- OLD 1020 |                            CASE WHEN officer.position = 1 THEN 'Team leader' ELSE 'Officer' END
- OLD 1021 |                     FROM activity CROSS JOIN roster AS officer
- OLD 1022 |                 )
- OLD 1023 |                 SELECT activity_id FROM activity;
- OLD 1024 |             """,
- OLD 1025 |             "params": [
- OLD 1026 |                 "crew_json", "activity_name", "activity_type", "start_time", "end_time",
- OLD 1027 |                 "latitude", "longitude", "description_json", "planner_id", "assigned_date",
- OLD 1028 |             ],
+ NEW  889 |         "record_case_violation": {
+ NEW  890 |             "sql": "CALL public.sp_record_case_violation(?, ?, ?, ?, ?::timestamp, ?, NULL)",
+ NEW  891 |             "params": ['actor_id', 'case_id', 'violation_type_id', 'identity_id', 'violation_date', 'description_json'],
```

🟨 Changed · OLD 1030–1065 · [NEW 893–895](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/queries.py#L893-L895)

```diff
- OLD 1030 |                 "add_enforcement_crew": {
- OLD 1031 |             "sql": """
- OLD 1032 |                 LOCK TABLE enforcement_assignment IN SHARE ROW EXCLUSIVE MODE;
- OLD 1033 |
- OLD 1034 |                 WITH candidate AS (
- OLD 1035 |                     SELECT a.activity_id, ?::text AS officer_id, ?::text AS new_role
- OLD 1036 |                     FROM enforcement_activity AS a
- OLD 1037 |                     WHERE a.activity_id = ?
- OLD 1038 |                 ), eligible AS (
- OLD 1039 |                     SELECT c.*
- OLD 1040 |                     FROM candidate AS c
- OLD 1041 |                     WHERE c.new_role IN ('Team leader', 'Officer')
- OLD 1042 |                       AND NOT EXISTS (
- OLD 1043 |                           SELECT 1
- OLD 1044 |                           FROM enforcement_assignment AS e
- OLD 1045 |                           WHERE e.activity_id = c.activity_id
- OLD 1046 |                             AND e.traffic_police_id = c.officer_id
- OLD 1047 |                       )
- OLD 1048 |                 ), demoted AS (
- OLD 1049 |                     UPDATE enforcement_assignment AS e
- OLD 1050 |                     SET role = 'Officer'
- OLD 1051 |                     FROM eligible AS c
- OLD 1052 |                     WHERE e.activity_id = c.activity_id
- OLD 1053 |                       AND e.role = 'Team leader'
- OLD 1054 |                       AND c.new_role = 'Team leader'
- OLD 1055 |                     RETURNING e.traffic_police_id
- OLD 1056 |                 )
- OLD 1057 |                 INSERT INTO enforcement_assignment (
- OLD 1058 |                     traffic_police_id, activity_id, assigned_date, role
- OLD 1059 |                 )
- OLD 1060 |                 SELECT c.officer_id, c.activity_id, ?, c.new_role
- OLD 1061 |                 FROM eligible AS c
- OLD 1062 |                 CROSS JOIN (SELECT COUNT(*) FROM demoted) AS completed
- OLD 1063 |                 RETURNING traffic_police_id;
- OLD 1064 |             """,
- OLD 1065 |             "params": ["officer_id", "role", "activity_id", "assigned_date"],
+ NEW  893 |         "record_violation_evidence": {
+ NEW  894 |             "sql": "CALL public.sp_record_violation_evidence(?, ?, ?, ?, ?, ?::timestamp, NULL)",
+ NEW  895 |             "params": ['actor_id', 'violation_id', 'description_json', 'file_path', 'evidence_type', 'uploaded_at'],
```

🟨 Changed · OLD 1067–1131 · [NEW 897–899](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/ws2-kit/host-api/queries.py#L897-L899)

```diff
- OLD 1067 |                 "remove_enforcement_crew": {
- OLD 1068 |             "sql": """
- OLD 1069 |                 LOCK TABLE enforcement_assignment IN SHARE ROW EXCLUSIVE MODE;
- OLD 1070 |
- OLD 1071 |                 WITH target AS (
- OLD 1072 |                     SELECT activity_id, traffic_police_id
- OLD 1073 |                     FROM enforcement_assignment
- OLD 1074 |                     WHERE activity_id = ? AND traffic_police_id = ?
- OLD 1075 |                 ), removed AS (
- OLD 1076 |                     DELETE FROM enforcement_assignment AS e
- OLD 1077 |                     USING target AS t
- OLD 1078 |                     WHERE e.activity_id = t.activity_id
- OLD 1079 |                       AND e.traffic_police_id = t.traffic_police_id
- OLD 1080 |                       AND (
- OLD 1081 |                           SELECT COUNT(*)
- OLD 1082 |                           FROM enforcement_assignment AS crew
- OLD 1083 |                           WHERE crew.activity_id = t.activity_id
- OLD 1084 |                       ) > 1
- OLD 1085 |                     RETURNING e.activity_id, e.traffic_police_id, e.role
- OLD 1086 |                 ), promoted AS (
- OLD 1087 |                     UPDATE enforcement_assignment AS e
- OLD 1088 |                     SET role = 'Team leader'
- OLD 1089 |                     FROM removed AS r
- OLD 1090 |                     WHERE r.role = 'Team leader'
- OLD 1091 |                       AND e.activity_id = r.activity_id
- OLD 1092 |                       AND e.traffic_police_id = (
- OLD 1093 |                           SELECT crew.traffic_police_id
- OLD 1094 |                           FROM enforcement_assignment AS crew
- OLD 1095 |                           WHERE crew.activity_id = r.activity_id
- OLD 1096 |                             AND crew.traffic_police_id <> r.traffic_police_id
- OLD 1097 |                           ORDER BY crew.assigned_date, crew.traffic_police_id
- OLD 1098 |                           LIMIT 1
- OLD 1099 |                       )
- OLD 1100 |                 )
- OLD 1101 |                 SELECT CASE
- OLD 1102 |                     WHEN EXISTS (SELECT 1 FROM removed) THEN 'removed'
- OLD 1103 |                     WHEN EXISTS (SELECT 1 FROM target) THEN 'last_officer'
- OLD 1104 |                     ELSE 'not_found'
- OLD 1105 |                 END;
- OLD 1106 |             """,
- OLD 1107 |             "params": ["activity_id", "officer_id"],
- OLD 1108 |         },
- OLD 1109 |                 "record_case_violation": {
- OLD 1110 |             "sql": """
- OLD 1111 |                 LOCK TABLE traffic_violation IN SHARE ROW EXCLUSIVE MODE;
- OLD 1112 |
- OLD 1113 |                 WITH next_id AS (
- OLD 1114 |                     SELECT COALESCE(MAX(SUBSTRING(violation_id FROM 4)::bigint), 0) + 1 AS number
- OLD 1115 |                     FROM traffic_violation
- OLD 1116 |                     WHERE violation_id ~ '^VIO[0-9]+$'
- OLD 1117 |                 )
- OLD 1118 |                 INSERT INTO traffic_violation (
- OLD 1119 |                     violation_id, case_id, violation_type_id, identity_id,
- OLD 1120 |                     activity_id, violation_date, description
- OLD 1121 |                 )
- OLD 1122 |                 SELECT
- OLD 1123 |                     'VIO' || LPAD(number::text, GREATEST(4, LENGTH(number::text)), '0'),
- OLD 1124 |                     ?, ?, ?, NULL, ?, (?::jsonb #>> '{}')
- OLD 1125 |                 FROM next_id
- OLD 1126 |                 RETURNING violation_id;
- OLD 1127 |             """,
- OLD 1128 |             "params": [
- OLD 1129 |                 "case_id", "violation_type_id", "identity_id",
- OLD 1130 |                 "violation_date", "description_json",
- OLD 1131 |             ],
+ NEW  897 |         "record_enforcement_outcome": {
+ NEW  898 |             "sql": "CALL public.sp_record_enforcement_outcome(?, ?, ?, ?::timestamp, ?, NULL)",
+ NEW  899 |             "params": ['actor_id', 'violation_id', 'outcome_type', 'outcome_date', 'description_json'],
```

🟥 Removed · OLD 1134–1134

```diff
- OLD 1134 |
```

</details>

## Laravel website

| File | 🟥 Old lines removed | 🟩 New lines added |
|---|---:|---:|
| [DashboardController.php](web/app/Http/Controllers/Police/DashboardController.php) | 8 | 12 |
| [PatrolController.php](web/app/Http/Controllers/Police/PatrolController.php) | 5 | 9 |
| [ViolationController.php](web/app/Http/Controllers/Police/ViolationController.php) | 30 | 27 |
| [HubApiService.php](web/app/Services/HubApiService.php) | 0 | 25 |
| [Backups.php](web/app/Support/Backups.php) | 2 | 8 |
| [enforcement.php](web/config/enforcement.php) | 0 | 7 |
| [backups.blade.php](web/resources/views/it/backups.blade.php) | 3 | 4 |
| [create.blade.php](web/resources/views/police/patrols/create.blade.php) | 0 | 150 |
| [EnforcementHubTest.php](web/tests/Feature/EnforcementHubTest.php) | 0 | 35 |

<details>
<summary>🟨 Updated · DashboardController.php · −8 / +12</summary>

[web/app/Http/Controllers/Police/DashboardController.php](web/app/Http/Controllers/Police/DashboardController.php)

Converts Hub result rows into objects for Blade and distinguishes failure from zero patrols

🟨 Changed · OLD 57–64 · [NEW 57–68](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/DashboardController.php#L57-L68)

```diff
- OLD   57 |     $patrolResponse = $hub->query('pg', 'dashboard_planned_patrols');
- OLD   58 |
- OLD   59 |     $patrols = collect($patrolResponse['rows'] ?? []);
- OLD   60 |     $patrolsError = null;
- OLD   61 | } catch (\Throwable $e) {
- OLD   62 |     $patrols = collect();
- OLD   63 |     $patrolsError = $e->getMessage();
- OLD   64 | }
+ NEW   57 |             // RoadSafe v2 — Blade reads object properties. An invalid Hub reply should show an error instead of zero patrols.
+ NEW   58 |             $response = $hub->query('pg', 'dashboard_planned_patrols');
+ NEW   59 |             if (! ($response['ok'] ?? true) || ! is_array($response['rows'] ?? null)) {
+ NEW   60 |                 throw new \RuntimeException('Invalid patrol response.');
+ NEW   61 |             }
+ NEW   62 |             $patrols = collect($response['rows'])->map(static fn ($row) => (object) $row);
+ NEW   63 |             $patrolsError = null;
+ NEW   64 |         } catch (\Throwable $e) {
+ NEW   65 |             report($e);
+ NEW   66 |             $patrols = collect();
+ NEW   67 |             $patrolsError = 'Upcoming patrols are temporarily unavailable.';
+ NEW   68 |         }
```

</details>

<details>
<summary>🟨 Updated · PatrolController.php · −5 / +9</summary>

[web/app/Http/Controllers/Police/PatrolController.php](web/app/Http/Controllers/Police/PatrolController.php)

Routes four actions through the checked method

🟨 Changed · OLD 157–157 · [NEW 157–158](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/PatrolController.php#L157-L158)

```diff
- OLD  157 |             $result = $hub->postAction('pg', 'plan_enforcement_activity', [
+ NEW  157 |             // RoadSafe v2 — Keep the planner and leader separate. The first crew member leads the patrol.
+ NEW  158 |             $result = $hub->enforcementAction($request, 'plan_enforcement_activity', [
```

🟨 Changed · OLD 268–268 · [NEW 269–270](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/PatrolController.php#L269-L270)

```diff
- OLD  268 |             $result = $hub->postAction('pg', 'update_enforcement_activity_status', [
+ NEW  269 |             // RoadSafe v2 — Send the previous status and adjusted times so the Hub can reject stale updates.
+ NEW  270 |             $result = $hub->enforcementAction($request, 'update_enforcement_activity_status', [
```

🟨 Changed · OLD 312–312 · [NEW 314–315](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/PatrolController.php#L314-L315)

```diff
- OLD  312 |         $result = $hub->postAction('pg', 'add_enforcement_crew', [
+ NEW  314 |         // RoadSafe v2 — officer_id is the new member. The signed-in officer performs the action.
+ NEW  315 |         $result = $hub->enforcementAction($request, 'add_enforcement_crew', [
```

🟨 Changed · OLD 337–337 · [NEW 340–340](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/PatrolController.php#L340-L340)

```diff
- OLD  337 |     public function removeCrew(string $activityId, string $officerId, HubApiService $hub): RedirectResponse {
+ NEW  340 |     public function removeCrew(Request $request, string $activityId, string $officerId, HubApiService $hub): RedirectResponse {
```

🟨 Changed · OLD 339–339 · [NEW 342–343](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/PatrolController.php#L342-L343)

```diff
- OLD  339 |         $result = $hub->postAction('pg', 'remove_enforcement_crew', [
+ NEW  342 |         // RoadSafe v2 — The request identifies who removed the member named by the route.
+ NEW  343 |         $result = $hub->enforcementAction($request, 'remove_enforcement_crew', [
```

</details>

<details>
<summary>🟨 Updated · ViolationController.php · −30 / +27</summary>

[web/app/Http/Controllers/Police/ViolationController.php](web/app/Http/Controllers/Police/ViolationController.php)

Routes four actions, fixes NextId import, removes unused direct insert and supports database evidence IDs

🟩 Added · [NEW 9–10](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/ViolationController.php#L9-L10)

```diff
+ NEW    9 | // RoadSafe v2 — Resolve the existing helper for person IDs in the separate case database.
+ NEW   10 | use App\Support\NextId;
```

🟨 Changed · OLD 344–344 · [NEW 346–347](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/ViolationController.php#L346-L347)

```diff
- OLD  344 |         $response = $hub->postAction('pg', 'record_patrol_violation', [
+ NEW  346 |         // RoadSafe v2 — Keep the case database person ID separate from the officer who records the offence.
+ NEW  347 |         $response = $hub->enforcementAction($request, 'record_patrol_violation', [
```

🟨 Changed · OLD 397–397 · [NEW 400–401](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/ViolationController.php#L400-L401)

```diff
- OLD  397 |             $result = $hub->postAction('pg', 'record_case_violation', [
+ NEW  400 |             // RoadSafe v2 — Use the checked Hub action for case violations. The unused direct insert helper was removed.
+ NEW  401 |             $result = $hub->enforcementAction($request, 'record_case_violation', [
```

🟨 Changed · OLD 440–441 · [NEW 444–448](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/ViolationController.php#L444-L448)

```diff
- OLD  440 |         $idResponse = $hub->query('pg', 'generate_violation_evidence_id');
- OLD  441 |         $evidenceId = $idResponse['rows'][0]['violation_evidence_id'] ?? null;
+ NEW  444 |         $evidenceId = null;
+ NEW  445 |         // RoadSafe v2 — Only the legacy Hub reserves evidence IDs before upload.
+ NEW  446 |         if (! $hub->procedureContract()) {
+ NEW  447 |             $idResponse = $hub->query('pg', 'generate_violation_evidence_id');
+ NEW  448 |             $evidenceId = $idResponse['rows'][0]['violation_evidence_id'] ?? null;
```

🟨 Changed · OLD 443–444 · [NEW 450–452](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/ViolationController.php#L450-L452)

```diff
- OLD  443 |         if (! ($idResponse['ok'] ?? false) || ! is_string($evidenceId) || $evidenceId === '') {
- OLD  444 |             throw new \RuntimeException('The hub did not return an evidence ID.');
+ NEW  450 |             if (! ($idResponse['ok'] ?? false) || ! is_string($evidenceId) || $evidenceId === '') {
+ NEW  451 |                 throw new \RuntimeException('The hub did not return an evidence ID.');
+ NEW  452 |             }
```

🟨 Changed · OLD 449–449 · [NEW 457–457](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/ViolationController.php#L457-L457)

```diff
- OLD  449 |         $filename = $evidenceId.'-'.Str::uuid().'.'.$file->extension();
+ NEW  457 |         $filename = ($evidenceId === null ? '' : $evidenceId.'-').Str::uuid().'.'.$file->extension();
```

🟨 Changed · OLD 456–456 · [NEW 464–465](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/ViolationController.php#L464-L465)

```diff
- OLD  456 |         $response = $hub->postAction('pg', 'record_violation_evidence', [
+ NEW  464 |         // RoadSafe v2 — The service omits the preallocated ID when PostgreSQL assigns it.
+ NEW  465 |         $response = $hub->enforcementAction($request, 'record_violation_evidence', [
```

🟩 Added · [NEW 477–484](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/ViolationController.php#L477-L484)

```diff
+ NEW  477 |         }
+ NEW  478 |
+ NEW  479 |         // RoadSafe v2 — Show the actual ID returned by PostgreSQL. An uncertain reply must not erase the upload.
+ NEW  480 |         if ($hub->procedureContract()) {
+ NEW  481 |             $evidenceId = $response['returned'] ?? null;
+ NEW  482 |             if (! is_string($evidenceId) || trim($evidenceId) === '') {
+ NEW  483 |                 throw new \RuntimeException('Missing evidence ID after upload.');
+ NEW  484 |             }
```

🟨 Changed · OLD 556–556 · [NEW 573–574](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Http/Controllers/Police/ViolationController.php#L573-L574)

```diff
- OLD  556 |         $response = $hub->postAction('pg', 'record_enforcement_outcome', [
+ NEW  573 |         // RoadSafe v2 — Bind the audit actor to the logged-in officer for outcomes too.
+ NEW  574 |         $response = $hub->enforcementAction($request, 'record_enforcement_outcome', [
```

🟥 Removed · OLD 620–640

```diff
- OLD  620 |
- OLD  621 |     private function create($db, array $data): string
- OLD  622 |     {
- OLD  623 |         $id = $db->transaction(function ($db) use ($data) {
- OLD  624 |             $id = NextId::for($db, 'traffic_violation', 'violation_id', 'VIO');
- OLD  625 |             $db->table('traffic_violation')->insert([
- OLD  626 |                 'violation_id' => $id,
- OLD  627 |                 'case_id' => $data['case_id'],
- OLD  628 |                 'violation_type_id' => $data['violation_type_id'],
- OLD  629 |                 'identity_id' => $data['identity_id'],
- OLD  630 |                 'activity_id' => $data['activity_id'],
- OLD  631 |                 'violation_date' => Carbon::parse($data['violation_date']),
- OLD  632 |                 'description' => $data['description'] ?? null,
- OLD  633 |             ]);
- OLD  634 |
- OLD  635 |             return $id;
- OLD  636 |         });
- OLD  637 |         Audit::log('Record violation', 'Traffic Enforcement', $id, $data['offender_name']);
- OLD  638 |
- OLD  639 |         return $id;
- OLD  640 |     }
```

</details>

<details>
<summary>🟨 Updated · HubApiService.php · −0 / +25</summary>

[web/app/Services/HubApiService.php](web/app/Services/HubApiService.php)

Checks active police identity and prepares the eight enforcement actions

🟩 Added · [NEW 4–4](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Services/HubApiService.php#L4-L4)

```diff
+ NEW    4 | use Illuminate\Http\Request;
```

🟩 Added · [NEW 17–40](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Services/HubApiService.php#L17-L40)

```diff
+ NEW   17 |     }
+ NEW   18 |
+ NEW   19 |     public function procedureContract(): bool
+ NEW   20 |     {
+ NEW   21 |         return config('enforcement.procedure_contract', false) === true;
+ NEW   22 |     }
+ NEW   23 |
+ NEW   24 |     public function enforcementAction(Request $request, string $name, array $params): array
+ NEW   25 |     {
+ NEW   26 |         $user = $request->user();
+ NEW   27 |         abort_unless($user && $user->roleKey() === 'police' && $user->account_status === 'Active', 403);
+ NEW   28 |         $actor = (string) $user->user_id;
+ NEW   29 |         abort_unless(trim($actor) !== '' && strlen($actor) <= 20, 403);
+ NEW   30 |
+ NEW   31 |         // RoadSafe v2 — Discard any supplied actor. Only send the authenticated ID when the Hub supports it.
+ NEW   32 |         unset($params['actor_id']);
+ NEW   33 |         if ($this->procedureContract()) {
+ NEW   34 |             $params['actor_id'] = $actor;
+ NEW   35 |             if ($name === 'record_violation_evidence') {
+ NEW   36 |                 unset($params['violation_evidence_id']);
+ NEW   37 |             }
+ NEW   38 |         }
+ NEW   39 |
+ NEW   40 |         return $this->postAction('pg', $name, $params);
```

</details>

<details>
<summary>🟨 Updated · Backups.php · −2 / +8</summary>

[web/app/Support/Backups.php](web/app/Support/Backups.php)

Skips direct JSON recovery of enforcement and reports it as unchanged

🟨 Changed · OLD 17–17 · [NEW 17–17](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Support/Backups.php#L17-L17)

```diff
- OLD   17 |  * so after losing a whole server: run 01_schema.sql and 03_procedures.sql, then restore.
+ NEW   17 |  * use the VM dump for enforcement recovery, including its audit history and routines.
```

🟨 Changed · OLD 143–143 · [NEW 143–143](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Support/Backups.php#L143-L143)

```diff
- OLD  143 |      * Replaces each database's records with the copy in the file. Each database is restored in its own
+ NEW  143 |      * Excludes enforcement. Replaces each other database's records with the copy in the file. Each database is restored in its own
```

🟩 Added · [NEW 156–161](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/app/Support/Backups.php#L156-L161)

```diff
+ NEW  156 |                 continue;
+ NEW  157 |             }
+ NEW  158 |             // A JSON snapshot cannot recover the audit table, routines or ID sequence.
+ NEW  159 |             // RoadSafe v2 — Skip this section before opening a write connection. Other databases still restore.
+ NEW  160 |             if ($connection === 'enforcement') {
+ NEW  161 |                 $failed[] = 'Traffic Enforcement (use the VM recovery script)';
```

</details>

<details>
<summary>🟩 Added · enforcement.php · −0 / +7</summary>

[web/config/enforcement.php](web/config/enforcement.php)

Required for the new Hub. Reads the Laravel switch that enables actor_id.

🟩 Added · [NEW 1–7](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/config/enforcement.php#L1-L7)

```diff
+ NEW    1 | <?php
+ NEW    2 |
+ NEW    3 | return [
+ NEW    4 |     // Enable only after the Hub accepts actor_id and generates evidence IDs in PostgreSQL.
+ NEW    5 |     // RoadSafe v2 — Default false keeps the existing Hub payload unchanged.
+ NEW    6 |     'procedure_contract' => env('ENFORCEMENT_PROCEDURE_CONTRACT', false),
+ NEW    7 | ];
```

</details>

<details>
<summary>🟨 Updated · backups.blade.php · −3 / +4</summary>

[web/resources/views/it/backups.blade.php](web/resources/views/it/backups.blade.php)

Explains the exception before restore

🟨 Changed · OLD 41–41 · [NEW 41–42](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/resources/views/it/backups.blade.php#L41-L42)

```diff
- OLD   41 |                     <strong>Replaces current records</strong> with the copy you choose. The audit trail is kept.</p>
+ NEW   41 |                     {{-- RoadSafe v2 — Warn IT before confirmation that PostgreSQL recovery is separate. --}}
+ NEW   42 |                     <strong>Replaces eligible records</strong> with the copy you choose. The audit trail is kept. Traffic Enforcement requires separate recovery on the Ubuntu VM.</p>
```

🟨 Changed · OLD 91–91 · [NEW 92–92](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/resources/views/it/backups.blade.php#L92-L92)

```diff
- OLD   91 |                 <p>Every record will be replaced with the copy you chose. Anything added since that backup will be lost. Run a fresh backup first if you may need today's data.</p>
+ NEW   92 |                 <p>Traffic Enforcement stays unchanged. Records in the other selected databases will be replaced. Anything added since that backup will be lost. Run a fresh backup first if you may need today's data.</p>
```

🟨 Changed · OLD 93–93 · [NEW 94–94](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/resources/views/it/backups.blade.php#L94-L94)

```diff
- OLD   93 |                     <input id="restore-confirm" type="checkbox" name="confirm" value="1" form="restore-form" class="size-5 accent-rs-red">I understand the current records will be replaced</label>
+ NEW   94 |                     <input id="restore-confirm" type="checkbox" name="confirm" value="1" form="restore-form" class="size-5 accent-rs-red">I understand eligible records will be replaced</label>
```

</details>

<details>
<summary>🟩 Recovered · create.blade.php · −0 / +150</summary>

[web/resources/views/police/patrols/create.blade.php](web/resources/views/police/patrols/create.blade.php)

Original planning form recovered from njbnzm/roadsafe-melaka. Keep your version if already present and compatible

🟩 Added · [NEW 1–150](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/resources/views/police/patrols/create.blade.php#L1-L150)

```diff
+ NEW    1 | <x-layouts.portal title="Plan an activity" heading="Plan a patrol, roadblock or speed trap" subheading="Choose where and when, and who is on duty.">
+ NEW    2 |     <nav aria-label="Breadcrumb" class="-mt-1 mb-2 text-sm"><a href="{{ route('police.patrols.index') }}" class="font-semibold text-rs-blue underline">Enforcement</a>
+ NEW    3 |         <span class="text-rs-muted">/ New activity</span></nav>
+ NEW    4 |
+ NEW    5 |     @if ($errors->any())
+ NEW    6 |         @php($fields = collect($errors->keys())->unique(fn ($f) => $errors->first($f)))
+ NEW    7 |         <div class="notice notice-error mb-4" role="alert" tabindex="-1" id="error-summary">
+ NEW    8 |             <x-lucide-circle-alert aria-hidden="true" />
+ NEW    9 |             <div>
+ NEW   10 |                 <p class="font-semibold">Nothing was saved. Fix {{ $fields->count() === 1 ? 'this' : 'these '.$fields->count() }} first:</p>
+ NEW   11 |                 <ul class="mt-1 list-disc pl-5">
+ NEW   12 |                     @foreach ($fields as $field)
+ NEW   13 |                         <li><a href="#{{ $field === 'crew' ? 'leader' : $field }}" class="underline">{{ $errors->first($field) }}</a></li>
+ NEW   14 |                     @endforeach
+ NEW   15 |                 </ul>
+ NEW   16 |             </div>
+ NEW   17 |         </div>
+ NEW   18 |         <script>document.getElementById('error-summary').focus();</script>
+ NEW   19 |     @endif
+ NEW   20 |
+ NEW   21 |     <form method="POST" action="{{ route('police.patrols.store') }}" class="grid gap-3 xl:grid-cols-[minmax(0,1.5fr)_minmax(300px,1fr)]" data-submitting="Saving..." novalidate>
+ NEW   22 |         @csrf
+ NEW   23 |         <div class="grid content-start gap-3">
+ NEW   24 |             <fieldset class="card grid gap-3 p-4">
+ NEW   25 |                 <legend class="float-left mb-1 w-full font-display text-lg font-semibold">What and when</legend>
+ NEW   26 |                 <div class="grid gap-3 sm:grid-cols-2">
+ NEW   27 |                     <div class="field">
+ NEW   28 |                         <label for="activity_type">Type <span class="text-rs-red" aria-hidden="true">*</span></label>
+ NEW   29 |                         <select id="activity_type" name="activity_type" class="input">
+ NEW   30 |                             @foreach ($types as $t)<option value="{{ $t }}" @selected(old('activity_type') === $t)>{{ $t }}</option>@endforeach
+ NEW   31 |                         </select>
+ NEW   32 |                     </div>
+ NEW   33 |                     <div class="field">
+ NEW   34 |                         <label for="road">Road or area <span class="text-rs-red" aria-hidden="true">*</span></label>
+ NEW   35 |                         <input id="road" name="road" type="text" maxlength="120" required class="input" value="{{ old('road') }}" placeholder="Jalan Ayer Keroh"
+ NEW   36 |                                @error('road') aria-invalid="true" aria-describedby="road-error" @enderror>
+ NEW   37 |                         @error('road') <p id="road-error" class="field-error">{{ $message }}</p> @enderror
+ NEW   38 |                     </div>
+ NEW   39 |                     <div class="field">
+ NEW   40 |                         <label for="start_time">Starts <span class="text-rs-red" aria-hidden="true">*</span></label>
+ NEW   41 |                         <input id="start_time" name="start_time" type="datetime-local" required class="input"
+ NEW   42 |                                value="{{ old('start_time', now()->addDay()->setTime(8, 0)->format('Y-m-d\TH:i')) }}"
+ NEW   43 |                                @error('start_time') aria-invalid="true" aria-describedby="start_time-error" @enderror>
+ NEW   44 |                         @error('start_time') <p id="start_time-error" class="field-error">{{ $message }}</p> @enderror
+ NEW   45 |                     </div>
+ NEW   46 |                     <div class="field">
+ NEW   47 |                         <label for="end_time">Ends <span class="text-rs-red" aria-hidden="true">*</span></label>
+ NEW   48 |                         <input id="end_time" name="end_time" type="datetime-local" required class="input"
+ NEW   49 |                                value="{{ old('end_time', now()->addDay()->setTime(12, 0)->format('Y-m-d\TH:i')) }}"
+ NEW   50 |                                @error('end_time') aria-invalid="true" aria-describedby="end_time-error" @enderror>
+ NEW   51 |                         @error('end_time') <p id="end_time-error" class="field-error">{{ $message }}</p> @enderror
+ NEW   52 |                     </div>
+ NEW   53 |                 </div>
+ NEW   54 |                 <div class="field">
+ NEW   55 |                     <label for="description">Briefing notes</label>
+ NEW   56 |                     <textarea id="description" name="description" rows="3" maxlength="500" class="input"
+ NEW   57 |                               placeholder="What to watch for, e.g. speeding towards the toll in the evening rush">{{ old('description') }}</textarea>
+ NEW   58 |                 </div>
+ NEW   59 |             </fieldset>
+ NEW   60 |
+ NEW   61 |             <fieldset class="card grid gap-3 p-4">
+ NEW   62 |                 <legend class="float-left mb-1 w-full font-display text-lg font-semibold">Where</legend>
+ NEW   63 |                 <div class="field">
+ NEW   64 |                     <span class="label" id="map-label">Pin the location <span class="text-rs-red" aria-hidden="true">*</span></span>
+ NEW   65 |                     <p class="field-help" id="map-help">Tap the map, or use one of the suggested roads.</p>
+ NEW   66 |                     <div id="report-map" class="h-72 rounded-md border border-rs-line" role="application" aria-labelledby="map-label" aria-describedby="map-help"></div>
+ NEW   67 |                     <p id="location-status" class="mt-2 text-sm text-rs-muted" role="status" aria-live="polite"></p>
+ NEW   68 |                 </div>
+ NEW   69 |                 <div class="grid gap-3 sm:grid-cols-2">
+ NEW   70 |                     <div class="field">
+ NEW   71 |                         <label for="latitude">Latitude</label>
+ NEW   72 |                         <input id="latitude" name="latitude" type="number" step="0.0000001" class="input" value="{{ old('latitude') }}"
+ NEW   73 |                                @error('latitude') aria-invalid="true" aria-describedby="latitude-error" @enderror>
+ NEW   74 |                         @error('latitude') <p id="latitude-error" class="field-error">{{ $message }}</p> @enderror
+ NEW   75 |                     </div>
+ NEW   76 |                     <div class="field">
+ NEW   77 |                         <label for="longitude">Longitude</label>
+ NEW   78 |                         <input id="longitude" name="longitude" type="number" step="0.0000001" class="input" value="{{ old('longitude') }}">
+ NEW   79 |                     </div>
+ NEW   80 |                 </div>
+ NEW   81 |             </fieldset>
+ NEW   82 |         </div>
+ NEW   83 |
+ NEW   84 |         <div class="grid content-start gap-3">
+ NEW   85 |             {{-- Hotspot data feeding the plan (DFD: Accident Hotspot Data, D3 to 5.0). --}}
+ NEW   86 |             <section class="card" aria-labelledby="spots-heading">
+ NEW   87 |                 <div class="card-head">
+ NEW   88 |                     <h2 id="spots-heading">{{ $predicted->isNotEmpty() ? 'Highest predicted risk' : 'Most accidents, last 180 days' }}</h2>
+ NEW   89 |
+ NEW   90 |                 </div>
+ NEW   91 |                 @php($spots = $predicted->isNotEmpty() ? $predicted : $busiest)
+ NEW   92 |                 @if ($busiestError && $spots->isEmpty())
+ NEW   93 |                     <x-db-error :message="$busiestError" />
+ NEW   94 |                 @elseif ($spots->isEmpty())
+ NEW   95 |                     <p class="p-3 text-sm text-rs-muted">No verified accidents in the last 180 days to suggest from.</p>
+ NEW   96 |                 @else
+ NEW   97 |                     <ul class="p-2">
+ NEW   98 |                         @foreach ($spots as $spot)
+ NEW   99 |                             <li>
+ NEW  100 |                                 <button type="button" class="flex min-h-11 w-full items-center justify-between gap-3 rounded-md px-2 py-2 text-left hover:bg-rs-canvas"
+ NEW  101 |                                         data-spot data-lat="{{ $spot->lat }}" data-lng="{{ $spot->lng }}" data-label="{{ \Illuminate\Support\Str::before($spot->label, ',') }}">
+ NEW  102 |                                     <span class="min-w-0"><span class="block font-semibold">{{ $spot->label }}</span>
+ NEW  103 |                                         <span class="block text-sm text-rs-muted">
+ NEW  104 |                                             @isset($spot->accidents){{ $spot->accidents }} verified {{ \Illuminate\Support\Str::plural('accident', $spot->accidents) }}@else{{ $spot->risk_level }} risk, {{ round($spot->risk_score * 100) }}%@endisset
+ NEW  105 |                                         </span></span>
+ NEW  106 |                                     <span class="shrink-0 text-sm font-semibold text-rs-blue">Use</span>
+ NEW  107 |                                 </button>
+ NEW  108 |                             </li>
+ NEW  109 |                         @endforeach
+ NEW  110 |                     </ul>
+ NEW  111 |                 @endif
+ NEW  112 |             </section>
+ NEW  113 |
+ NEW  114 |             <fieldset class="card grid gap-3 p-4">
+ NEW  115 |                 <legend class="float-left mb-1 w-full font-display text-lg font-semibold">Crew</legend>
+ NEW  116 |                 @if ($officersError)
+ NEW  117 |                     <x-db-error :message="$officersError" class="m-0" />
+ NEW  118 |                 @else
+ NEW  119 |                     <div class="field">
+ NEW  120 |                         <label for="leader">Team leader <span class="text-rs-red" aria-hidden="true">*</span></label>
+ NEW  121 |                         <select id="leader" name="leader" class="input" @error('leader') aria-invalid="true" aria-describedby="leader-error" @enderror
+ NEW  122 |                                 @error('crew') aria-invalid="true" aria-describedby="leader-error" @enderror>
+ NEW  123 |                             @foreach ($officers as $id => $name)
+ NEW  124 |                                 <option value="{{ $id }}" @selected(old('leader', auth()->id()) === $id)>{{ $name }}</option>
+ NEW  125 |                             @endforeach
+ NEW  126 |                         </select>
+ NEW  127 |                         @error('leader') <p id="leader-error" class="field-error">{{ $message }}</p> @enderror
+ NEW  128 |                         @error('crew') <p id="leader-error" class="field-error">{{ $message }}</p> @enderror
+ NEW  129 |                     </div>
+ NEW  130 |                     <div>
+ NEW  131 |                         <p class="text-sm font-semibold">Other officers</p>
+ NEW  132 |                         <ul class="mt-1 grid gap-1">
+ NEW  133 |                             @foreach ($officers as $id => $name)
+ NEW  134 |                                 <li>
+ NEW  135 |                                     <label for="crew-{{ $id }}" class="flex min-h-11 items-center gap-2.5">
+ NEW  136 |                                         <input id="crew-{{ $id }}" type="checkbox" name="crew[]" value="{{ $id }}" class="size-5 accent-rs-navy"
+ NEW  137 |                                                @checked(in_array($id, old('crew', []), true))>
+ NEW  138 |                                         {{ $name }}
+ NEW  139 |                                     </label>
+ NEW  140 |                                 </li>
+ NEW  141 |                             @endforeach
+ NEW  142 |                         </ul>
+ NEW  143 |                     </div>
+ NEW  144 |                 @endif
+ NEW  145 |             </fieldset>
+ NEW  146 |
+ NEW  147 |             <button type="submit" class="btn btn-primary w-full"><x-lucide-calendar-plus aria-hidden="true" /><span data-label>Plan this activity</span></button>
+ NEW  148 |         </div>
+ NEW  149 |     </form>
+ NEW  150 | </x-layouts.portal>
```

</details>

<details>
<summary>🟩 Added · EnforcementHubTest.php · −0 / +35</summary>

[web/tests/Feature/EnforcementHubTest.php](web/tests/Feature/EnforcementHubTest.php)

Optional staging test. Simulates HTTP to check the acting officer and the crew member in both request formats.

🟩 Added · [NEW 1–35](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/web/tests/Feature/EnforcementHubTest.php#L1-L35)

```diff
+ NEW    1 | <?php
+ NEW    2 |
+ NEW    3 | namespace Tests\Feature;
+ NEW    4 |
+ NEW    5 | use App\Services\HubApiService;
+ NEW    6 | use Illuminate\Http\Request;
+ NEW    7 | use Illuminate\Support\Facades\Http;
+ NEW    8 | use Tests\TestCase;
+ NEW    9 |
+ NEW   10 | class EnforcementHubTest extends TestCase
+ NEW   11 | {
+ NEW   12 |     // RoadSafe v2 — Verify both formats using fake HTTP and different actor and crew IDs.
+ NEW   13 |     public function test_crew_action_separates_actor_and_target_in_both_modes(): void
+ NEW   14 |     {
+ NEW   15 |         config(['services.roadsafe_hub.url' => 'https://hub.test', 'services.roadsafe_hub.key' => 'fake']);
+ NEW   16 |         Http::preventStrayRequests();
+ NEW   17 |         Http::fake(['hub.test/*' => Http::response(['ok' => true, 'returned' => 'removed'])]);
+ NEW   18 |         $request = Request::create('/', 'DELETE', ['actor_id' => 'forged']);
+ NEW   19 |         $request->setUserResolver(fn () => new class {
+ NEW   20 |             public string $user_id = 'TEST_A';
+ NEW   21 |             public string $account_status = 'Active';
+ NEW   22 |             public function roleKey(): string { return 'police'; }
+ NEW   23 |         });
+ NEW   24 |         $payload = ['activity_id' => 'ENF0010', 'officer_id' => 'TEST_B'];
+ NEW   25 |         foreach ([false, true] as $enabled) {
+ NEW   26 |             config(['enforcement.procedure_contract' => $enabled]);
+ NEW   27 |             app(HubApiService::class)->enforcementAction($request, 'remove_enforcement_crew', $payload);
+ NEW   28 |         }
+ NEW   29 |         Http::assertSentInOrder([
+ NEW   30 |             fn ($r) => $r->url() === 'https://hub.test/api/pg/action/remove_enforcement_crew'
+ NEW   31 |                 && $r->method() === 'POST' && $r->data() === $payload,
+ NEW   32 |             fn ($r) => $r->data() === ($payload + ['actor_id' => 'TEST_A']),
+ NEW   33 |         ]);
+ NEW   34 |     }
+ NEW   35 | }
```

</details>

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

<details>
<summary>🟩 Added · 04_preflight.sql · −0 / +10</summary>

[database/enforcement_pgsql/04_preflight.sql](database/enforcement_pgsql/04_preflight.sql)

🟩 Added · [NEW 1–10](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/04_preflight.sql#L1-L10)

```diff
+ NEW    1 | -- No additional schema, role or ownership change. Run through install.sql.
+ NEW    2 | SET LOCAL search_path = pg_catalog,pg_temp;
+ NEW    3 | DO $$
+ NEW    4 | BEGIN
+ NEW    5 |  IF to_regnamespace('enf') IS NOT NULL OR to_regclass('public.enforcement_audit_log') IS NOT NULL THEN
+ NEW    6 |   RAISE EXCEPTION 'Existing installation detected. Stop and review before migrating.';
+ NEW    7 |  END IF;
+ NEW    8 |  IF to_regrole('roadsafe_najib') IS NULL THEN RAISE EXCEPTION 'Existing API login roadsafe_najib is required'; END IF;
+ NEW    9 |  IF NOT has_schema_privilege('roadsafe_najib','public','USAGE') THEN RAISE EXCEPTION 'API login lacks public schema usage'; END IF;
+ NEW   10 | END $$;
```

</details>

<details>
<summary>🟩 Added · 05_audit.sql · −0 / +29</summary>

[database/enforcement_pgsql/05_audit.sql](database/enforcement_pgsql/05_audit.sql)

🟩 Added · [NEW 1–29](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/05_audit.sql#L1-L29)

```diff
+ NEW    1 | CREATE TABLE public.enforcement_audit_log (
+ NEW    2 |  audit_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
+ NEW    3 |  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
+ NEW    4 |  db_login name NOT NULL DEFAULT session_user,
+ NEW    5 |  actor text, client_ip inet DEFAULT inet_client_addr(),
+ NEW    6 |  transaction_id bigint DEFAULT txid_current(),
+ NEW    7 |  relation_name text NOT NULL, operation text NOT NULL,
+ NEW    8 |  before_row jsonb, after_row jsonb
+ NEW    9 | );
+ NEW   10 | CREATE INDEX idx_enforcement_audit_time ON public.enforcement_audit_log(recorded_at);
+ NEW   11 | -- Only the audit trigger writes with its owner’s rights so existing writers need no audit-table access.
+ NEW   12 | CREATE FUNCTION public.fn_audit_enforcement_change() RETURNS trigger
+ NEW   13 | LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   14 | BEGIN
+ NEW   15 |  INSERT INTO public.enforcement_audit_log(actor,relation_name,operation,before_row,after_row)
+ NEW   16 |  VALUES (nullif(current_setting('roadsafe.actor',true),''),TG_TABLE_NAME,TG_OP,
+ NEW   17 |          to_jsonb(OLD),to_jsonb(NEW));
+ NEW   18 |  RETURN NULL;
+ NEW   19 | END $$;
+ NEW   20 | REVOKE EXECUTE ON FUNCTION public.fn_audit_enforcement_change() FROM PUBLIC;
+ NEW   21 | DO $$
+ NEW   22 | DECLARE t text;
+ NEW   23 | BEGIN
+ NEW   24 |  FOREACH t IN ARRAY ARRAY['violation_type','enforcement_activity','enforcement_assignment',
+ NEW   25 |  'traffic_violation','violation_evidence','enforcement_outcome'] LOOP
+ NEW   26 |  EXECUTE format('CREATE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON public.%I
+ NEW   27 |  FOR EACH ROW EXECUTE FUNCTION public.fn_audit_enforcement_change()', 'trg_audit_'||t,t);
+ NEW   28 |  END LOOP;
+ NEW   29 | END $$;
```

</details>

<details>
<summary>🟩 Added · 06_writes.sql · −0 / +117</summary>

[database/enforcement_pgsql/06_writes.sql](database/enforcement_pgsql/06_writes.sql)

🟩 Added · [NEW 1–117](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/06_writes.sql#L1-L117)

```diff
+ NEW    1 | -- Shared sequence preserves prefixes and never truncates longer numbers.
+ NEW    2 | CREATE SEQUENCE public.seq_enforcement_id MAXVALUE 99999999999999999;
+ NEW    3 | SELECT setval('public.seq_enforcement_id', greatest(1,coalesce(max(substring(id from 4)::bigint),0)+1),false)
+ NEW    4 | FROM (SELECT activity_id id FROM public.enforcement_activity
+ NEW    5 |  UNION ALL SELECT violation_id FROM public.traffic_violation
+ NEW    6 |  UNION ALL SELECT violation_evidence_id FROM public.violation_evidence
+ NEW    7 |  UNION ALL SELECT outcome_id FROM public.enforcement_outcome) s
+ NEW    8 | WHERE id ~ '^(ENF|VIO|VEV|OUT)[0-9]+$';
+ NEW    9 | CREATE FUNCTION public.fn_generate_enforcement_id(prefix text) RETURNS text LANGUAGE sql AS $$
+ NEW   10 |  SELECT prefix||lpad(n,greatest(4,length(n)),'0') FROM
+ NEW   11 |  (SELECT nextval('public.seq_enforcement_id')::text n) x
+ NEW   12 | $$;
+ NEW   13 | CREATE FUNCTION public.fn_set_enforcement_actor(id text) RETURNS void LANGUAGE plpgsql AS $$
+ NEW   14 | BEGIN
+ NEW   15 |  IF nullif(btrim(id),'') IS NULL OR length(id)>20 THEN RAISE EXCEPTION 'Invalid officer'; END IF;
+ NEW   16 |  PERFORM set_config('roadsafe.actor',id,true);
+ NEW   17 | END $$;
+ NEW   18 |
+ NEW   19 | CREATE PROCEDURE public.sp_plan_enforcement_activity(officer text, title text, kind text, starts timestamp, ends timestamp, lat numeric, lon numeric, notes text, crew text[], OUT id text)
+ NEW   20 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   21 | BEGIN
+ NEW   22 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW   23 |  IF coalesce(cardinality(crew),0)=0 OR EXISTS(SELECT FROM unnest(crew) x WHERE nullif(trim(x),'') IS NULL) THEN RAISE EXCEPTION 'Crew required'; END IF;
+ NEW   24 |  id := public.fn_generate_enforcement_id('ENF');
+ NEW   25 |  INSERT INTO public.enforcement_activity(activity_id,activity_name,activity_type,start_time,end_time,latitude,longitude,description,status,assigned_by_traffic_police_id)
+ NEW   26 |  VALUES(id,title,kind,starts,ends,lat,lon,notes,'Planned',officer);
+ NEW   27 |  INSERT INTO public.enforcement_assignment(traffic_police_id,activity_id,assigned_date,role)
+ NEW   28 |  SELECT member,id,localtimestamp,CASE WHEN pos=1 THEN 'Team leader' ELSE 'Officer' END
+ NEW   29 |  FROM unnest(crew) WITH ORDINALITY AS c(member,pos);
+ NEW   30 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW   31 | END $$;
+ NEW   32 |
+ NEW   33 | CREATE PROCEDURE public.sp_update_enforcement_activity_status(officer text, patrol text, new_status text)
+ NEW   34 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   35 | BEGIN
+ NEW   36 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW   37 |  UPDATE public.enforcement_activity SET status=new_status
+ NEW   38 |  WHERE activity_id=patrol AND ((status='Planned' AND new_status IN ('Ongoing','Cancelled'))
+ NEW   39 |  OR (status='Ongoing' AND new_status IN ('Completed','Cancelled')));
+ NEW   40 |  IF NOT FOUND THEN RAISE EXCEPTION 'Unknown patrol or invalid transition'; END IF;
+ NEW   41 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW   42 | END $$;
+ NEW   43 |
+ NEW   44 | CREATE PROCEDURE public.sp_add_enforcement_crew(officer text, patrol text, member text, crew_role text)
+ NEW   45 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   46 | BEGIN
+ NEW   47 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW   48 |  PERFORM FROM public.enforcement_activity WHERE activity_id=patrol FOR UPDATE;
+ NEW   49 |  IF NOT FOUND OR crew_role NOT IN ('Officer','Team leader') OR nullif(trim(member),'') IS NULL THEN RAISE EXCEPTION 'Invalid assignment'; END IF;
+ NEW   50 |  IF crew_role='Team leader' AND EXISTS(SELECT FROM public.enforcement_assignment WHERE activity_id=patrol AND role='Team leader') THEN RAISE EXCEPTION 'Leader already assigned'; END IF;
+ NEW   51 |  INSERT INTO public.enforcement_assignment(traffic_police_id,activity_id,assigned_date,role) VALUES(member,patrol,localtimestamp,crew_role);
+ NEW   52 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW   53 | END $$;
+ NEW   54 |
+ NEW   55 | CREATE PROCEDURE public.sp_remove_enforcement_crew(officer text, patrol text, member text)
+ NEW   56 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   57 | BEGIN
+ NEW   58 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW   59 |  DELETE FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member AND role='Officer';
+ NEW   60 |  IF NOT FOUND THEN RAISE EXCEPTION 'Missing officer or protected leader'; END IF;
+ NEW   61 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW   62 | END $$;
+ NEW   63 |
+ NEW   64 | CREATE PROCEDURE public.sp_record_patrol_violation(officer text, source_id text, kind text, person text, happened timestamp, notes text, OUT id text)
+ NEW   65 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   66 | BEGIN
+ NEW   67 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW   68 |  IF nullif(trim(source_id),'') IS NULL OR nullif(trim(person),'') IS NULL THEN RAISE EXCEPTION 'Missing source or person'; END IF;
+ NEW   69 |  id := public.fn_generate_enforcement_id('VIO');
+ NEW   70 |  INSERT INTO public.traffic_violation(violation_id,case_id,violation_type_id,identity_id,activity_id,violation_date,description)
+ NEW   71 |  VALUES(id,NULL,kind,person,source_id,happened,notes);
+ NEW   72 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW   73 | END $$;
+ NEW   74 |
+ NEW   75 | CREATE PROCEDURE public.sp_record_case_violation(officer text, source_id text, kind text, person text, happened timestamp, notes text, OUT id text)
+ NEW   76 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   77 | BEGIN
+ NEW   78 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW   79 |  IF nullif(trim(source_id),'') IS NULL OR nullif(trim(person),'') IS NULL THEN RAISE EXCEPTION 'Missing source or person'; END IF;
+ NEW   80 |  id := public.fn_generate_enforcement_id('VIO');
+ NEW   81 |  INSERT INTO public.traffic_violation(violation_id,case_id,violation_type_id,identity_id,activity_id,violation_date,description)
+ NEW   82 |  VALUES(id,source_id,kind,person,NULL,happened,notes);
+ NEW   83 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW   84 | END $$;
+ NEW   85 |
+ NEW   86 | CREATE PROCEDURE public.sp_record_violation_evidence(officer text, violation text, notes text, path text, kind text, uploaded timestamp, OUT id text)
+ NEW   87 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   88 | BEGIN
+ NEW   89 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW   90 |  id := public.fn_generate_enforcement_id('VEV');
+ NEW   91 |  INSERT INTO public.violation_evidence(violation_evidence_id,violation_id,description,file_path,evidence_type,uploaded_at)
+ NEW   92 |  VALUES(id,violation,notes,path,kind,uploaded);
+ NEW   93 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW   94 | END $$;
+ NEW   95 |
+ NEW   96 | CREATE PROCEDURE public.sp_record_enforcement_outcome(officer text, violation text, kind text, recorded timestamp, notes text, OUT id text)
+ NEW   97 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   98 | BEGIN
+ NEW   99 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW  100 |  IF kind NOT IN ('Summons issued','Warning','Vehicle impounded','Referred to court') THEN RAISE EXCEPTION 'Invalid outcome'; END IF;
+ NEW  101 |  id := public.fn_generate_enforcement_id('OUT');
+ NEW  102 |  INSERT INTO public.enforcement_outcome(outcome_id,outcome_type,outcome_date,outcome_status,description,recorded_by_traffic_police_id,violation_id)
+ NEW  103 |  VALUES(id,kind,recorded,'Pending',notes,officer,violation);
+ NEW  104 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW  105 | END $$;
+ NEW  106 |
+ NEW  107 | GRANT USAGE ON SEQUENCE public.seq_enforcement_id TO roadsafe_najib;
+ NEW  108 | GRANT EXECUTE ON FUNCTION public.fn_generate_enforcement_id(text) TO roadsafe_najib;
+ NEW  109 | GRANT EXECUTE ON FUNCTION public.fn_set_enforcement_actor(text) TO roadsafe_najib;
+ NEW  110 | GRANT EXECUTE ON PROCEDURE public.sp_plan_enforcement_activity(text, text, text, timestamp, timestamp, numeric, numeric, text, text[]) TO roadsafe_najib;
+ NEW  111 | GRANT EXECUTE ON PROCEDURE public.sp_update_enforcement_activity_status(text, text, text) TO roadsafe_najib;
+ NEW  112 | GRANT EXECUTE ON PROCEDURE public.sp_add_enforcement_crew(text, text, text, text) TO roadsafe_najib;
+ NEW  113 | GRANT EXECUTE ON PROCEDURE public.sp_remove_enforcement_crew(text, text, text) TO roadsafe_najib;
+ NEW  114 | GRANT EXECUTE ON PROCEDURE public.sp_record_patrol_violation(text, text, text, text, timestamp, text) TO roadsafe_najib;
+ NEW  115 | GRANT EXECUTE ON PROCEDURE public.sp_record_case_violation(text, text, text, text, timestamp, text) TO roadsafe_najib;
+ NEW  116 | GRANT EXECUTE ON PROCEDURE public.sp_record_violation_evidence(text, text, text, text, text, timestamp) TO roadsafe_najib;
+ NEW  117 | GRANT EXECUTE ON PROCEDURE public.sp_record_enforcement_outcome(text, text, text, timestamp, text) TO roadsafe_najib;
```

</details>

<details>
<summary>🟩 Added · 07_views.sql · −0 / +14</summary>

[database/enforcement_pgsql/07_views.sql](database/enforcement_pgsql/07_views.sql)

🟩 Added · [NEW 1–14](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/07_views.sql#L1-L14)

```diff
+ NEW    1 | CREATE VIEW public.vw_enforcement_summary AS
+ NEW    2 |  SELECT a.activity_id,a.activity_name,a.start_time,a.status,
+ NEW    3 |  (SELECT count(*) FROM public.enforcement_assignment e WHERE e.activity_id=a.activity_id) crew_count,
+ NEW    4 |  (SELECT count(*) FROM public.traffic_violation v WHERE v.activity_id=a.activity_id) violation_count
+ NEW    5 |  FROM public.enforcement_activity a;
+ NEW    6 | CREATE VIEW public.vw_violation_details AS
+ NEW    7 |  SELECT v.violation_id,v.violation_date,v.case_id,v.activity_id,t.violation_name,
+ NEW    8 |  (SELECT count(*) FROM public.violation_evidence e WHERE e.violation_id=v.violation_id) evidence_count,
+ NEW    9 |  (SELECT o.outcome_type FROM public.enforcement_outcome o WHERE o.violation_id=v.violation_id
+ NEW   10 |  ORDER BY o.outcome_date DESC,o.outcome_id DESC LIMIT 1) latest_outcome
+ NEW   11 |  FROM public.traffic_violation v JOIN public.violation_type t USING(violation_type_id);
+ NEW   12 | CREATE VIEW public.vw_violation_statistics AS
+ NEW   13 |  SELECT violation_name,count(*) AS total FROM public.vw_violation_details GROUP BY violation_name;
+ NEW   14 | GRANT SELECT ON public.vw_enforcement_summary, public.vw_violation_details, public.vw_violation_statistics TO roadsafe_najib;
```

</details>

<details>
<summary>🟩 Added · 08_demo.sql · −0 / +36</summary>

[database/enforcement_pgsql/08_demo.sql](database/enforcement_pgsql/08_demo.sql)

🟩 Added · [NEW 1–36](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/08_demo.sql#L1-L36)

```diff
+ NEW    1 | \set ON_ERROR_STOP on
+ NEW    2 | BEGIN;
+ NEW    3 | DO $$
+ NEW    4 | DECLARE a text;
+ NEW    5 | BEGIN
+ NEW    6 |  CALL public.sp_plan_enforcement_activity('DEMO_A','Demo','Patrol',localtimestamp,NULL,2.2,102.2,NULL,ARRAY['DEMO_A'],a);
+ NEW    7 |  CALL public.sp_add_enforcement_crew('DEMO_A',a,'DEMO_B','Officer');
+ NEW    8 |  CALL public.sp_remove_enforcement_crew('DEMO_A',a,'DEMO_B');
+ NEW    9 |  BEGIN
+ NEW   10 |   CALL public.sp_remove_enforcement_crew('DEMO_A',a,'DEMO_A');
+ NEW   11 |   RAISE EXCEPTION 'Unprotected leader' USING ERRCODE='23514';
+ NEW   12 |  EXCEPTION WHEN raise_exception OR SQLSTATE 'RS003' THEN RAISE NOTICE 'Leader protected';
+ NEW   13 |  END;
+ NEW   14 |  CALL public.sp_update_enforcement_activity_status('DEMO_A',a,'Ongoing');
+ NEW   15 |  PERFORM set_config('demo.patrol',a,true);
+ NEW   16 | END $$;
+ NEW   17 | SELECT set_config('demo.type',(SELECT violation_type_id FROM public.violation_type LIMIT 1),true);
+ NEW   18 | DO $$
+ NEW   19 | DECLARE a text:=current_setting('demo.patrol'); typ text:=current_setting('demo.type');
+ NEW   20 |  v text; other_id text; attachment text; result_id text;
+ NEW   21 | BEGIN
+ NEW   22 |  CALL public.sp_record_patrol_violation('DEMO_A',a,typ,'DEMO_PERSON',localtimestamp,NULL,v);
+ NEW   23 |  CALL public.sp_record_case_violation('DEMO_A','DEMO_CASE',typ,'DEMO_PERSON',localtimestamp,NULL,other_id);
+ NEW   24 |  CALL public.sp_record_violation_evidence('DEMO_A',v,NULL,'demo/example.jpg','Photo',localtimestamp,attachment);
+ NEW   25 |  CALL public.sp_record_enforcement_outcome('DEMO_A',v,'Warning',localtimestamp,NULL,result_id);
+ NEW   26 |  IF NOT EXISTS(SELECT FROM public.vw_violation_details WHERE violation_id=v AND evidence_count=1 AND latest_outcome='Warning')
+ NEW   27 |  OR NOT EXISTS(SELECT FROM public.vw_enforcement_summary WHERE activity_id=a AND crew_count=1 AND violation_count=1 AND status='Ongoing')
+ NEW   28 |  THEN RAISE EXCEPTION 'Unexpected view results'; END IF;
+ NEW   29 | END $$;
+ NEW   30 | SELECT operation,relation_name,actor,before_row->>'status' AS old_status,after_row->>'status' AS new_status
+ NEW   31 |  FROM public.enforcement_audit_log WHERE transaction_id=txid_current() ORDER BY audit_id;
+ NEW   32 | DO $$ BEGIN
+ NEW   33 |  IF (SELECT count(*) FROM public.enforcement_audit_log WHERE transaction_id=txid_current() AND actor='DEMO_A')<>9
+ NEW   34 |  THEN RAISE EXCEPTION 'Expected nine audit entries'; END IF;
+ NEW   35 | END $$;
+ NEW   36 | ROLLBACK;
```

</details>

<details>
<summary>🟩 Added · 09_manual_audit.sql · −0 / +13</summary>

[database/enforcement_pgsql/09_manual_audit.sql](database/enforcement_pgsql/09_manual_audit.sql)

🟩 Added · [NEW 1–13](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/09_manual_audit.sql#L1-L13)

```diff
+ NEW    1 | BEGIN READ ONLY;
+ NEW    2 | SELECT audit_id,recorded_at,db_login,actor,relation_name,operation,
+ NEW    3 |  before_row->>'status' AS old_status,after_row->>'status' AS new_status
+ NEW    4 | FROM public.enforcement_audit_log ORDER BY audit_id DESC LIMIT 50;
+ NEW    5 | SELECT relation_name,operation,count(*) AS changes,
+ NEW    6 |  count(*) FILTER(WHERE actor IS NULL) AS unattributed
+ NEW    7 | FROM public.enforcement_audit_log WHERE recorded_at >= now()-interval '7 days'
+ NEW    8 | GROUP BY relation_name,operation ORDER BY 1,2;
+ NEW    9 | SELECT tgrelid::regclass,tgname,tgenabled FROM pg_trigger WHERE tgfoid=to_regprocedure('public.fn_audit_enforcement_change()') AND NOT tgisinternal;
+ NEW   10 | SELECT proname AS procedure_name, pg_get_function_identity_arguments(oid) AS arguments
+ NEW   11 | FROM pg_proc WHERE pronamespace='public'::regnamespace AND prokind='p'
+ NEW   12 |  AND proname IN ('sp_plan_enforcement_activity', 'sp_update_enforcement_activity_status', 'sp_add_enforcement_crew', 'sp_remove_enforcement_crew', 'sp_record_patrol_violation', 'sp_record_case_violation', 'sp_record_violation_evidence', 'sp_record_enforcement_outcome') ORDER BY 1,2;
+ NEW   13 | COMMIT;
```

</details>

<details>
<summary>🟩 Added · 10_status_times.sql · −0 / +25</summary>

[database/enforcement_pgsql/10_status_times.sql](database/enforcement_pgsql/10_status_times.sql)

🟩 Added · [NEW 1–25](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/10_status_times.sql#L1-L25)

```diff
+ NEW    1 | -- Apply once after install.sql using the same administrator.
+ NEW    2 | -- Preserve the original three-argument version for the existing demo.
+ NEW    3 | \set ON_ERROR_STOP on
+ NEW    4 | BEGIN;
+ NEW    5 | DO $$ BEGIN
+ NEW    6 |  IF current_database() <> 'roadsafe_enforcement' THEN RAISE EXCEPTION 'Wrong database'; END IF;
+ NEW    7 | END $$;
+ NEW    8 | -- RoadSafe v2 — Check the expected status and update both times in one write. Keep the original signature.
+ NEW    9 | CREATE PROCEDURE public.sp_update_enforcement_activity_status(
+ NEW   10 |  officer text, patrol text, new_status text, expected_status text,
+ NEW   11 |  starts timestamp, ends timestamp
+ NEW   12 | )
+ NEW   13 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   14 | BEGIN
+ NEW   15 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW   16 |  UPDATE public.enforcement_activity
+ NEW   17 |  SET status=new_status,start_time=starts,end_time=ends
+ NEW   18 |  WHERE activity_id=patrol AND status=expected_status
+ NEW   19 |  AND ((status='Planned' AND new_status IN ('Ongoing','Cancelled'))
+ NEW   20 |    OR (status='Ongoing' AND new_status IN ('Completed','Cancelled')));
+ NEW   21 |  IF NOT FOUND THEN RAISE EXCEPTION 'Missing patrol, stale status or invalid transition'; END IF;
+ NEW   22 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW   23 | END $$;
+ NEW   24 | GRANT EXECUTE ON PROCEDURE public.sp_update_enforcement_activity_status(text, text, text, text, timestamp, timestamp) TO roadsafe_najib;
+ NEW   25 | COMMIT;
```

</details>

<details>
<summary>🟩 Added · 11_status_demo.sql · −0 / +21</summary>

[database/enforcement_pgsql/11_status_demo.sql](database/enforcement_pgsql/11_status_demo.sql)

🟩 Added · [NEW 1–21](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/11_status_demo.sql#L1-L21)

```diff
+ NEW    1 | \set ON_ERROR_STOP on
+ NEW    2 | -- RoadSafe v2 — Simulate two competing updates and roll back the synthetic patrol after checking the times.
+ NEW    3 | BEGIN;
+ NEW    4 | DO $$
+ NEW    5 | DECLARE a text;
+ NEW    6 | BEGIN
+ NEW    7 |  CALL public.sp_plan_enforcement_activity('TEST_A','Time demo','Patrol','2026-01-01 12:00','2026-01-01 15:00',NULL,NULL,NULL,ARRAY['TEST_A'],a);
+ NEW    8 |  CALL public.sp_update_enforcement_activity_status('TEST_A',a,'Ongoing','Planned','2026-01-01 11:30','2026-01-01 15:00');
+ NEW    9 |  BEGIN
+ NEW   10 |   CALL public.sp_update_enforcement_activity_status('TEST_A',a,'Completed','Planned','2026-01-01 11:30','2026-01-01 14:00');
+ NEW   11 |   RAISE EXCEPTION 'Stale update accepted' USING ERRCODE='23514';
+ NEW   12 |  EXCEPTION WHEN raise_exception THEN RAISE NOTICE 'Stale update blocked'; END;
+ NEW   13 |  CALL public.sp_update_enforcement_activity_status('TEST_A',a,'Completed','Ongoing','2026-01-01 11:30','2026-01-01 14:00');
+ NEW   14 |  PERFORM set_config('demo.id',a,true);
+ NEW   15 | END $$;
+ NEW   16 | DO $$ BEGIN
+ NEW   17 |  IF NOT EXISTS(SELECT FROM public.enforcement_activity WHERE activity_id=current_setting('demo.id')
+ NEW   18 |  AND status='Completed' AND start_time='2026-01-01 11:30' AND end_time='2026-01-01 14:00')
+ NEW   19 |  THEN RAISE EXCEPTION 'Unexpected patrol times'; END IF;
+ NEW   20 | END $$;
+ NEW   21 | ROLLBACK;
```

</details>

<details>
<summary>🟩 Added · 12_hub_crew.sql · −0 / +44</summary>

[database/enforcement_pgsql/12_hub_crew.sql](database/enforcement_pgsql/12_hub_crew.sql)

🟩 Added · [NEW 1–44](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/12_hub_crew.sql#L1-L44)

```diff
+ NEW    1 | -- Run after 10_status_times.sql. Keep the Hub's existing leader handover rules.
+ NEW    2 | \set ON_ERROR_STOP on
+ NEW    3 | BEGIN;
+ NEW    4 | SET LOCAL lock_timeout='5s';
+ NEW    5 | DO $$ BEGIN
+ NEW    6 |  IF current_database() <> 'roadsafe_enforcement' OR
+ NEW    7 |     to_regprocedure('public.sp_update_enforcement_activity_status(text,text,text,text,timestamp,timestamp)') IS NULL
+ NEW    8 |  THEN RAISE EXCEPTION 'Check the database and apply script 10 first'; END IF;
+ NEW    9 | END $$;
+ NEW   10 | CREATE OR REPLACE PROCEDURE public.sp_add_enforcement_crew(officer text, patrol text, member text, crew_role text)
+ NEW   11 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   12 | BEGIN
+ NEW   13 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW   14 |  PERFORM FROM public.enforcement_activity WHERE activity_id=patrol FOR UPDATE;
+ NEW   15 |  IF NOT FOUND OR EXISTS(SELECT FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member)
+ NEW   16 |  THEN RAISE EXCEPTION 'Missing activity or duplicate officer' USING ERRCODE='RS001'; END IF;
+ NEW   17 |  IF crew_role IS NULL OR crew_role NOT IN ('Officer','Team leader') OR nullif(trim(member),'') IS NULL
+ NEW   18 |  THEN RAISE EXCEPTION 'Invalid assignment'; END IF;
+ NEW   19 |  IF crew_role='Team leader' THEN
+ NEW   20 |   UPDATE public.enforcement_assignment SET role='Officer' WHERE activity_id=patrol AND role='Team leader';
+ NEW   21 |  END IF;
+ NEW   22 |  INSERT INTO public.enforcement_assignment(traffic_police_id,activity_id,assigned_date,role)
+ NEW   23 |  VALUES(member,patrol,localtimestamp,crew_role);
+ NEW   24 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW   25 | END $$;
+ NEW   26 |
+ NEW   27 | CREATE OR REPLACE PROCEDURE public.sp_remove_enforcement_crew(officer text, patrol text, member text)
+ NEW   28 | LANGUAGE plpgsql SECURITY INVOKER SET search_path=pg_catalog,pg_temp AS $$
+ NEW   29 | DECLARE old_role text; replacement text;
+ NEW   30 | BEGIN
+ NEW   31 |  PERFORM public.fn_set_enforcement_actor(officer);
+ NEW   32 |  PERFORM FROM public.enforcement_activity WHERE activity_id=patrol FOR UPDATE;
+ NEW   33 |  SELECT role INTO old_role FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member;
+ NEW   34 |  IF NOT FOUND THEN RAISE EXCEPTION 'Missing officer' USING ERRCODE='RS002'; END IF;
+ NEW   35 |  SELECT traffic_police_id INTO replacement FROM public.enforcement_assignment
+ NEW   36 |  WHERE activity_id=patrol AND traffic_police_id<>member ORDER BY assigned_date,traffic_police_id LIMIT 1;
+ NEW   37 |  IF NOT FOUND THEN RAISE EXCEPTION 'Last officer' USING ERRCODE='RS003'; END IF;
+ NEW   38 |  DELETE FROM public.enforcement_assignment WHERE activity_id=patrol AND traffic_police_id=member;
+ NEW   39 |  IF old_role='Team leader' THEN
+ NEW   40 |   UPDATE public.enforcement_assignment SET role='Team leader' WHERE activity_id=patrol AND traffic_police_id=replacement;
+ NEW   41 |  END IF;
+ NEW   42 |  PERFORM set_config('roadsafe.actor','',true);
+ NEW   43 | END $$;
+ NEW   44 | COMMIT;
```

</details>

<details>
<summary>🟩 Added · backup.sh · −0 / +26</summary>

[database/enforcement_pgsql/backup.sh](database/enforcement_pgsql/backup.sh)

🟩 Added · [NEW 1–26](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/backup.sh#L1-L26)

```diff
+ NEW    1 | #!/bin/bash
+ NEW    2 | set -euo pipefail
+ NEW    3 | umask 077
+ NEW    4 | root=${BACKUP_DIR:-/var/backups/roadsafe/enforcement}
+ NEW    5 | mode=${1:-manual}
+ NEW    6 | case "$mode" in manual|daily) ;; *) exit 2;; esac
+ NEW    7 | mkdir -p "$root/$mode"
+ NEW    8 | cd "$root/$mode"
+ NEW    9 | exec 9>.lock
+ NEW   10 | flock -n 9 || exit 1
+ NEW   11 | name="roadsafe_$(date -u +%Y%m%dT%H%M%S%NZ).dump"
+ NEW   12 | tmp=$(mktemp .partial.XXXXXXXX)
+ NEW   13 | trap 'rm -f -- "$tmp"' EXIT
+ NEW   14 | pg_dump -w -Fc -d roadsafe_enforcement -f "$tmp"
+ NEW   15 | pg_restore --list "$tmp" >/dev/null
+ NEW   16 | pg_restore --file=/dev/null "$tmp"
+ NEW   17 | mv "$tmp" "$name"
+ NEW   18 | sha256sum "$name" > "$name.sha256"
+ NEW   19 | echo "Verified archive $PWD/$name"
+ NEW   20 | if [[ $mode != manual ]]; then
+ NEW   21 |  keep=7
+ NEW   22 |  mapfile -t files < <(find . -maxdepth 1 -name 'roadsafe_*.dump.sha256' -type f | LC_ALL=C sort -r)
+ NEW   23 |  for hash in "${files[@]:keep}"; do
+ NEW   24 |    rm -- "${hash%.sha256}" "$hash"
+ NEW   25 |  done
+ NEW   26 | fi
```

</details>

<details>
<summary>🟩 Added · check_triggers.sql · −0 / +12</summary>

[database/enforcement_pgsql/check_triggers.sql](database/enforcement_pgsql/check_triggers.sql)

🟩 Added · [NEW 1–12](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/check_triggers.sql#L1-L12)

```diff
+ NEW    1 | -- Read-only. Run before and after installation on roadsafe_enforcement.
+ NEW    2 | SELECT c.relname AS table_name, t.tgname AS trigger_name,
+ NEW    3 |        CASE t.tgenabled WHEN 'O' THEN 'enabled' WHEN 'D' THEN 'disabled'
+ NEW    4 |             WHEN 'R' THEN 'replica only' WHEN 'A' THEN 'always' END AS state,
+ NEW    5 |        pg_get_triggerdef(t.oid) AS definition
+ NEW    6 | FROM pg_trigger t
+ NEW    7 | JOIN pg_class c ON c.oid = t.tgrelid
+ NEW    8 | WHERE c.relnamespace = 'public'::regnamespace
+ NEW    9 |   AND c.relname IN ('violation_type','enforcement_activity','enforcement_assignment',
+ NEW   10 |                     'traffic_violation','violation_evidence','enforcement_outcome')
+ NEW   11 |   AND NOT t.tgisinternal
+ NEW   12 | ORDER BY 1,2;
```

</details>

<details>
<summary>🟩 Added · install.sql · −0 / +11</summary>

[database/enforcement_pgsql/install.sql](database/enforcement_pgsql/install.sql)

🟩 Added · [NEW 1–11](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/install.sql#L1-L11)

```diff
+ NEW    1 | \set ON_ERROR_STOP on
+ NEW    2 | BEGIN;
+ NEW    3 | SET LOCAL lock_timeout = '5s';
+ NEW    4 | DO $$ BEGIN
+ NEW    5 |  IF current_database() <> 'roadsafe_enforcement' THEN RAISE EXCEPTION 'Wrong database'; END IF;
+ NEW    6 | END $$;
+ NEW    7 | \ir 04_preflight.sql
+ NEW    8 | \ir 05_audit.sql
+ NEW    9 | \ir 06_writes.sql
+ NEW   10 | \ir 07_views.sql
+ NEW   11 | COMMIT;
```

</details>

<details>
<summary>🟩 Added · recover.sh · −0 / +23</summary>

[database/enforcement_pgsql/recover.sh](database/enforcement_pgsql/recover.sh)

🟩 Added · [NEW 1–23](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/recover.sh#L1-L23)

```diff
+ NEW    1 | #!/bin/bash
+ NEW    2 | set -euo pipefail
+ NEW    3 | file=$(realpath -e "${1:?Pass a trusted .dump path}")
+ NEW    4 | cd "$(dirname "$file")"
+ NEW    5 | name=$(basename "$file")
+ NEW    6 | [[ $name =~ ^roadsafe_[0-9]+T[0-9]+Z[.]dump$ ]] || exit 2
+ NEW    7 | expected=$(sha256sum "$name")
+ NEW    8 | [[ $expected == "$(cat "$name.sha256")" ]] || { echo 'Checksum mismatch' >&2; exit 1; }
+ NEW    9 | target="roadsafe_recovery_$(date -u +%Y%m%d_%H%M%S)_$$"
+ NEW   10 | createdb -w -T template0 "$target"
+ NEW   11 | echo "Recovery target $target"
+ NEW   12 | pg_restore -w --exit-on-error --single-transaction -d "$target" "$name"
+ NEW   13 | psql -X -w -v ON_ERROR_STOP=1 -d "$target" <<'SQL'
+ NEW   14 | SELECT current_database(),(SELECT count(*) FROM public.enforcement_activity) patrols,
+ NEW   15 |  (SELECT count(*) FROM public.traffic_violation) violations,
+ NEW   16 |  (SELECT count(*) FROM public.enforcement_assignment) crew,
+ NEW   17 |  (SELECT count(*) FROM public.violation_evidence) evidence,
+ NEW   18 |  (SELECT count(*) FROM public.enforcement_outcome) outcomes,
+ NEW   19 |  (SELECT count(*) FROM public.violation_type) types;
+ NEW   20 | SELECT count(*) AS procedures FROM pg_proc WHERE pronamespace='public'::regnamespace AND prokind='p'
+ NEW   21 |  AND proname IN ('sp_plan_enforcement_activity', 'sp_update_enforcement_activity_status', 'sp_add_enforcement_crew', 'sp_remove_enforcement_crew', 'sp_record_patrol_violation', 'sp_record_case_violation', 'sp_record_violation_evidence', 'sp_record_enforcement_outcome');
+ NEW   22 | SELECT count(*) AS audit_triggers FROM pg_trigger WHERE tgfoid=to_regprocedure('public.fn_audit_enforcement_change()') AND NOT tgisinternal;
+ NEW   23 | SQL
```

</details>

<details>
<summary>🟩 Added · roadsafe-enforcement.service · −0 / +8</summary>

[database/enforcement_pgsql/roadsafe-enforcement.service](database/enforcement_pgsql/roadsafe-enforcement.service)

🟩 Added · [NEW 1–8](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/roadsafe-enforcement.service#L1-L8)

```diff
+ NEW    1 | [Unit]
+ NEW    2 | Description=RoadSafe enforcement PostgreSQL backup
+ NEW    3 | After=postgresql.service
+ NEW    4 | [Service]
+ NEW    5 | Type=oneshot
+ NEW    6 | User=postgres
+ NEW    7 | UMask=0077
+ NEW    8 | ExecStart=/opt/roadsafe/backup.sh daily
```

</details>

<details>
<summary>🟩 Added · roadsafe-enforcement.timer · −0 / +8</summary>

[database/enforcement_pgsql/roadsafe-enforcement.timer](database/enforcement_pgsql/roadsafe-enforcement.timer)

🟩 Added · [NEW 1–8](https://github.com/njbnzm/roadsafe_v2/blob/1226f15fc0fdd8af58c84a0fd8c1eb75aeeb066a/database/enforcement_pgsql/roadsafe-enforcement.timer#L1-L8)

```diff
+ NEW    1 | [Unit]
+ NEW    2 | Description=Daily RoadSafe backup at 00:00 Malaysia time
+ NEW    3 | [Timer]
+ NEW    4 | OnCalendar=*-*-* 00:00:00 Asia/Kuala_Lumpur
+ NEW    5 | Persistent=false
+ NEW    6 | AccuracySec=1s
+ NEW    7 | [Install]
+ NEW    8 | WantedBy=timers.target
```

</details>
