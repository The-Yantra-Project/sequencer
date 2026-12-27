# Sequencer: app overview and screen inventory

Written as input for a UI redesign. Source: `apps/sequencer/lib/src/ui/*`, `README.md`, `docs/architecture.md`.

## 1. What the app is

A personal weekly planner. The user writes tasks as **todo.txt lines** with a duration. The app places them on **Google Calendar** around the events already there.

- Respects the user's **time slots** (for example "deep work 9-12, weekdays").
- Plans **travel time** between places (OpenStreetMap by default, Google Maps optional).
- **Splits** long tasks across days and **reshuffles** by priority.
- Never writes to the calendar without a **preview** the user approves.
- A small on-device model learns preferred times. The user can switch to a plain algorithm.
- Everything is stored on the device (SQLite). Google Calendar is the only sync channel.
- Targets: Linux desktop, Android, Chrome (one Flutter codebase, Material 3).

### Core loop

1. **Add** a task: `(A) Write report +work @deep dur:2h due:2026-12-30`
2. Task waits in the **Queue**.
3. Press **Schedule N tasks** and the app plans the week.
4. **Review the plan**: untick anything unwanted, answer trip questions.
5. **Apply**. Events are written to Google Calendar and appear in **Week**.
6. If the calendar changes later, a banner on Week offers **Review**.

### Task syntax shown as chips

| Tag | Meaning |
|---|---|
| `(A)` | Priority, A highest |
| `+project`, `@context` | Project and kind of work |
| `dur:90m` | Time needed |
| `due:2026-12-30` | Deadline |
| `win:09:00-13:00` | Preferred time window |
| `loc:gym` | Place |
| `by:drive/walk/bike/transit` | Travel mode |

### Block kinds (colour-coded everywhere)

| Kind | Meaning | Colour role |
|---|---|---|
| task | Planned task | primaryContainer |
| event | Existing calendar event, never moved | surfaceContainerHighest |
| travel | Travel block | tertiaryContainer |
| missed | Planned task whose time passed undone | errorContainer |
| done | Completed task, struck through | secondaryContainer |

## 2. Current look

- Material 3, seed colour `#0B6B5A` (teal green), light and dark themes, default fonts.
- Blocks use a 4px coloured left edge, 6px corner radius, tonal fill.
- Layout breakpoints: **720px** switches the bottom bar to a side rail. **840px** switches Week from phone layout to full grid.

## 3. Screen map

```
HomePage (shell: app bar + nav + FAB)
├── Week tab
│   ├── Wide (>=840px): AddTaskBar + header + WeekGridView
│   ├── Phone: "Add task" button + PhoneWeek
│   │   ├── Agenda view (AgendaPane)
│   │   └── Week view (CompactWeek)
│   ├── Add task bottom sheet
│   └── Jump to date dialog
├── Queue tab
├── Settings tab
│   ├── Time slots page ── slot editor dialog
│   ├── Places and travel page ── place editor dialog
│   └── Kinds of work page
└── Review the plan (full-screen dialog, opened from FAB or banner)
    └── "Which time would you have preferred?" dialog
```

## 4. Screens in detail

### 4.1 Home shell (`home_page.dart`)

- **App bar**: title "Sequencer", sync status text, sync button.
  - Status text values: `Signing in…`, `Syncing…`, `Not signed in`, `Sync problem`, `Synced 14:05`.
  - Sync button: spinner while syncing; `sync` icon when signed in; `sync_disabled` icon when signed out (tap goes to Settings).
- **Navigation**: three destinations, Week (`calendar_view_week`), Queue (`list_alt`), Settings (`tune`).
  - Narrow: bottom `NavigationBar`.
  - Wide (>=720px): left `NavigationRail` with labels.
- **Floating action button** (extended, `auto_awesome`): "Schedule 1 task" / "Schedule N tasks". Shown only when the queue is non-empty and the Settings tab is not open. Starts the plan and opens the review screen. If nothing would change, shows the snackbar "Nothing to change. Everything is already planned."
- Syncs automatically when the app resumes.

### 4.2 Week tab (`week_page.dart`)

Shared top area:
- **Add task**: inline text bar on wide screens, outlined button on phones (opens a bottom sheet).
- **Review banner** (tertiary card): "Your calendar changed. N planned tasks would have to move." with a **Review** button. Shown only when a calendar change affects plans.
- Linear progress bar while loading. Error text in red.
- Spinner while the week is not yet loaded.

**Wide layout: `WeekGridView`**
- Header row: week label, **Today** text button, previous and next week chevrons.
- Seven-day time grid, 52px per hour, hour labels in a 48px left gutter, day headers on top.
- Blocks positioned by time, minimum 18px tall, with tooltip and semantic label ("Task: Write report, 09:00 to 11:00").

**Phone layout: `PhoneWeek`**
- Header: month label, **Today**, week chevrons (week view only), filled-tonal **calendar** button (jump to date).
- `SegmentedButton`: **Agenda** | **Week**.
- **Agenda** (`agenda_pane.dart`): scrolling list of days that have items, across weeks.
  - Day headers: "Mon 29 Dec · today" (today in primary colour).
  - Rows are `DayItemTile`: time range column (88px), title, "Kind · subtitle · pinned by you".
  - "Show earlier than …" and "Show later than …" buttons at the ends.
  - Empty: "Nothing planned yet. Add a task and press Schedule."
- **Week** (`compact_week.dart`): all seven days at once as small coloured bars, 17px per hour.
  - Day letter headers, tap a day to select it (highlighted `secondaryContainer`).
  - Below the grid, the chosen day's items as `DayItemTile` rows.
  - **Open in agenda** button.

**Add task** (`add_task_bar.dart`)
- Single text field "Add a task" plus **Add** button. Also appears at the top of Queue.
- Hints below the field: "No duration yet. Add dur:1h so it can be scheduled." Parser warnings in red.
- Snackbar after adding without a duration: "Added. Add a duration such as dur:1h so it can be scheduled."

**Jump to date** (`jump_dialog.dart`): month calendar with previous/next month, buttons **Today**, **Cancel**, "Go to Mon 5 Jan".

### 4.3 Queue tab (`queue_page.dart`)

- Add task bar at top.
- Title "Waiting to be scheduled · N".
- List of tasks, each with: task text, `TodoChips` (priority highlighted, projects, contexts, duration, due, window, place, mode), red problem and warning lines, **Mark done** (check) and **Delete** buttons.
- Empty: "Nothing is waiting. New tasks appear here until you schedule them."

### 4.4 Review the plan (`preview_page.dart`)

Full-screen dialog. Close (X) means "Not now", which discards the plan. Back is blocked while a write is running.

- Intro: "Nothing is written to your calendar until you apply. Untick anything you do not want." (or "Nothing would change.")
- Note when the model was auto-switched off after many rejections.
- **Trip questions** (tertiary cards): "A long trip needs your answer. Home to Office by drive takes longer than your limit of N minutes." Buttons: **Reserve the full time**, **Reserve a set time** (asks minutes in a dialog), **Do not reserve**.
- **Change list**: checkbox per task, with:
  - kind label: New / Split into N parts / Moved / Pushed out / Unchanged (primary colour, bold)
  - new times per chunk
  - old times, struck through ("was …")
  - reason text, "No room this week. It stays in the queue."
- **Travel summary**: "Travel: 2 added, 1 removed." with lines "09:10: 20 min by drive, from the map" or "estimated".
- **Things to know**: warnings in grey, left-out tasks in red.
- **Bottom bar**: **Not now** (text) and **Apply N changes** (filled). Disabled while busy, blocked or empty.
- **Learning dialog** (sometimes, if enabled): "Which time would you have preferred?" with time choices and **None of these**.

### 4.5 Settings tab (`settings_page.dart`)

Single scrolling list, sections:

1. **Your week**: three navigation tiles with a summary subtitle each.
   - **Time slots** ("5 slots: Deep work, Admin, Evening")
   - **Places and travel**
   - **Kinds of work** ("4 contexts matched to a kind of work")
2. **Scheduler**:
   - `SegmentedButton`: **Algorithm** | **Decision model**
   - Notice when switched to the algorithm automatically, with **Try the model again**
   - Switches: **Learn from my choices**, **Switch back to the algorithm when I reject most proposals**, **Sometimes ask which time I would have preferred**
3. **Google Calendar** (`_GoogleSection`):
   - Signed out: Client ID and Client secret fields, **Save and sign in** or **Sign in with Google**. Waiting state: "Waiting for you in your browser…" with **Cancel**.
   - Signed in: **Choose which calendar to write to**, dropdown "New events are written to", "Sync while the app is open" interval chips, **Sync now**, **Sign out**.
4. **All settings**: raw TOML editor ("Settings (TOML)") with **Save settings** and **Reset to defaults**.

### 4.6 Time slots page (`slots_page.dart`)

- App bar "Time slots", extended FAB **Add slot**.
- `SlotsPreview`: a painted picture of the week showing all slots, with a legend and an accessibility label.
- List of slot cards: name, description line like "09:00-12:00 · Mon-Fri · only @deep, broken only if nothing else fits", delete button.
- **Reset to the default slots**.
- **Slot editor** (dialog or sheet): Name, start and end time pickers, Days chips (Mon-Sun) with **Every day / Weekdays / Weekends**, rule choice chips (free / context-only / blocked), "Contexts allowed" field (`@work @admin`), strength chips (never broken / broken only if nothing else fits), **Cancel**, **Save slot**.

### 4.7 Places and travel page (`places_page.dart`)

- App bar "Places and travel", FAB **Add place**.
- Place cards: name, address, "more" menu (**Make default**, **Delete**).
- **Travel times** section:
  - Provider choice chips: OpenStreetMap / Google Maps / estimate only.
  - Dropdown "How I usually travel".
  - Number field "Ask me before planning a trip longer than (minutes)".
  - OpenStreetMap: optional "Routing server (OSRM or Valhalla)" and "Address search server (Nominatim)" URL fields.
  - Google Maps: API key field (**Save key**, **Remove key**), stored in the system keyring.
- **Place editor**: Name (hint "Gym"), Address, "Tasks with these contexts go here" (`@work @admin`), **Cancel**, **Save place**.

### 4.8 Kinds of work page (`kinds_page.dart`)

- Maps each `@context` to a kind: **Deep work** (long quiet stretches), **Admin** (short routine tasks), **Health** (fixed time of day), **Errands** (away from desk).
- Row per mapping: "@writing is [Deep work v]" with a remove button.
- "Add a context" form: Context field (`@writing`), Kind dropdown, **Add**.

## 5. Redesign notes (observations, not decisions)

- The app is **data-dense and utilitarian**: default Material 3 components, little visual identity, no custom type.
- The strongest visual idea already present is the **colour-coded block language** (section 1). A redesign should keep five distinguishable kinds, including for colour-blind users, since only the 4px edge and fill carry the difference.
- **Week grid** and **agenda rows** share one block style but two separate implementations (`_BlockTile`, `DayItemTile`).
- **Review the plan** is the key trust moment (nothing is written until approved) and is currently a plain checkbox list. It is the highest-value screen to redesign.
- **Settings** mixes configuration, account connection, and a raw TOML editor in one scroll. Candidates to split: Account, Scheduler, Week rules, Advanced.
- Empty states are plain grey text with no illustration or action.
- Accessibility work already exists (semantic labels on blocks, slot preview, day buttons). Keep it.
- Constraints to preserve: works at 360px phone width and wide desktop, light and dark, offline in browser.
