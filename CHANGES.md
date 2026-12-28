# RoadSafe • Code review


## Enforcement Planning

**OLD** [c78ab05](https://github.com/njbnzm/roadsafe_v2/tree/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c) · **NEW** [587ef4b](https://github.com/njbnzm/roadsafe_v2/tree/587ef4b0a50d0999f41f2359010c9020d079e58a) · [Compare application changes](https://github.com/njbnzm/roadsafe_v2/compare/c78ab054e2ccdc1e72d6c8a5c829cd2bdee69e0c...587ef4b0a50d0999f41f2359010c9020d079e58a)

Only the planning Blade file needs replacing in the full Laravel site. Rebuild the site's Tailwind assets with `npm run build`. The Hub, database and shared map script are unchanged.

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
