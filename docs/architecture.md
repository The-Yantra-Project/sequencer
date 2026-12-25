# Sequencer architecture

Status: design, no code yet. Screens and flow: https://claude.ai/artifact/VsiwnXxxdHh23jWEwWWmnt

## 1. Goals and constraints

A personal planner that places tasks on Google Calendar around events the user created, reshuffles by priority, splits long tasks across days, and adds travel time between places.

| Constraint | Decision |
|---|---|
| Targets | Linux desktop, Android, Chrome (web) from one Flutter codebase |
| Data location | On-device only. Google Calendar is the sync channel |
| Network use | Google Calendar API, and one travel provider (Google Maps, OpenStreetMap-compatible, or off) |
| Task format | todo.txt with extensions |
| Storage | SQLite for tasks, state, caches and the settings document; TOML as the settings format |
| Changes to the calendar | Never written without a preview the user applies |
| Smart scheduling | Switchable: Algorithm, or Decision model (small scorer, about 100 KB, trained from scratch) |
| Rust | Not in the prototype. The scheduler core sits behind an interface so it can be ported later |

## 2. Layers

Dependencies point downward only. The scheduler core has no Flutter or I/O imports, so it is testable with plain `dart test` and portable. A test that needs two sibling packages lives in the higher one: the sync tests are in `packages/app/test`, because they use `PlanningService` and the Calendar sync together.

```
ui/            Flutter screens, view models (state management)
app/           use cases: AddTask, ScheduleQueue, ApplyProposal, Sync, Reshuffle
core/          pure Dart: todotxt, model, solver, scorer, travel rules, diff
data/          drift (SQLite), settings storage, secure key storage
integrations/  google_calendar, travel providers (google, osm, estimate)
```

Packages (each has its own pubspec; they depend on each other by path):

```
packages/core            todotxt parser/serializer, domain types, settings, solver, travel blocks,
                         feature extraction, linear scorer with online learning, diff
packages/data            drift schema, repositories, settings
packages/app             planning use cases: PlanningService, PreviewSession, WeekGrid, time zones
packages/integrations    Google Calendar sync, travel times from OpenStreetMap or Google Maps
apps/sequencer           Flutter app (Linux, Android and browser builds)
tools/train              Python (uv) synthetic data and training, exports weights.json
```

Libraries in use: `drift` and `sqlite3` 3.x (SQLite is bundled by the package's build hook, so no system library is needed), `toml`, `http` for the Calendar REST calls, `intl` and `path_provider` in the app. State in the app is one `ChangeNotifier` controller with an `InheritedNotifier`, so there is no state library to keep up to date. `flutter_secure_storage` keeps secrets on Linux and Android. In the browser drift runs SQLite compiled to WASM in a web worker (see section 11).

## 3. Domain model

```
Task        id, line (canonical todo.txt text), status, priority, due, duration, window, place, travelMode,
            context[], project[], splittable, createdAt
Placement   id, taskId, start, end, chunkIndex, chunkCount, calendarEventId?, state
Event       id, calendarId, start, end, title, location?, ownership (protected | owned), etag
TravelBlock id, fromPlacementId, toPlacementId, start, end, mode, minutes, source (google|osm|estimate), calendarEventId?
Place       id, name, address, lat, lng, contexts[]
Slot        start, end, kind (free | context | blocked), context?, days   (from settings)
Proposal    placements to add/move/remove, travel to add/remove, warnings, decisions needed, scorer + confidence
```

Placement states: `proposed`, `scheduled`, `done`, `missed`. A task is `missed` when its placement end passes without completion, which triggers a reschedule proposal.

## 4. todo.txt grammar

Standard todo.txt, plus these `key:value` tags. Unknown tags are kept and round-tripped.

| Tag | Example | Meaning |
|---|---|---|
| priority | `(A)` to `(Z)` | A is highest. Lowest priority is pushed first |
| `+project`, `@context` | `+work @deep` | Standard |
| `dur:` | `dur:90m`, `dur:2h`, `dur:1h30m` | Total time needed |
| `due:` | `due:2026-12-30` | Deadline. If it cannot be met, priority is raised step by step until a slot is found, with a warning |
| `win:` | `win:09:00-13:00` | Preferred time window. A violation is a warning, never a block |
| `loc:` | `loc:gym`, `loc:"12 Elm St"` | Named place or free-text address |
| `by:` | `by:transit` (`drive`, `walk`, `bike`) | Travel mode for this task |
| `split:` | `split:no` | Default is splittable when longer than one slot |
| `own:seq` | `own:seq` | Marks items created by the app |
| `id:` | `id:7f3a` | Stable id used to find the task from its calendar event |

Rules:
- A calendar event whose description contains a valid todo.txt line is adopted: the app adds `own:seq` and an `id:` and treats it as movable.
- An event with no notation is `protected`: read, never moved.
- The parser is total. Any line parses to a task plus a list of warnings (for example an unparsable `dur:`), and never throws.
- Serialisation keeps the original token order so the user's file diffs cleanly.
- A tag value with spaces is quoted: `loc:"12 Elm St"`. A value that starts with `//` (a URL) or a word such as `10:30` is plain text, not a tag.
- When a duplicate tag appears the first one is used and the rest are reported. Unknown tags are kept as written.
- Completing a task follows the todo.txt rule: `x`, the completion date, then the creation date. The priority moves into a `pri:` tag so reopening can restore it.
- Runs of spaces collapse to one when a line is written back. Nothing else changes.
- Mapping to a schedulable task (`toTask`) needs `dur:`; durations round up to whole 25-minute slots. A `loc:` that is not a known place is kept and flagged for geocoding. A `due:` outside the planning week is clamped to the first or last day.

## 5. SQLite schema (drift)

Built in `packages/data`. Times are stored as UTC and read back as local times, so compare with `isAtSameMomentAs`, and are kept to the second. Schema version 1 is dumped to `drift_schemas/` for migration tests.

```
tasks(id PK, line, status, priority, due, duration_min, win_start_min, win_end_min, place, travel_mode,
      splittable, owned, created_at, completed_at)         -- line is the source of truth; other columns are derived
task_tags(task_id FK, kind, value)                         -- projects and contexts; cascades with the task
placements(id PK, task_id FK, chunk_idx, chunk_count, start_at, end_at, slots, state, pinned, event_id)
calendar_events(id, calendar_id, start_at, end_at, title, location, ownership, etag, updated_at, task_id)
travel_blocks(id PK, from_key, to_key, start_at, end_at, mode, minutes, source, event_id)   -- unique (from_key, to_key)
travel_cache(key PK, provider, minutes, meters, fetched_at)
travel_rules(from_place, to_place, mode, policy, fixed_minutes)                             -- PK on the three keys
places(id PK, name unique, address, lat, lng)
place_contexts(place_id FK, context)
sync_states(calendar_id PK, sync_token, last_sync_at)
decisions(id PK, proposal_id, task_id, candidates_json, accepted, mode, created_at)        -- scorer training log
scorer_states(id = 1, weights_json, decisions_seen, updated_at)                            -- learned weights
app_settings(id = 1, toml, version, updated_at)                                             -- the settings document
user_moves(id PK, task_id, chunk_idx, from_start, to_start, to_end, slots, source, created_at, learned_at)  -- times the user chose
feedback_asks(id PK, task_id, asked_at, answered_at, picked)                                -- questions asked, to keep them occasional
app_state(key PK, value)                                                                    -- small per-device facts, such as when the model last had a fresh start
```

Rules the code relies on:
- Foreign keys are enforced. SQLite ignores them unless switched on per connection, so open the database with `setup: SequencerDatabase.configure`. Opening without it throws instead of silently skipping cascades.
- Drift did not emit the foreign key clauses from `.references()` in this setup, so they are written as explicit column constraints. A test fails if they go missing.
- Placements and travel blocks use absolute times. The week grid (slot index) is a view the app builds from the week start.
- `replaceBlocks` keeps the calendar event id of a travel block that has not moved, so it is updated in place, not deleted and recreated.
- Accept rate for the switch back to Algorithm is computed from `decisions` where `mode = 'model'`.

Migrations are versioned with drift. Settings do not live in SQLite.

## 6. Settings (TOML)

The settings are one TOML document, stored as text in the database and edited through the Settings screen. A phone has no user-editable config folder and Chrome has no filesystem, so the file is not the storage. TOML is the format for saving, import and export:
- **Storage:** one row in the database holds the document and a version number. Every platform behaves the same.
- **Export and import:** the share sheet and file picker on Android, a download and upload in Chrome, and on Linux an optional `config.toml` in the config folder for people who like editing files.
- **Per device:** settings do not sync between devices. Moving them is an export on one device and an import on the other. A hidden calendar event could sync them later if the drift annoys you.
- **Never in the document:** the Google Maps key and OAuth tokens (secure storage), and the learned scorer weights and decision history (the database, per device).
- **Places:** the document is the source. Saving it upserts the `places` table, which adds geocoded coordinates, and removes places that are no longer listed.

The model lives in `packages/core/lib/src/settings.dart`, with no file access, so it works on every target. `parseSettings` never throws: a bad value becomes a warning naming its path and falls back to its default, invalid TOML returns the defaults with an error message, and unknown keys, tables and keys inside list entries are kept and written back. `settingsToToml` writes a document that reads back to the same settings.

```toml
version = 1

[time]
time_zone = "device"             # or a name such as Europe/London
week_start = "monday"            # monday | sunday | saturday

[scheduling]
buffer_min = 0                   # extra empty time kept beside any neighbour on the same day, rounded up to whole 30 min slots; the 5 min break is already inside each slot
max_chunks_per_day = 2

[scheduler]
mode = "decision_model"          # or "algorithm"
learn = true
switch_back_on_rejection = true  # fall back to the algorithm when most proposals are rejected
rejection_limit = 0.6            # share of the last window that counts as most
rejection_window = 10
retry_model_after_days = 14      # after a switch back, give the model a fresh chance this long after its last decision (0 = never on its own)
ask_feedback = true              # sometimes ask which time you would have preferred, after a rejection
max_questions_per_week = 3

[[slot]]
name = "Sleep"
start = "23:00"
end = "07:00"                    # an end before the start crosses midnight
days = "daily"                   # daily | weekdays | weekends | mon-fri | sat,sun | fri-mon
rule = "blocked"                 # free | context | blocked
severity = "hard"                # hard | soft

[[slot]]
name = "Office hours"
start = "09:00"
end = "17:00"
days = "mon-fri"
rule = "context"
contexts = ["work", "admin"]
severity = "soft"

[travel]
provider = "osm"                 # google | osm | off
default_mode = "drive"
ask_over_min = 90
osm_routing_url = ""             # any OSRM or Valhalla compatible server
osm_geocoding_url = ""           # any Nominatim compatible server

[[place]]
name = "Home"
address = ""
contexts = ["home"]

[calendars]
read = ["*"]
write = "primary"
sync_interval_min = 15           # while the app is open; 0 = only when asked

[context_kinds]                  # which kind of work a context means
deep = "deep"
admin = "admin"
health = "health"
errand = "errand"
```

Rules the model enforces:
- The slot grid is fixed at 30 minutes (25 of work and 5 of break), so those are not settings.
- A slot with a missing name, a bad time, equal start and end, or unreadable days is skipped with a warning. A context slot with no contexts is treated as free. Contexts are lowercased and lose a leading `@`.
- Duplicate place names (ignoring case) are skipped. Places are numbered in the order listed, and the first place listing a context is that context's default.
- `compileSlots` turns the slot list into a grid per weekday of 30 minute cells. A blocked slot covers every cell it touches, so a rule is never softened by rounding. Free and context slots cover only cells they fully contain. Where rules overlap, a hard block beats a soft block, then a context rule, then free time, and overlapping context rules combine their contexts.
- The time zone name is checked for shape only. The core has no zone database, so whether the zone exists is the app's check.
- The solver reads the compiled grid through `Options.rules` (a `SlotRules` laid over the planning week, starting on the week's first weekday). With no rules it falls back to waking hours of 07:00 to 22:00, which is also what the scorer was trained on. The trainer still simulates that shorter day, so a retrain with the real slot rules is open.

## 7. Google Calendar sync

Built in `packages/integrations`. The sync logic talks to a small `CalendarGateway` interface, so it is tested against an in-memory fake that behaves like Google (sync tokens, expiry, etags, cancelled events). `GoogleCalendarGateway` is the real implementation, over the Calendar REST API. It was tested against recorded request and response shapes, never against Google itself.

**Signing in.** The user creates their own OAuth client in Google Cloud (type Desktop app) and pastes its client ID and secret into the app. They stay in the system keyring and are never in the repository. The app asks for four scopes: `openid`, `email`, `calendar.events` and `calendar.calendarlist.readonly`. That is enough to read and write events and list calendars, and nothing more.

The flow is the loopback flow Google allows for installed apps. A small server listens on `127.0.0.1` on a port the system picks, and the browser is sent to Google. Google redirects back to that address with a one-time code. The request carries a random `state` and a PKCE challenge, and the code is exchanged together with the matching verifier, so a program that only sees the redirect cannot use the code. Stray requests to the port are ignored, waiting stops after five minutes or when the user cancels, and the port is closed afterwards.

Tokens are stored as one value in the keyring. An access token about to expire is refreshed, with simultaneous callers sharing one refresh. A request answered with 401 gets one forced refresh and one retry. If Google no longer accepts the sign-in (`invalid_grant`) the stored tokens are deleted and the app asks the user to sign in again. Signing out revokes the sign-in at Google and forgets it locally even when offline. The loopback code uses `dart:io`, so it is in a separate library that a browser build does not include.

On Android the same flow is used. It is untested there, and Google may prefer its own Android sign-in for that platform, which would replace only the sign-in step. In a browser the loopback flow is impossible and a page cannot hold a client secret, so it uses Google's token flow instead: the page loads Google's sign-in script, which opens a pop-up and hands back an access token that lasts about an hour. There is no refresh token, so after an hour the app counts as signed out and asks for a new sign-in, and nothing else is lost. The client is of the type Web application, needs no secret, and the page's own address must be listed as an authorised JavaScript origin. The token lives in session storage, so it goes when the tab closes, and the client ID and the Maps key live in local storage. A web page cannot hide anything from someone with its developer tools open, so those are not protected, and the Maps key should be restricted to the page's address in Google Cloud.

**When:** `sync(now)` runs `pull` then `push`. In the app, sync runs when it starts (if signed in), after a plan is applied, and from the Sync button. A sync pulls, learns from times the user chose, pushes, and then checks whether the plan needs a review. The usual order for a change is pull, plan with the user's approval, apply, push, so the plan always sees the latest events.

**Pull** reads every calendar in `calendars.read` (`*` means all the user can see) and always the write calendar, using one sync token per calendar. The first read covers 30 days back to 120 days ahead with repeating events expanded. A token Google has expired triggers a full read, and stored events missing from it are treated as deleted. A calendar that fails does not stop the others.

**Ownership** of each event read:

| Event | Treated as |
|---|---|
| Has the app's private properties (`seq`, `task`, `kind`) | Owned, movable |
| In the write calendar, description holds a todo.txt line with a valid `dur:` | Adopted: a task is created with `own:seq` and an id, and the event becomes a placement |
| Anything else, including all-day events | Protected |

Plain prose is also valid todo.txt, so a duration is required to adopt. Adoption happens only in the write calendar, because the app can only rewrite events there. An adopted event keeps its start but takes the task's length (25-minute slots rounded up), and the next push rewrites the event with the canonical description and properties.

**Conflicts**, as implemented:
1. An owned event deleted in Google: the placement is dropped and the task returns to the queue. A finished task keeps its history. A deleted travel event removes the travel block, which is recomputed at the next plan.
2. An owned task event moved in Google: the new time is accepted and the block is pinned, so the planner leaves it alone and the push does not undo it. If the user also changes its length, the task's slot count no longer matches and the planner places it again, so length edits in Google are not honoured.
3. A travel event moved or edited in Google is written back to the computed time, since travel is derived data.
4. A write that races with an edit fails on the etag (`If-Match`). It is skipped and counted, and the next sync reads the remote version first. Remote wins.
5. A new protected event over an owned block makes the next plan move the block.

**Push** writes every scheduled block and travel block to the write calendar. Each event carries a fingerprint of what the app last wrote, so an unchanged event costs no request. An event whose id is missing on the calendar is created again, and an event is deleted only when no placement or travel block refers to it. Each write is isolated: a failure is reported and the rest continue. A second sync with nothing changed makes no calls.

Event content: the title is the task text with `(i/n)` for a split task, the description is the task's todo.txt line with `own:seq`, and private properties name the task and chunk. A travel event is titled `Travel · N min by mode`.

## 8. Scheduling pipeline

```
Queue + calendar state
   1. Candidates      core/solver     valid slots per task chunk
   2. Travel          core/travel     insert travel, ask when over the limit
   3. Rank            core/scorer     Algorithm or Decision model
   4. Assemble        core/solver     pick, split, push lowest priority
   5. Diff            core/diff       Proposal vs current schedule
   6. Preview         ui              user applies all or some changes
   7. Apply           app             write calendar, update SQLite
```

### 8.1 Rules (solver)

A slot is never offered if it:
- overlaps a protected event or a placement pinned by the user,
- covers any part of a hard `blocked` slot, or a hard `context` slot whose contexts the task does not have,
- runs past midnight (a placement stays inside one day),
- is shorter than one slot (25 minutes of work plus a 5 minute break),
- lacks the travel time to or from its neighbours.

Soft rules are a preference, not a penalty the model has to learn. A soft blocked slot, or a soft context slot the task does not match, is broken only when nothing else works:
1. Try every chunk placement that breaks no soft rule.
2. If that fails, evict lower-priority items (still breaking no soft rule).
3. If that fails, allow soft rules to be broken. Every broken rule is reported as a `slotRule` warning naming the slot, for the preview.
4. Only then raise the priority, and finally place the task after its due day or leave it unscheduled.

This keeps both choosers, the algorithm and the model, from picking a slot the user marked as something to avoid. A `win:` window stays a soft feature for the scorer.

### 8.2 Splitting

Time is planned in slots of 30 minutes: 25 minutes of work followed by a 5 minute break. A task of `dur:` minutes needs `ceil(dur / 25)` slots, and the slot grid starts on the hour and half hour. Calendar events that do not sit on the grid are rounded outward to the nearest slot edges when computing free space.

- A task longer than the largest free block is split into chunks of at least one slot, spread over the days until `due:`.
- Chunk sizes are flexible: fill the available slots day by day until the duration is covered.
- A placed chunk can be split again when a higher priority task needs the space.
- Chunk order is kept (chunk 1 before chunk 2).

### 8.3 Priority and deadlines

- Process tasks from highest priority to lowest. When space runs out the lowest priority tasks are the ones left out or pushed.
- If a task cannot meet `due:`, raise its priority one level and retry, until a slot is found or priority A is reached. Then it is a warning in the preview.
- Missed placements re-enter the queue at their original priority.

### 8.4 Travel

The core stays pure and synchronous. The integrations layer fetches and caches provider times, then hands the core a `TravelTimes` table; the core never calls a network.

For two consecutive items on the same day with different places:
- `minutes` comes from `TravelTimes` (provider, or the estimate matrix marked `estimate`), for the destination item's travel mode (`by:`).
- The gap between them must hold `ceil(minutes / 30)` slots. This is a hard rule inside candidate generation, so the solver never produces a plan without the room.
- A trip over `ask_over_min` needs an answer per place pair and mode before planning: `full` (reserve the whole time), `fixed` (reserve a number of minutes the user gives), or `none` (reserve nothing, add no block). `TravelTimes.pending(places, modes)` lists the pairs still unanswered, and the preview asks once per pair. Answers are remembered.
- After planning, `planTravel` places one block per trip, ending exactly when the next item starts. A block that cannot fit is flagged `infeasible`, which only happens between two fixed events.
- `diffTravel` compares the blocks already on the calendar with the new plan. A moved or resized block is a removal plus an addition, and blocks follow their task when it is moved or deleted.
- Features still read the default estimate matrix for the travel hint. The hard rule uses the real times.

**Where the times come from.** The core only reads a table of times, so planning works offline. A `TravelRefresher` in `packages/integrations` fills the table before planning, from a `MapService`. The only service built is OpenStreetMap, `OsmTravelProvider`:
- *Finding places.* Addresses are looked up with Nominatim, one at a time and at least a second apart, with a User-Agent that names the app and nothing about the user. A place is looked up once and its coordinates are kept. Changing a place's address clears them and forgets every fetched time to or from that place.
- *Timing trips.* One OSRM table request per way of travelling gives the time and distance between every pair of places, so the number of requests does not grow with the number of trips. Times are rounded up to whole minutes and stored in `travel_cache` for seven days, keyed by the two places and the way of travelling.
- *Servers.* With no server set, addresses go to nominatim.openstreetmap.org and routes to routing.openstreetmap.de, which has separate car, foot and bike data. With a server of your own, every mode is asked of it as driving, walking or cycling, so a server that holds one profile gives that profile's time for every mode.
- *What OpenStreetMap cannot do.* OSRM does not plan public transport, so a trip by transit stays an estimate, and the review says "estimated" for it. Choose Google Maps for those. The default way of travelling is `drive`, so ordinary tasks get real times; use `by:transit` on a task to opt out.
- *Google Maps.* `GoogleMapsProvider` looks up addresses with the Geocoding API and times trips with the Routes API's `computeRouteMatrix`, which is the only provider that plans public transport. The key is the user's own and is sent as a header to the routes service and as a parameter to the geocoder, which accepts nothing else. No error message made here repeats it. Drive is asked with `TRAFFIC_UNAWARE`, so times do not follow traffic. A transit matrix may hold 100 elements and others 625, so larger sets are split into blocks under the limit, and a matrix of more than 50 places is refused. Transit times are asked for now, not for the hour of the trip, and are cached like the rest, so they are rough. Google bills by use under the user's own plan. It has been tested against recorded response shapes only, never against Google.
- *Privacy.* Only the addresses of the user's places are sent, never tasks or calendar events.
- *When.* The app refreshes before it plans a preview and when the user asks. A failure is shown plainly and planning goes ahead with estimates. Places with no address, addresses the map does not know, and trips with no route are reported by name.

Start place for an item: its `loc:`, else the default place of its context, else the previous item's place, else Home.

### 8.5 Triggers

| Trigger | Source |
|---|---|
| Schedule queue (button) | Queue panel in the UI |
| Add task from a command or share intent | Schedules immediately |
| Placement passed without completion | Checked on open and each sync |
| Task completed early | Frees the slot for queued or pushed tasks |
| Calendar change overlapping an owned placement | Detected on sync |
| Manual Reshuffle | Button |

All of them produce a `Proposal`. None write to the calendar directly.

### 8.6 One planning run

`PlanningService` in `packages/app` is what the UI calls. `plan(now)` does this, in order:
1. Load the settings and work out the week: the first day is the most recent `week_start` weekday on or before today in the settings time zone.
2. Mark scheduled blocks that ended before `now` on open tasks as missed.
3. Read open tasks, their placements, the week's calendar events, the stored travel blocks, and the travel table (long-trip answers and fetched times).
4. Pick the chooser: the algorithm if the settings say so; otherwise the model, from the user's learned weights or the shipped ones. If the user rejected more than `rejection_limit` of the last `rejection_window` model proposals, the algorithm is used and the result says so.
5. Run the pure `planWeek`, which maps each todo.txt line to a task and each stored block to a chunk, builds the fixed world from protected events, and calls the solver with the slot rules, the travel times and `now` as the earliest start.
6. Return a `PlanResult` in real times: per-task changes, travel blocks and their diff against the stored ones, warnings, tasks left out with reasons, and the long trips still unanswered.

Rules the glue applies:
- Only protected events block time. Events the app owns are placements. An event of 23 hours or more is treated as an all-day marker and ignored. An event is rounded outward to whole slots, and one whose location matches no listed place has no place, so no travel is planned to or from it.
- A block that has started before `now` is pinned. A stored block that now overlaps a protected event is moved, unless pinned. A task whose duration changed since it was placed is placed again. A task placed entirely in another week is left alone. A missed task is placed again after `now`, remembering where it was.
- `kept` pins tasks where they are and `excluded` leaves tasks out. Unticking a change in the preview means planning again with those sets, so the result is always one consistent plan and never a partly applied one.
- `apply(plan)` writes the new placements of every changed task and the week's travel blocks in one transaction. A moved task keeps the calendar event id of each chunk that stays in the same position, so the event is updated, not recreated. It throws while any long trip is unanswered. It writes nothing to the calendar; the sync layer reads the database difference.
- A planning run records no decisions yet. Logging what the scorer saw and what the user accepted comes with the preview flow.

## 9. Scorer interface

```dart
abstract interface class SlotScorer {
  /// Returns one probability per candidate, summing to 1.
  List<double> score(Task task, List<Candidate> candidates, Context context);

  /// One online update from a user decision.
  void learn(Decision decision);
}
```

Implementations:
- `EarliestFitScorer` is the Algorithm mode: priority, then due date, then earliest slot. Deterministic. Its probabilities are one-hot.
- `LinearSoftmaxScorer` is the Decision model mode: `p_i = softmax(w · f_i)` over the candidates of one task.
- An optional larger model can be added later behind the same interface (desktop only).

**Features per candidate (77 in the prototype):** hour of day, task kind by time band, priority and earliness, `win:` fit, slack to `due:`, gaps and adjacency, day load and reserved slack, lunch overlap, reschedule state (days late, same time of day, same day), deep work already placed that day against a 4 hour cap, travel needed to and from neighbours, same place and same kind as neighbours, right after or right before a long meeting, overrun risk with no gap after, dependency distance, and extra cost of moving a task others rely on.

**Fallback:** the scorer's confidence (one minus normalised entropy) can gate the model, but in simulation no probability-based measure (entropy, top-1, top-5 mass, margin) predicted when the model beats the earliest slot. Correlations with the gain were within ±0.1 at 0, 25 and 100 learned decisions, and every threshold above 0 lowered mean slot quality. The default is therefore 0, the model always chooses, and the threshold stays as an option. A fallback based on how often the user accepts proposals is the intended replacement.

**Explainability:** for a linear model the preview can list the top contributing features per choice (weight times feature).

### 9.1 Training

- `tools/train` (Python, uv) generates synthetic weeks and tasks, runs the solver's candidate generation (exported as test fixtures from the Dart core, so the two cannot drift), and labels each choice with a persona (morning person, batcher, buffer lover).
- Loss is the negative log-likelihood of the chosen candidate under the softmax.
- Output is `weights.json` (feature names, means and scales, weights) bundled with the app.
- On device, each accepted or rejected change appends to `decisions` and applies one clipped gradient step. A reset restores the bundled weights.
- A parity test checks that Python and Dart produce the same scores for the same input to 1e-6.

## 10. Preview and apply

`PreviewSession` in `packages/app` is what the preview screen drives. `PreviewSession.start` makes a plan for the week. It lists each change (`placed`, `split`, `moved`, `pushed`) with its reason, the warnings, the travel blocks to add or remove, and any long trips still waiting for an answer.

**Unticking.** Changes depend on each other, so an unticked change is not removed from the proposal. `revise()` plans the week again with the declined task left alone: a task that already had a time is kept there, and a queued task is left out and stays queued. Declining the task that displaced another therefore leaves the other where it was. `apply()` revises first if the ticks changed, so the plan written is always the one the user last saw. It throws while a long trip is unanswered, and `answerTravel` records the answer and plans again.

**Applying** writes the placements and travel blocks and records the feedback in one transaction, or neither. Nothing is written to Google Calendar here: the sync layer reads the difference afterwards.

**Feedback.** The solver can keep, for every chunk it places, the candidates the chooser was offered and which it took (`recordChoices`). Only choices that survive into the final proposal are kept, so a placement abandoned during an eviction leaves no trace. The first proposal's choices are what get recorded:
- A choice the user left ticked, and that is unchanged in the final plan, is logged as accepted.
- A choice the user unticked is logged as rejected.
- A choice that moved only because another change was declined is not counted either way.
- Discarding the preview logs every choice as rejected and writes nothing.

**Learning from accepts.** Each accepted choice from the model is one small clipped gradient step towards the slot taken, pulled gently back to the shipped weights, and the weights are saved (if `learn` is on). A rejection alone says the slot was wrong, not which was right, so it is logged for the acceptance rate and never changes the scorer. Decisions store the slot taken first and a random sample of 23 others. Algorithm-mode choices are logged with that mode and teach nothing.

**Learning from times the user chooses.** Two things the user does are stronger evidence than accepting a proposal, because the user picked the time:
- *A block dragged to a new time in Google.* The sync records the move (`user_moves`) when the calendar differs from what it showed last time. A block the app moved but has not written yet is not mistaken for the user's edit. `FeedbackService.learnFromEdits` then rebuilds the candidates the task could have had that week, with its own block taken out, adds the user's slot even if the rules would not have offered it, and takes a step towards it at twice the accept rate. Every other candidate, including the slot the app had chosen, is pushed down by the same step. Moves of finished or deleted tasks are skipped.
- *An event written as a task.* The time the user gave it is learned from the same way.

**Asking after a rejection.** Rejecting a choice says "not this", so sometimes the app asks which time would have been better. It asks only when:
- the settings allow it (`ask_feedback`, at most `max_questions_per_week`, default 3),
- the app is using the model, since the answers only teach the scorer,
- no question was asked within the last 12 hours,
- and then only with a probability of one half.

The question is about the rejected choice the model was least sure of. It offers up to three other times, ranked by the current scorer and at least three hours apart from each other and from the rejected one, so the options are really different. It is never required: the preview result carries the question and the screen can ignore it. Picking a time teaches the scorer as a time the user chose, and declining teaches nothing. Edits and answers are logged as `edit`, `adopt` and `feedback` decisions and never count towards the acceptance rate.

**The gate.** The model is switched off when more than `rejection_limit` of the last `rejection_window` model decisions were rejected, and the next plans use the algorithm. A task split into several chunks in one proposal counts once. Edits and answers to questions never count.

Without a way back this would be permanent, because while the algorithm is in use no model decisions are made and the rejected ones stay the most recent. So the gate has a **fresh start**, a moment stored on the device. Only decisions made after it count, and the model needs a full window of new ones before it can be switched off again, so it always gets a real second chance and the old rejections are never mixed back in. A fresh start happens:
- when the user asks, with "Try the model again" (`tryModelAgain`), and
- by itself, once `retry_model_after_days` (default 14, 0 for never) have passed since the last model decision. The plan that notices this starts the fresh window and uses the model.

`gateStatus` reports whether the model is off, how many of the current window were rejected, when it will be tried again, and when the last fresh start was, so the screen can say "Switched to the algorithm: you rejected 7 of the last 10. Trying again on 4 January." with the button beside it. If a second chance fails too, the wait starts again from that window's last decision.

## 11. The Flutter app

`apps/sequencer`. One `AppEnvironment` is built at start-up (database file in the app's own folder, the planning, learning and feedback services, and the scorer weights that ship as an asset). One `AppController` loads what the screens show and runs their actions; the screens read it through `AppScope`.

What exists:
- **Week, wide.** On a screen 840 px wide or more, a grid of seven days with blocks coloured by kind: planned, calendar event, travel, missed, done. Previous, next and today.
- **Week, phone.** Below 840 px the week page has a month heading, a Today button, a calendar button and an Agenda / Week switch. *Agenda* is a scrolling list of the days that have something in them, across weeks and skipping empty days. It opens at today, with a week of the past above, and "Show earlier" and "Show later" reach further. *Week* shows all seven days as small coloured bars. Tap a day to see its items below, or "Open in agenda" to go there. The calendar button opens a month with a dot under each day that has something. Picking a day scrolls the agenda to it, or opens that week with the day picked. The month starts on the day the settings name as the week start.
- **Add task on a phone.** An "Add task" button opens the same line in a bottom sheet, which closes once the task is added, so the list keeps the screen.
- **Add task.** A line in todo.txt form with a live reading of what was understood (priority, contexts, duration, due, window, place, travel mode), what is missing, and any problem with a value. It is on the week and queue pages.
- **Queue.** Tasks waiting to be scheduled, with what keeps one from being scheduled. Mark done or delete.
- **Schedule and preview.** The "Schedule N tasks" button plans the week and opens the preview: each change with a tick, what moved from where, warnings, tasks left out, and any long trip that needs an answer (reserve the full time, a set time, or nothing). Unticking plans again. Apply writes the plan and records the feedback. "Not now", the close button and the back gesture all discard the proposal, which counts as a rejection. After a rejection the app may ask which time would have been better.
- **Settings.** The scheduler (algorithm or model), learning, the switch back to the algorithm and a banner with "Try the model again", the questions after rejections, and the whole settings document as TOML with validation. A mistake never replaces saved settings.

- **Google Calendar.** The settings page has a Google section. Without a client it shows the steps to create one and two fields. With one it has a sign-in button. When signed in it shows the account, lets the user choose which calendar new events go to, shows what the last sync did, and has Sync now and Sign out. The bar shows the sign-in and sync state with a sync button. Sync runs at start-up and after applying a plan. After a sync, planned tasks that a new calendar event would push out of place are offered as a review banner on the week.

- **Your week.** Three editors under Settings, each saving as you go and keeping the TOML document in step:
  - *Time slots* lists the slots in plain words ("23:00–07:00 (next day) · Every day · Nothing goes here, never broken") above a picture of the week that colours each half hour by the rule that applies: free, context only, blocked soft, blocked hard. A slot has a name, a start and end (a picker or typed HH:MM), days (chips with every day, weekdays and weekends shortcuts), what goes there (nothing, only some contexts, anything) and what happens if nothing else fits (break it and warn, or never break it). Mistakes are explained next to the form and the Save button stays off until they are fixed.
  - *Places and travel* lists the places, the first being the default, with add, edit, make default and delete (the last place cannot be deleted). Names must be unique ignoring case. Below are the travel provider, how the user usually travels, the length of trip above which the app asks first, and for OpenStreetMap the routing and address-search servers, each validated. Saving also updates the places table. With OpenStreetMap chosen it shows, for each place, whether the map has found it, and an "Update travel times now" button with what the last update did. With Google Maps chosen it shows a key field instead of the server fields. The key goes to the platform's secret storage, is never shown again and can be removed, and with no key trips use estimates and the page says so.
  - *Kinds of work* matches each context to a kind (deep work, admin, health, errand), with a line on what each kind means, and adds or removes contexts.

The theme follows the system's light or dark setting, with no switch of its own. Block text uses the matching on-container colour, and `theme_test.dart` checks contrast in both themes: text 4.5:1, block edges 3:1. Dark and light screens were rendered and looked at for the week, agenda, date picker, slots, places and settings pages. The phone views have been tested for layout at 320, 360 and 760 px wide and at 1.8 times text size, but have not been looked at on a device.

The time zone is the device's own. The settings document names a time zone, but nothing converts to it yet.

**The browser build.** `connection_web.dart` opens the database with drift's WASM support, which uses the best storage the browser offers (OPFS where cross-origin isolation allows it, else IndexedDB) and keeps using the one a database began with. Two files sit in `apps/sequencer/web/`: `sqlite3.wasm`, which must match the `sqlite3` package (3.9.3, from the sqlite3.dart release of that version, SHA-256 `e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9`), and `drift_worker.js`, compiled from `web/drift_worker.dart` so that every connection gets `PRAGMA foreign_keys = ON` as it does on the other platforms. Rebuild the worker after upgrading drift: `dart compile js -O4 web/drift_worker.dart -o web/drift_worker.js`. `sign_in_web.dart` runs the token flow described in section 7, and `secrets_web.dart` keeps small values in browser storage. In headless Chromium a release build was served over HTTP and checked: it starts, a task added in the page survives a reload, a plan can be previewed and applied and its block is still there after a reload, and the sign-in code stored a token, showed the signed-in state, kept it on reload and dropped it when it expired. Google's sign-in script was replaced by a stand-in for that check, so the pop-up and Google's own answers were never exercised. The pages of OpenStreetMap and of Google's geocoding and routing services do answer cross-origin requests from a page. **Offline.** A release built with `--no-web-resources-cdn --web-content-hash` bundles CanvasKit and the Roboto fallback font, which a default build loads from gstatic.com, and `web/offline_sw.js` keeps the app. It fetches from the network first, so an update shows at once, and falls back to its copy only when the network fails. It keeps same-origin GET requests only, so calendar and map calls are never answered from it. It precaches what `precache_manifest.json` lists, and the page tells it what this browser loaded, such as the CanvasKit build it chose. Checked in Chromium: with the server stopped, the HTTP cache cleared and disabled, and after restarting the browser, the app opened with its data, a plan could be previewed and applied, and the sign-in explained that Google's script could not load. A first visit must be online. Not checked: a real sign-in, how it looks on a phone browser, a second tab open at once, and browsers other than Chromium.

## 12. Testing

`apps/sequencer/test/offline_test.dart` runs the app's real HTTP code inside a network namespace with the network cut off (`OFFLINE_TEST=1 unshare -rn …`, see the README) and refuses to run if the network is reachable. It checks that tasks, settings and planning need no network; that a failed travel update is explained, never shows a Maps key and does not stop scheduling; that fresh cached travel times are used and stale ones reported; and that a failed sync, refresh or sign-in keeps the user's tokens and local data, while signing out still works.

| Level | What |
|---|---|
| Unit | todo.txt parse and round-trip (property tests), duration and window parsing, solver on fixed fixtures, split behaviour, priority bump, travel insertion |
| Property | No proposal ever overlaps a protected event or a hard slot; every chunk is at least one slot; durations sum to the task total |
| Contract | Calendar client against recorded fixtures; sync token and conflict cases from section 7 |
| Parity | Scorer scores identical in Python and Dart |
| Golden | Preview and week view screenshots |
| Evaluation | Scorer top-1 agreement with personas on held-out synthetic weeks, and its lift over `EarliestFitScorer`. The Decision model mode only ships if it beats the baseline |

## 13. Build order

1. `core`: todo.txt parser and serializer, domain types, tests.
2. `core`: slot generation and the solver with hard rules, priority, splitting, `EarliestFitScorer`, diff. All fixtures-driven, no UI.
3. `core`: settings model (done). `data`: drift schema (done), settings storage, import and export.
4. `integrations`: Google Calendar read and sync, then write. Ownership and conflict rules.
5. App shell on Linux: week view, queue, add task, preview and apply (done, runs on Linux).
6. Travel: places, providers behind one interface, caching, the long trip decision.
7. Scorer: feature extraction, the training tool, `LinearSoftmaxScorer`, learning from decisions, the mode switch and fallback.
8. Android and Chrome: layouts, agenda and week views on phones, per-platform OAuth.

Milestone 5 is the first usable version. Milestone 7 is the first with the smart scheduler.

## 14. Risks and open points

| Risk | Mitigation |
|---|---|
| Chrome: SQLite in WASM and the OAuth flow differ from the others | Built and run in headless Chromium; the sign-in script and Google itself were not reached (see section 11) |
| Google OAuth client in testing mode expires refresh tokens after seven days | Publish the client as internal or accept re-sign-in; document it |
| Free OSM servers limit use | Provider URLs are configurable; caching reduces calls |
| Synthetic personas teach only what is written into them | Treat the bundled weights as defaults; judge by acceptance rate on real use |
| Linear model may be too simple | Same interface lets a small MLP replace it; decide from the evaluation in section 12 |
| Conflict rules around hand edits in Google may surprise users | Pinned placements and a visible note in the preview |
| Time zones and daylight saving | Store UTC plus the IANA zone; compute slots in local time per day |
| Recurring events | Expand instances in the sync window; treat each instance as its own protected event |

Open questions for later: sharing a calendar with another person, reminders and notifications, a CLI or daemon mode, and the Rust port of `core`.
