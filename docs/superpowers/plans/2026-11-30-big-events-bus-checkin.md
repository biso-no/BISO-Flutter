# Big events — Stage 6b (Bus check-in, app release 2) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Helpers with check-in access open "Innsjekk på buss" (Bus check-in) from Explore and pick a big event, a bus and a leg. They scan students' member passes at the bus door and see big answers: "Kari Nordmann · Buss 2 ✓", "Feil buss. Kari skal med Buss 4", "Står ikke på deltakerlisten", and so on. They also get a bus list showing "47 av 50 om bord", the people who are missing with tap-to-call, and a manual tick and undo for anyone without a pass. This ships in app release 2, in the stores by 15 January 2027.

**Architecture:**
- A new typed client calls the four apps/api check-in endpoints from BISO-Sites Stage 6a (PR on `feat/big-events-checkin`).
- New providers handle access (like `scannerAccessProvider`), the bus list and a scan controller for each bus and leg.
- The new full-screen route reuses the scanner's camera (`ScannerCamera`), the scan debounce (`ScanGate`), the tone colours (`PassColors`) and the haptics (`scanHapticsProvider`).

**Tech Stack:** Flutter 3.47.9, Riverpod 3, go_router, `http` + `MockClient`, `mobile_scanner` (through `ScannerCamera`), and ARB l10n.

**Spec:** BISO-Sites `docs/superpowers/specs/2026-11-24-big-events-design.md`, D10 (binding) and D11 ("Bus check-in mode in the scanner"; two releases). Read it from `/Users/markus/Documents/dev/BISO-Sites/.claude/worktrees/big-events-checkin/docs/superpowers/specs/2026-11-24-big-events-design.md`.

**The backend contract** (BISO-Sites Stage 6a decisions K3–K6; the code is in `…/big-events-checkin/apps/api/src/app/api/big-events/checkin/**` and `packages/shared/big-events/checkin/*`):
- `GET /api/big-events/checkin` → `{ events: [{ slug, name, legs: ["out","home"], buses: [{ id, name, campusId, outDepartsAt, homeDepartsAt }] }] }`, or `403 {error:"no_access"}`.
- `GET /api/big-events/checkin/<slug>/buses/<busId>?leg=out|home` → `{ bus: { id, name, leg, departsAt }, onBoard, total, people: [{ participantId, name, phone, checkedIn, at, method, rodeOut }] }`. People not on board come first, then by name. `rodeOut` is set on the home leg only.
- `POST /api/big-events/checkin/<slug>/scan` with body `{ busId, leg, code }` → `{ result, name?, busName?, at?, onBoard, total }`. `result` is one of `ok | already | wrong_bus | not_on_list | no_bus | invalid_pass | expired_pass`.
- `POST /api/big-events/checkin/<slug>/tick` with body `{ busId, leg, participantId, undo?: bool }` → `{ person, onBoard, total }`.
- Errors:
  - `400 invalid_body` / `400 not_on_bus`
  - `401 unauthorized`
  - `403 no_access`
  - `404 not_found`
  - `429 rate_limited`
  - `503 not_configured`

**Stacked on Stage 5** (`feat/big-events-app`, PR #40).

## Decisions this plan makes (binding; record as rulings)

- **B1 Entry.**
  - An Explore tile "Innsjekk på buss" / "Bus check-in" shows when `GET /api/big-events/checkin` returns at least one event. It follows the scanner tile pattern and re-checks access on resume and every 5 minutes.
  - The route is `/explore/bus-checkin` (`bus-checkin`). It is full screen and outside the shell, like `membershipScannerRoute()`.
- **B2 Choose.**
  - One event skips straight to its buses. Several events show a list.
  - Buses show as rows with the name and the departure time for each leg.
  - The leg defaults to "Hjem" / "Home" on the home departure's Oslo day, otherwise "Ut" / "Out", and the helper can switch it.
  - The choice is remembered per device (`shared_preferences`), so reopening goes straight back to the last bus and leg while it is still valid.
- **B3 Scan screen.**
  - The camera fills the screen.
  - A top bar shows "Buss 2 · Ut", the live "47/50" count, a "Liste" / "List" button and a close button.
  - Each scan goes through `ScanGate` (20 s per member) and the new client.
  - The answer covers the screen in a tone colour, read out as a live region, with haptics:
    - `ok`: green, "{name} · {bus} ✓"
    - `already`: amber, "{name} er allerede om bord" / "{name} is already on board"
    - `wrong_bus`: red, "Feil buss. {name} skal med {busName}"
    - `no_bus`: red, "{name} har ingen bussplass"
    - `not_on_list`: grey, "Står ikke på deltakerlisten"
    - `invalid_pass`: red, "Ugyldig medlemsbevis"
    - `expired_pass`: orange, "Medlemsbeviset er utløpt – be om å åpne det på nytt"
  - The answer dismisses after 3 s or on tap. The count updates from each answer.
- **B4 Bus list.**
  - The header reads "47 av 50 om bord".
  - Missing people come first. Each row shows the name and a call button (`tel:` through `openBigEventLink`), plus a "Sjekk inn" / "Check in" button.
  - People on board show the time and the method, plus "Angre" / "Undo".
  - On the home leg, rows with `rodeOut` and no home check-in get the badge "Var med ut" / "Rode out".
  - Pull to refresh. The list also refreshes after each tick and when the screen opens.
- **B5 Errors.**
  - `401`: re-check the session. Never sign out.
  - `403 no_access`: close to a "Du har ikke lenger tilgang" / "You no longer have access" state, and re-check access.
  - `429`: grey, "Litt for raskt – vent et øyeblikk" / "A bit too fast, wait a moment".
  - `network`: grey, "Ingen dekning – prøv igjen" / "No connection, try again". Check-in is online only; Storefjell has coverage (D10).
  - `503`: an "Innsjekk er ikke klar" / "Check-in isn't ready" state.
- **B6 Privacy.** Only what the api returns for this bus is shown. Phones appear only in the bus list (D10). Nothing is cached on the device beyond the last chosen bus and leg.
- **B7 Copy.** ARB keys are prefixed `busCheckin`, in both languages.

## Global Constraints

- Same as Stage 5:
  - `CLAUDE.md` Riverpod 3 rules apply, with `retry: noAutomaticRetry`.
  - Use the design system: `migratedFiles`, CupertinoIcons only, `BisoPalette`; the scanner's own `PassColors` tones are allowed on the scan screen, as the membership scanner uses them.
  - ARB in both languages, then `flutter gen-l10n`.
  - Tests use hand-written fakes and `MockClient`.
  - Commits are `type(scope): summary`. Never bump the version, and never push.
- A 401 never signs the user out.
- Reuse `ScannerCamera`, `ScanGate`, `PassColors.scanTone`, `scanHapticsProvider` and `openBigEventLink`. Don't fork them.

## Review Focus

1. **The same pass scanned twice within seconds, or two codes from one pass.** One request, one answer. → Task 3 `the same member within 20 seconds is scanned once`.
2. **Access revoked mid-shift (403).** The scanner closes to a clear state and doesn't keep scanning. → Task 3 `access lost mid-shift closes the scanner`.
3. **No coverage at the bus door.** The helper sees "No connection, try again", and the manual tick still shows its failure. → Task 3 `no connection says so`; Task 4 `a failed tick says so and keeps the row`.
4. **The way home.** Defaults to the home leg on the home day, and flags "rode out" people. → Task 2 `the leg defaults to home on the home day`; Task 4 `home list flags people who rode out`.
5. **Large text and long names in the result overlay and the list.** No overflow. → Task 4 `no overflow at large text`.

---

### Task 1: Client and models

**Files:** Create `lib/data/models/bus_checkin.dart` and `lib/data/services/bus_checkin_api_client.dart`, with tests.

**Produces:**
- `BusCheckinEvent`, `BusCheckinBus`, `BusList`, `BusListPerson`, `ScanAnswer` (with a `result` enum) and `TickAnswer`, using tolerant `fromJson`.
- `abstract interface class BusCheckinApi { Future<List<BusCheckinEvent>> fetchAccess(); Future<BusList> fetchBusList(String slug, String busId, String leg); Future<ScanAnswer> scan(String slug, {required String busId, required String leg, required String code}); Future<TickAnswer> tick(String slug, {required String busId, required String leg, required String participantId, bool undo = false}); }`
- `enum BusCheckinErrorKind { network, unauthorized, noAccess, notFound, rateLimited, notOnBus, invalid, notConfigured, server }`
- `BusCheckinException`
- The client follows `BigEventsApiClient`'s style: a 401 retries once with a fresh token, the JWT wait is bounded, and requests time out.

- [ ] **Step 1: Failing tests:**
  - `parses access, list, scan and tick`
  - `unknown scan results are treated as invalid_pass`
  - `maps 403, 404, 429, 400 not_on_bus, 503 and timeouts`
  - `posts the right bodies with the token`
- [ ] **Step 2–4.**
- [ ] **Step 5: Commit** `feat(bus-checkin): client and models`.

---

### Task 2: Access, choice and entry

**Files:**
- Create `lib/providers/bus_checkin/bus_checkin_providers.dart`.
- Create `lib/presentation/screens/bus_checkin/{bus_checkin_route,bus_checkin_gate,bus_checkin_choose_screen}.dart`.
- Modify `lib/presentation/screens/explore/explore_screen.dart` (the tile) and `lib/main.dart` (the route ahead of the shell).
- Add tests, and add the new files to `migratedFiles`.

**Produces:**
- B1 and B2.
- `busCheckinAccessProvider`: an AsyncNotifier with the states granted, denied, signed out, not configured and failed, the same as `scannerAccessProvider`.
- `busCheckinChoiceProvider`, which remembers the last event, bus and leg.

- [ ] **Step 1: Failing tests:**
  - `the explore tile shows only with access`
  - `one event goes straight to its buses`
  - `the leg defaults to home on the home day`
  - `the last bus is remembered`
- [ ] **Step 2–4.**
- [ ] **Step 5: Commit** `feat(bus-checkin): entry and bus choice`.

---

### Task 3: Scan screen

**Files:**
- Create `lib/providers/bus_checkin/bus_checkin_controller.dart`.
- Create `lib/presentation/screens/bus_checkin/bus_checkin_scanner_screen.dart` and `lib/presentation/widgets/bus_checkin/checkin_result_overlay.dart`.
- Add the copy and tests.

**Produces:** B3 and B5, with the camera lifecycle handled like `MembershipScannerScreen` (stop on result, resume on idle, pause in the background).

- [ ] **Step 1: Failing tests:**
  - `each result shows its sentence and tone`
  - `the same member within 20 seconds is scanned once`
  - `the count follows each answer`
  - `access lost mid-shift closes the scanner`
  - `no connection says so`
  - `rate limited says wait`
- [ ] **Step 2–4.**
- [ ] **Step 5: Commit** `feat(bus-checkin): scan screen`.

---

### Task 4: Bus list

**Files:** Create `lib/presentation/screens/bus_checkin/bus_list_screen.dart` and `lib/presentation/widgets/bus_checkin/*`. Add `busListProvider(slug, busId, leg)` and its tests.

**Produces:** B4. Tick and undo are optimistic: the row changes at once and reverts on failure with a SnackBar.

- [ ] **Step 1: Failing tests:**
  - `missing people come first with call and check in`
  - `check in and undo by hand`
  - `a failed tick says so and keeps the row`
  - `home list flags people who rode out`
  - `no overflow at large text`
- [ ] **Step 2–4.**
- [ ] **Step 5: Commit** `feat(bus-checkin): bus list`.

---

### Task 5: Docs and verification

**Files:** Add a "Bus check-in" section to `CLAUDE.md`, next to Big events.

- [ ] **Step 1:** Write the section.
- [ ] **Step 2:** Run `flutter gen-l10n` (no diff), `flutter analyze` (clean) and `flutter test` (all pass).
- [ ] **Step 3: Commit** `docs(bus-checkin): app section in CLAUDE.md`.

---

## Owner steps after Stage 6b

- Deploy BISO-Sites Stage 6a first: push the two check-in tables and deploy the api and admin.
- Merge after PR #40. Merging to `main` releases the app as release 2, target 15 Jan.
- Before departure on 24 Jan, organizers give helpers access in the admin and make sure every helper has updated the app.
- Device QA:
  - scan a real pass (web, Apple Wallet and Google Wallet) at arm's length in daylight and in the dark;
  - turn on airplane mode to check the no-connection answer;
  - call a missing person from the list.
