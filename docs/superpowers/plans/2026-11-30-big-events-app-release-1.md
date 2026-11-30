# Big events — Stage 5 (App release 1) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Students in a big event (Winter Games, 24–27 Jan 2027) get the trip screen in the BISO app. It shows:
- the countdown, then their buses, room, programme with Now/Next, updates, the before-you-go checklist, practical info, contacts and links;
- a card pinned to the top of Home.

Push taps and links open the screen. It still works on a bus with no coverage, using the last data it saw. The old "Your bus" card goes away.

**Architecture:**
- The app reads two JWT endpoints that Stage 4 built in BISO-Sites apps/api: `GET /api/big-events` and `GET /api/big-events/<slug>?locale=`. It parses them into immutable models and serves them through Riverpod 3 providers.
- The trip view is cached per account on the device, so it works offline. Checklist ticks are stored on the device too.
- The screen follows the D8 mockup's phases and is built on the Biso design system (`BisoPage`, `BisoSection`, `BisoListGroup`, …).
- Deep links (`biso://big-event?slug=`, `https://biso.no/app/big-events/<slug>`) and push taps (their `deep_link`) route through the existing `routeForDeepLink`.

**Tech Stack:** Flutter 3.47.9, Riverpod 3, go_router, `http` (+ `MockClient` in tests), `shared_preferences`, `flutter_html` via `PremiumHtmlRenderer`, `url_launcher`, ARB l10n (`en`, `no`).

**Spec:** `/Users/markus/Documents/dev/BISO-Sites/.claude/worktrees/big-events-content/docs/superpowers/specs/2026-11-24-big-events-design.md`. D8 and D11 are binding; D12 and D13 apply. The mockup is `…/docs/superpowers/specs/2026-11-24-big-events/event-screen.html` in the same worktree.

**The JSON contract** (Stage 4, BISO-Sites `packages/shared/big-events/view/types.ts`, `phase.ts`, `programme.ts`, `load.ts`, and `apps/api/src/app/api/big-events/**`):
- `GET /api/big-events` → `{ events: [{ slug, name, phase, startsAt, endsAt, daysToGo }] }`. `phase` is one of `before | during | going_home | after | hidden`.
- `GET /api/big-events/<slug>?locale=no|en` → `{ view: ParticipantView }`.
- Errors:
  - `401 {error:"unauthorized"}`
  - `403 {error:"not_participant"}`
  - `404 {error:"not_found"}` (also an event that is over, or a draft)
  - `500 {error:"unexpected_error"}`
- `ParticipantView`:
  - `event {slug, name, placeName?, placeAddress?, startsAt, endsAt, heroImageUrl?, travel}`
  - `phase {phase, day?, days, daysToGo?}`
  - `me {firstName, connected, membershipValid?}`
  - `buses {out?: Bus, home?: Bus, published}`, where Bus is `{name, departsAt?, meetingPoint?, mapsUrl?, arrivalNote?, contactName?, contactPhone?}`
  - `room? {name, number?, roommates[]}`
  - `groups [{kind: buddy|team|other, name, members[]}]`
  - `programme [{id, startsAt, endsAt?, title, place?, note?}]`
  - `moment {now?, next?, today[]}`
  - `checklist [{id, text, auto: ticket|membership|null, done?}]`
  - `info [{id, title, html}]`
  - `contacts [{id, name, role?, phone?, email?, emergency}]`
  - `links [{id, label, url}]`
  - `updates [{id, title, body, important, pinned, sentAt, automatic}]`

  Times are ISO UTC strings. Text arrives already in the requested language. `info.html` and every URL are already sanitized and filtered by the server.

## Decisions this plan makes (binding; record as rulings)

- **A1 Route.**
  - `/big-events/:slug` (name `big-event`) inside the `ShellRoute`, so the tab bar stays. Children: `programme`, `updates`, and `info/:infoId`.
  - `routeForDeepLink` maps `biso://big-event?slug=<slug>` and `https://biso.no/app/big-events/<slug>` (with or without `www`) to `/big-events/<encoded slug>`.
  - A push tap needs nothing new: `announcementRouteForData` already tries `deep_link` first.
- **A2 API client.**
  - `BigEventsApiClient implements BigEventsApi`, in the newer typed-error style (`BenefitsApiClient`).
  - Methods: `fetchMine()` and `fetchView(String slug, {required String locale})`.
  - Error kinds: `network`, `unauthorized`, `notFound`, `notParticipant`, `notDeployed` (a 404 with no `error` token), `server`.
  - A 401 invalidates the cached JWT and retries once. **A 401 never signs the user out** (Stage 4 carry).
- **A3 Models.** Immutable Equatable models that mirror the contract, with tolerant `fromJson`:
  - missing optional fields become null or empty;
  - an unknown `phase` becomes `hidden`;
  - an unknown group kind becomes `other`;
  - an unknown checklist `auto` becomes null.
- **A4 Providers** (Riverpod 3, `retry: noAutomaticRetry`):
  - `myBigEventsProvider` (signed out gives an empty list).
  - `bigEventViewProvider(slug)`, an `AsyncNotifier` that fetches in the current locale. It refreshes when the app resumes and every 5 minutes while watched (injectable clock and timer), and refetches when the locale changes.
- **A5 Offline.** The last good view per `(userId, slug, locale)` is stored as JSON in `shared_preferences`.
  - On `network`/`server`, the cached view is shown with "Sist oppdatert {time}" / "Last updated {time}".
  - The cache is never read for another account.
  - It is cleared on `notParticipant`, `notFound`, and when the account changes.
- **A6 The screen** (D8, mockup), per phase:
  - **before:** hero (name, place, dates, countdown); the out bus card once published; the room; the latest update; the checklist; tiles for Programme · Practical info · Updates; contacts and links.
  - **during:** "Day N of M"; Important updates first; Now/Next; today's programme; the room; tiles; contacts and links.
  - **going_home:** the home bus card first; today's programme; updates; contacts and links.
  - **after:** thanks plus links.

  Other rules:
  - The bus card offers "Show my pass" (the member pass route).
  - The room heading never uses `room.name` (Stage 4 R24). Use "Your room" plus "Room N" when a number is set.
  - Events without travel use neutral words (R25).
  - Only the view's data is rendered.
- **A7 States:**
  - **Signed out:** a sign-in prompt (the existing pattern).
  - **notParticipant:** "Ingen billett er koblet til denne kontoen" / "No ticket is connected to this account", with "Koble til billetten din" / "Connect your ticket" opening `https://biso.no/connect/help` in the browser. Connecting happens on the web (D11).
  - **notFound:** "Turen er over" / "This trip is over".
  - **notDeployed:** the generic error state.
  - Each state comes with pull-to-refresh.
- **A8 Checklist.** Ticks are stored on the device under `big_event_checklist_<userId>_<slug>`, as a set of item ids.
  - Automatic items show their data state and can't be tapped.
  - Ticks for items that no longer exist are ignored.
- **A9 Home card.**
  - A sliver at the very top of Home (above the hero carousel), one card per event in `myBigEventsProvider` whose phase isn't hidden.
  - Text: "{name} · {N} dager igjen" / "{N} days to go", "Dag 2 av 3" / "Day 2 of 3", "På vei hjem i dag" / "Going home today", "Takk for at du var med!" / "Thanks for coming!".
  - Tapping it opens the trip screen.
  - Signed out, empty, or an error shows nothing.
- **A10 Remove the old "Your bus" card** (D11): delete these files, the event detail placement, and the test overrides:
  - `lib/presentation/widgets/event/your_trip_card.dart`
  - `lib/providers/event/event_segment_provider.dart`
  - `lib/data/services/event_segment_service.dart`
  - `lib/data/models/event_segment_model.dart`
  - `lib/data/models/segment_member_model.dart`
- **A11 Copy.** ARB keys prefixed `bigEvent`, in both `en` and `no`, matching the web's `bigEvents.screen.*` wording where the same thing is said. "Dare to be more." stays English if used. No literal-translated idioms.
- **A12 Time.** Everything is shown in Oslo time through `lib/core/utils/oslo_time.dart`. Never use `.toLocal()`.

## Global Constraints

- Follow `CLAUDE.md`:
  - **Riverpod 3:** `Notifier`/`AsyncNotifier` only, overrides from `misc.dart`, and `retry: noAutomaticRetry` on every `ProviderScope`/`ProviderContainer`.
  - **Design system:** build on `BisoPage`, take colours from `BisoPalette.of(context)` and `BisoAccent`, use only CupertinoIcons, and Museo only at w300. Every new screen or widget file goes in `migratedFiles` in `test/presentation/design_rules_test.dart`.
  - **Navigation:** go_router.
- Brand: navy and BISO blue lead; sky only on navy; sun `#FECD45` as a fill only, never as text.
- Every string goes in both `lib/generated/l10n/app_en.arb` and `app_no.arb`, then `flutter gen-l10n`; the generated files are committed.
- Tests: `flutter_test`, `MockClient`, `fake_async`, hand-written fakes (no mockito), and `pumpBisoScreen` for screens.
- Commits are `type(scope): summary`. Never bump the version in `pubspec.yaml`, and never push.
- Privacy: render only what the view gives. The other participants that appear are roommates' and buddy-group members' names and the bus contact (D8).
- `flutter analyze` must stay clean, and `flutter test` must pass.

## Review Focus

1. **On the bus with no coverage.** The trip screen shows the last data it saw, with "Last updated …", and doesn't crash or blank. → Task 2 `shows the cached view when offline`.
2. **A push tap that cold-starts the app.** It lands on the trip screen. → Task 3 `a big-event push opens the trip screen`.
3. **Another account on the same phone, or signed out.** It never sees the previous account's cached trip or ticks. → Task 2 `cache and ticks are per account`.
4. **The app open across midnight into the going-home day.** The screen refreshes on resume and every 5 minutes, and shows the home bus first. → Task 2 `refreshes on resume and every five minutes`.
5. **Large text (textScale 2), long names, and Norwegian copy.** No overflow in the cards. → Task 4 `no overflow at large text`.

---

### Task 1: Models and API client

**Files:**
- Create `lib/data/models/big_event_view.dart` (+ `test/data/models/big_event_view_test.dart`).
- Create `lib/data/services/big_events_api_client.dart` (+ `test/data/services/big_events_api_client_test.dart`).

**Produces:**
```dart
enum BigEventPhase { before, during, goingHome, after, hidden }
class BigEventSummary { slug, name, phase, startsAt, endsAt, int? daysToGo; factory fromJson }
class BigEventView { event, phase, me, buses, room, groups, programme, moment, checklist, info, contacts, links, updates; factory fromJson; Map<String,dynamic> toJson() /* for the offline cache */ }
// + BigEventInfo, BigEventPhaseInfo, BigEventMe, BigEventBuses, BigEventBus, BigEventRoom, BigEventGroup (kind enum buddy|team|other), BigEventProgrammeItem, BigEventMoment, BigEventChecklistItem (auto enum ticket|membership|null), BigEventInfoPage, BigEventContact, BigEventLink, BigEventUpdate
abstract interface class BigEventsApi { Future<List<BigEventSummary>> fetchMine(); Future<BigEventView> fetchView(String slug, {required String locale}); }
enum BigEventsApiErrorKind { network, unauthorized, notFound, notParticipant, notDeployed, server }
class BigEventsApiException implements Exception { final BigEventsApiErrorKind kind; final int? statusCode; }
class BigEventsApiClient implements BigEventsApi { BigEventsApiClient({http.Client? httpClient, ApiJwtProvider? jwtProvider, ApiJwtInvalidator? invalidateJwt}); }
```

- [ ] **Step 1: Failing tests.**
  - `parses a full view and survives missing optional fields`
  - `unknown phase is hidden, unknown kinds fall back`
  - `toJson round-trips`
  - `sends the token and the locale`
  - `401 retries once with a fresh token and never signs out`
  - `maps 403 not_participant, 404 not_found, 404 without a token to notDeployed, timeouts to network`
- [ ] **Step 2–4:** RED, then implement (model it on `BenefitsApiClient`), then GREEN.
- [ ] **Step 5: Commit** `feat(big-events): models and api client`.

---

### Task 2: Providers, offline cache and checklist store

**Files:**
- Create `lib/providers/big_events/big_events_providers.dart` (+ tests).
- Create `lib/data/services/big_event_cache.dart` (+ tests).
- Create `lib/providers/big_events/big_event_checklist_provider.dart` (+ tests).

**Produces:**
- `bigEventsApiProvider`
- `bigEventsClockProvider` (injectable `DateTime Function()`)
- `myBigEventsProvider`: `FutureProvider.autoDispose<List<BigEventSummary>>`. Signed out gives `[]`; an error gives `[]` for Home.
- `bigEventViewProvider`: `AsyncNotifierProvider.autoDispose.family<…, BigEventViewState, String>`.
  - `BigEventViewState = { BigEventView? view; DateTime? cachedAt; BigEventsApiErrorKind? error }`, so the screen can show a cached view with a stale line, or a state.
  - Implements A4 and A5.
  - `refresh()` forces a fetch.
- `bigEventChecklistProvider(slug)`: a `Notifier` holding `Set<String>` of ticked ids, with `toggle(id)`, persisted per A8.

- [ ] **Step 1: Failing tests:**
  - `shows the cached view when offline`
  - `cache and ticks are per account`
  - `refreshes on resume and every five minutes` (`fake_async`)
  - `clears the cache on not_participant`
  - `signed out lists no big events`
  - `ticks survive a restart`
- [ ] **Step 2–4.**
- [ ] **Step 5: Commit** `feat(big-events): providers, offline cache and checklist`.

---

### Task 3: Routes, deep links and push taps

**Files:**
- Modify `lib/data/services/deep_link_service.dart` (`_bisoRouteFor` host `big-event`; `_universalRouteFor` segment `big-events`).
- Add a `bigEventRouteFor(String? slug)` helper next to `eventRouteFor`.
- Modify `lib/main.dart` routes (A1); the screen widgets come from Task 4/5, so use placeholders until then if needed.
- Add tests to `test/data/services/deep_link_service_test.dart` (or the existing deep-link test file), `announcement_route_test.dart` and `notification_service_tap_test.dart`.

- [ ] **Step 1: Failing tests:**
  - `biso big-event link opens the trip`
  - `app universal link opens the trip`
  - `an empty slug goes home`
  - `a big-event push opens the trip screen` (announcement data with `deep_link: "biso://big-event?slug=winter-games-2027"`)
  - `an inbox entry for a big-event message opens the trip`
- [ ] **Step 2–4.**
- [ ] **Step 5: Commit** `feat(big-events): routes and deep links`.

---

### Task 4: Trip screen

**Files:**
- Create `lib/presentation/screens/big_events/big_event_screen.dart` and `lib/presentation/widgets/big_events/{hero,bus_card,room_card,now_next_card,updates_card,checklist_card,tiles,contacts_section,links_section,states}.dart` (+ widget tests).
- Add the ARB strings (A11) and add the files to `migratedFiles`.

**Produces:** A6 per phase, A7 states, the A8 checklist interaction, the A5 stale line, and pull-to-refresh. Contact rows are tap-to-call (`tel:`) and `mailto:`, with the emergency badge. Link rows open externally. The maps link opens externally. The pattern is `_launchOrCopy` (`campus_leadership_section.dart:297-315`) through an injectable opener provider.

- [ ] **Step 1: Failing tests:**
  - `before shows the countdown, the out bus once published, room and checklist`
  - `during shows important updates first and now and next`
  - `the going-home day shows the home bus first`
  - `after shows thanks and links`
  - `the room never shows the room's name`
  - `not on the list offers connect your ticket`
  - `automatic checklist items can't be ticked`
  - `no overflow at large text` (textScale 2, long names, `no` locale)
  - `contacts call and email`
- [ ] **Step 2–4.**
- [ ] **Step 5: Commit** `feat(big-events): trip screen`.

---

### Task 5: Programme, updates and info pages

**Files:** Create `lib/presentation/screens/big_events/{big_event_programme_screen,big_event_updates_screen,big_event_info_screen}.dart` (+ tests). Wire them into Task 3's child routes and Task 4's tiles. Add them to `migratedFiles`.

**Produces:**
- **Programme:** every item grouped by Oslo day ("søndag 24. januar"). Now is marked during the event, and multi-day items show both dates.
- **Updates:** newest first. Important pinned updates sit on top during the event, and automatic ones carry a small label.
- **Info:** the list, plus a detail page that renders `html` with `PremiumHtmlRenderer.full` and opens links externally.

- [ ] **Step 1: Failing tests:**
  - `programme groups by Oslo day`
  - `updates put pinned important first`
  - `info page renders its html`
  - `an unknown info id shows the not-found state`
- [ ] **Step 2–4.**
- [ ] **Step 5: Commit** `feat(big-events): programme, updates and info pages`.

---

### Task 6: Home card

**Files:** Create `lib/presentation/widgets/home/home_big_event_card.dart` (+ test). Modify `lib/presentation/screens/home/premium_home_screen.dart` so it is the first sliver. Add it to `migratedFiles`.

**Produces:** A9, following `home_benefits_section.dart`: it collapses to nothing when there is no data.

- [ ] **Step 1: Failing tests:**
  - `shows the countdown card for my big event`
  - `shows nothing when signed out or not in one`
  - `tapping opens the trip`
  - `hidden events don't show`
- [ ] **Step 2–4.**
- [ ] **Step 5: Commit** `feat(big-events): home card`.

---

### Task 7: Remove the old "Your bus" card

**Files:** Delete the A10 files. Modify `lib/presentation/widgets/event/event_detail_body.dart` (drop `YourTripCard`) and `test/presentation/screens/events/event_detail_screen_test.dart` (drop the `myTripProvider` override). Remove any unused generated `lib/types/event_segments.dart` / `segment_members.dart` imports only if nothing references them; leave generated files in place.

- [ ] **Step 1:** Delete, then `flutter analyze` (clean) and `flutter test` (pass).
- [ ] **Step 2: Commit** `refactor(events): remove the old your-bus card`.

---

### Task 8: Docs and verification

**Files:** `CLAUDE.md`: add a "Big events" feature section in the same shape as the Event RSVP section. It covers the screens, providers, client, routes, deep links, offline cache, checklist store, and the spec link (BISO-Sites spec path).

- [ ] **Step 1:** Write it.
- [ ] **Step 2:** Run `flutter gen-l10n` (no diff), then `flutter analyze` (clean), then `flutter test` (all pass).
- [ ] **Step 3: Commit** `docs(big-events): app section in CLAUDE.md`.

---

## Owner steps after Stage 5

- Deploy Stages 1–4 (api with `/api/big-events`) before testing the app against production.
- Merge to `main`, which triggers the release workflow (a minor bump). Target: in the stores by **8 January 2027**.
- Once it is live, turn on "Big events: open in the app" (`big_events_app_screen`) on the web. Check on real iOS and Android devices.
- Then update the BISO-Sites docs that say "no app screen yet":
  - `guide/big-events/content.mdx`
  - `guide/big-events/messages.mdx`
  - `developers/change-it/the-mobile-app.mdx`
- Device QA: a cold-start push tap; the trip screen offline (airplane mode); the Home card; large text.
