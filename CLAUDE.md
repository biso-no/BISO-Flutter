# CLAUDE.md - BISO App Flutter Migration Documentation

## Project Overview
**App Name:** BISO (Business School Student Organization App)  
**Organization:** Norwegian Business School (BI)  
**Target Platform:** iOS & Android  
**Current Stack:** React Native (Expo) → **Migration Target:** Flutter  

## Core Business Logic

### Purpose
A comprehensive student organization app for Norwegian Business School campuses, providing:
- Event discovery and management
- Student marketplace for buying/selling
- Volunteer/job opportunities
- Expense reimbursement system
- Department/club discovery
- Real-time chat functionality
- Push notifications for updates

### Target Users
- BI students across 4 Norwegian campuses
- Student organization members
- Department administrators
- Event organizers

## Architecture Overview

### Backend Services

#### Primary Backend: Appwrite
- **Base URL:** `https://appwrite.biso.no/v1`
- **WebSocket:** `wss://appwrite.biso.no/v1/realtime`
- **Database ID:** `app`
- **Project ID:** `biso`

#### AI Service
- **URL:** `https://68233095312e736521e7.appwrite.biso.no/`
- **Purpose:** AI copilot for student assistance

#### External APIs
- WordPress API for events: `https://biso.no/wp-json/biso/v1/events`

### Authentication System

#### Methods
1. **OTP Authentication (Primary)**
   - Email-based OTP verification
   - 6-digit code system
   - Session management via Appwrite

2. **OAuth Integration**
   - Microsoft OAuth for BI student accounts (@bi.no domain)
   - Single sign-on capabilities

3. **Magic Links**
   - Email-based authentication links
   - Fallback authentication method

### Database Collections

| Collection | Purpose | Key Fields |
|------------|---------|------------|
| `user` | User profiles | name, phone, address, city, zip, campus_id, departments, avatar |
| `student_id` | Student identification | student_number, user_id, verified |
| `campus` | Campus information | name, description, location, benefits |
| `departments` | Student organizations | Name, description, logo, campus_id, active |
| `events` | Campus events | title, date, venue, organizer, description |
| `products` | Marketplace items | name, price, description, seller_id, images |
| `jobs` | Volunteer positions | title, department, description, requirements |
| `expense` | Reimbursement requests | amount, description, attachments, status, user_id |
| `chats` | Chat rooms | name, participants, team_id |
| `chat_messages` | Messages | content, sender_id, chat_id, timestamp |
| `notifications` | Push notifications | title, body, user_id, status |
| `subs` | Notification subscriptions | user_id, topic, subscribed |
| `notices` | System notices | title, description, priority, isActive |
| `biso_membership` | Membership status | user_id, type, valid_until |

## Features & Screens

### 1. Authentication Flow
**Screens:**
- Login Screen (Email input)
- OTP Verification Screen
- BI OAuth Login Option

**Implementation Requirements:**
- Validate @bi.no or @biso.no email domains
- 6-digit OTP input with auto-focus
- Session persistence
- Biometric authentication support (future)

### 2. Onboarding
**Steps:**
1. Personal Information (name, phone, address)
2. Campus Selection (Oslo, Bergen, Trondheim, Stavanger)
3. Department/Interest Selection
4. Notification Preferences

**Data Storage:**
- Profile creation in `user` collection
- Department associations
- Notification topic subscriptions

### 3. Home Tab
**Components:**
- Campus Hero Section (weather, campus info)
- Category Selector (All, Events, Marketplace, Jobs)
- Events carousel (horizontal scroll)
- Products grid (2-column layout)
- Jobs list

**Data Sources:**
- Events: WordPress API + Appwrite
- Products: Appwrite `products` collection
- Jobs: Appwrite `jobs` collection

### 4. Explore Tab
**Categories:**
- Events → `/explore/events`
- BISO Shop → `/explore/products`
- Clubs & Units → `/explore/units`
- Reimbursements → `/explore/expenses`
- Job Board → `/explore/volunteer`

### 5. Profile Tab
**Sections:**
- Personal Details (editable)
- Student ID Management
- Department Affiliations
- Notification Settings (per topic)
- Payment Information
- Expense History
- Language Settings (Norwegian/English)

**Features:**
- Avatar upload
- Bank account management (Norwegian format: 11 digits)
- Push notification toggle per category

### 6. Chat System
**Components:**
- Chat list view
- Individual chat rooms
- Real-time messaging
- Team-based chats

**Implementation:**
- WebSocket connection for real-time updates
- Message persistence in Appwrite
- Team/group chat support

### 7. Expense Management
**Multi-step Form:**
1. Payment Details (bank account, prepayment)
2. Department Selection
3. Attachment Upload (receipts)
4. Event Association (optional)
5. Description & Review

**File Handling:**
- Support formats: PDF, PNG, JPG, JPEG, WebP, HEIC
- Multiple attachment support
- OCR capability for receipt scanning

### 8. AI Copilot
**Features:**
- Floating action button
- Chat interface
- Context-aware responses
- Campus-specific information

## UI/UX Design System

### Design system (2026-09)
Tokens, type and components are defined in
`docs/superpowers/specs/2026-09-11-glass-header-and-screen-redesign-design.md`.
Screens import `lib/presentation/widgets/biso/biso.dart` and build on
`BisoPage`; colors come from `BisoPalette.of(context)` and `BisoAccent`;
Museo Sans is weight 300 and only for large type; icons are CupertinoIcons.
`test/presentation/design_rules_test.dart` enforces this for migrated files.

### Animation Guidelines
- Spring animations for interactions
- Fade transitions between screens
- Scale effects on press (0.97)
- Smooth scrolling with momentum
- Skeleton loaders during data fetch

## State Management Architecture

### Global State Requirements

#### Auth State
```dart
class AuthState {
  User? user;
  bool isAuthenticated;
  String? sessionToken;
  Map<String, dynamic> preferences;
}
```

#### Profile State
```dart
class ProfileState {
  Profile? profile;
  StudentId? studentId;
  List<Department> departments;
  String? avatarUrl;
}
```

#### Campus State
```dart
class CampusState {
  Campus? selectedCampus;
  WeatherData? weather;
  List<Event> campusEvents;
}
```

#### UI State
```dart
class UIState {
  bool isDarkMode;
  String locale; // 'no' or 'en'
  Map<String, bool> loadingStates;
  List<Notice> activeNotices;
}
```

## API Integration Patterns

### REST API Calls
```dart
// Example pattern for API calls
Future<List<Event>> fetchEvents(String? campusId) async {
  final query = campusId != null 
    ? [Query.equal('campus_id', campusId)]
    : [];
    
  return databases.listDocuments(
    databaseId: 'app',
    collectionId: 'events',
    queries: query
  );
}
```

### Real-time Subscriptions
```dart
// WebSocket subscription pattern
final subscription = realtime.subscribe([
  'databases.app.collections.chats.documents',
  'databases.app.collections.chat_messages.documents'
]);

subscription.stream.listen((response) {
  // Handle real-time updates
});
```

### File Upload Pattern
```dart
Future<String> uploadFile(File file, String bucketId) async {
  final result = await storage.createFile(
    bucketId: bucketId,
    fileId: ID.unique(),
    file: InputFile.fromPath(path: file.path)
  );
  return result.$id;
}
```

## Navigation Structure

```
/
├── (auth)
│   ├── login
│   └── verify-otp
├── (onboarding)
│   └── steps [1-4]
├── (tabs)
│   ├── home
│   ├── explore
│   │   ├── events
│   │   ├── products
│   │   ├── units
│   │   ├── expenses
│   │   └── volunteer
│   ├── chat
│   └── profile
└── (modals)
    ├── event-detail
    ├── product-detail
    ├── job-detail
    └── expense-form
```

## Push Notifications

### Topics
- `events` - Campus events
- `products` - New marketplace items
- `jobs` - Volunteer opportunities
- `expenses` - Expense status updates

### Implementation
- Firebase Cloud Messaging for Android
- APNs for iOS
- Topic-based subscriptions
- Per-category toggle in settings

## Localization

### Supported Languages
- English (en)
- Norwegian (no)

### Key Translation Areas
- UI labels and buttons
- Error messages
- Form validation messages
- Date/time formatting
- Currency formatting (NOK)

## Performance Optimizations

### Image Handling
- Lazy loading for lists
- Progressive image loading
- Cache management
- Thumbnail generation for uploads

### Data Caching
- Local database for offline support
- Cache expiration policies
- Background sync for updates

### List Performance
- Virtual scrolling for long lists
- Pagination (20 items default)
- Pull-to-refresh functionality
- Skeleton loaders

## Security Requirements

### Authentication
- Secure token storage (Flutter Secure Storage)
- Biometric authentication option
- Session timeout handling
- OAuth token refresh

### Data Protection
- HTTPS for all API calls
- Input sanitization
- File type validation
- Rate limiting awareness

## Testing Requirements

### Unit Tests
- Business logic validation
- API response parsing
- State management
- Form validation

### Integration Tests
- Authentication flow
- Expense submission
- Chat functionality
- Navigation flows

### E2E Tests
- Complete user journeys
- Cross-campus functionality
- Payment flows
- Multi-language support

## Deployment Configuration

### Environment Variables
```dart
const String APPWRITE_ENDPOINT = 'https://appwrite.biso.no/v1';
const String APPWRITE_PROJECT_ID = 'biso';
const String AI_API_URL = 'https://68233095312e736521e7.appwrite.biso.no/';
```

### Build Flavors
- Development
- Staging  
- Production

### Platform-Specific
#### iOS
- Bundle ID: `com.biso.no`
- Minimum iOS: 15.6
- Push notifications setup
- App Store configuration

#### Android
- Package: `com.biso.no`
- Min SDK: 24 (Flutter's default)
- Compile SDK: 37 (permission_handler_android 14); Target SDK: Flutter's default (36)
- Google Services setup

## Migration Checklist

### Phase 1: Core Setup ✅ COMPLETED
- [x] Initialize Flutter project
- [x] Configure Appwrite SDK
- [x] Setup navigation (go_router)
- [x] Implement theme system
- [x] Setup localization

### Phase 2: Authentication ✅ COMPLETED
- [x] Email/OTP flow
- [x] OAuth integration
- [x] Session management
- [x] Onboarding flow

### Phase 3: Main Features ✅ COMPLETED
- [x] Home screen with categories
- [x] Events listing and details
- [x] Marketplace functionality
- [x] Jobs/volunteer board
- [x] Profile management

### Phase 4: Advanced Features ✅ COMPLETED
- [x] Expense management system
- [x] Chat functionality
- [x] Push notifications (structure ready)
- [ ] AI copilot integration
- [ ] Offline support

### Phase 5: Polish 🚧 IN PROGRESS
- [x] Animations and transitions
- [x] Error handling
- [x] Loading states
- [ ] Performance optimization
- [ ] Accessibility

### 🎯 MAJOR ARCHITECTURAL UPDATES COMPLETED
- [x] **Public-First App Architecture** - App now publicly accessible without authentication walls
- [x] **Campus-Centric Design** - Beautiful campus switcher with weather, stats, and unique theming
- [x] **Real-time Chat System** - Complete WebSocket-based messaging with reactions, replies, file attachments
- [x] **Multi-step Expense System** - Norwegian bank validation, file uploads, department selection
- [x] **Conditional Authentication** - Smart auth prompts only for features requiring user data

## Development Notes

### Critical Business Rules
1. Only @bi.no or @biso.no emails can register
2. Norwegian bank accounts must be 11 digits
3. Campus selection affects all content filtering
4. Expense attachments are mandatory
5. Student ID verification is optional but recommended

### Known Complexity Areas
1. Real-time chat with team-based permissions
2. Multi-step expense form with file uploads
3. WordPress API integration for events
4. Campus-specific content filtering
5. Notification topic management

### Third-party Dependencies
- Appwrite SDK for backend
- Firebase for push notifications
- Image picker for file uploads
- PDF viewer for expense receipts
- Markdown renderer for AI responses
- QR code scanner (future feature)

## Support & Resources

### API Documentation
- Appwrite: https://appwrite.io/docs
- WordPress REST API: https://developer.wordpress.org/rest-api/

### Design Resources
- BI Brand Guidelines
- Material Design 3 for Flutter
- iOS Human Interface Guidelines

### Contact
- Technical queries: Development team
- Business logic: BISO administrators
- Design decisions: UX team

---

## 🚀 CURRENT IMPLEMENTATION STATUS (Last Updated: August 2025)

### ✅ FULLY IMPLEMENTED FEATURES

#### 🏛️ Campus Management System
- **Campus Switcher Widget**: Beautiful modal with weather data, stats, and campus-specific theming
- **Campus Data Model**: Complete with weather, statistics, and visual assets
- **Campus State Management**: Riverpod-based with persistent storage
- **Location**: `lib/presentation/widgets/campus_switcher.dart`, `lib/providers/campus/campus_provider.dart`

#### 🏠 Public-Access Home Screen
- **Hero Campus Section**: Gradient background with campus branding
- **Live Campus Stats**: Student count, events, jobs with weather widget
- **Smart Navigation**: Direct links to explore content without auth barriers
- **Location**: `lib/presentation/screens/home/home_screen.dart`

#### 💬 Real-Time Chat System
- **WebSocket Integration**: Live messaging with Appwrite realtime subscriptions
- **Message Features**: Reactions, replies, editing, deletion, file attachments
- **Chat Types**: Direct, group, team, and department chats
- **UI Components**: Chat list, conversation screen, new chat creation
- **Location**: `lib/presentation/screens/chat/`, `lib/data/services/chat_service.dart`

#### 🎟️ Events Management
- **WordPress Integration**: Fetches events from BISO WordPress API
- **Campus Filtering**: Shows events specific to selected campus
- **Event Details**: Complete event information display
- **Location**: `lib/presentation/screens/explore/events_screen.dart`

#### 🛒 Marketplace System
- **Product Listings**: Browse and search marketplace items
- **Product Details**: Complete product information with images
- **Campus-Specific**: Filtered by selected campus
- **Location**: `lib/presentation/screens/explore/marketplace_screen.dart`

#### 🛒 Webshop Checkout & Payments
- **Cart**: local, per-account and persisted (`shop_cart_v1` in SharedPreferences).
  A line is a *configuration* — product + variation + the buyer's custom-field
  answers — so two sizes of one hoodie are two lines. Mirrored into
  `cart_reservations` through `PUT/DELETE /api/shop/cart` so stock is held the
  same way the website holds it (best effort; overselling is prevented by the
  checkout route and the atomic stock decrement, not by the hold).
- **Pricing is never computed in the app**: `POST /api/payment/checkout/quote`
  runs the same trusted pipeline the checkout route runs and returns the
  amounts, so the price shown is the price charged. Checkout rejects a total
  that disagrees with its own, which is why guessing is not an option — the
  member discount depends on a 24SO membership lookup the app cannot perform.
- **Payment providers are asked for, not assumed**: `GET /api/payment/providers`
  reports each provider's kill switch *and* whether its credentials are
  configured. `payment_settings` is not readable by end users, so only the
  server can answer this. Only `available` providers are offered.
- **Return handling**: checkout is started with `client: "app"`, so
  `/api/checkout/return` on the website — after it reconciles the payment and
  posts the invoice — deep-links to `biso://shop/order?orderId=…&status=…`.
  The deep link is the fast path only; the order screen also verifies on
  resume and polls while pending, and revenue settlement never depends on the
  app (the provider webhook and the reconciliation cron cover it).
- **Recovering an interrupted payment**: the buyer leaves the app to pay, so
  the app can be evicted while they are gone. `CheckoutController` persists a
  marker naming the order and is constructed in `BisoApp.build`, not lazily by
  a shop screen — a cold launch straight to Home must still resolve it. It
  verifies on construction as well as on resume, because a cold launch is not
  a resume: `AppLifecycleListener` reports *changes*, and the app is already
  resumed by the time the listener exists.
- **A paid order gives up only the lines it was placed for, and only its own.**
  The buyer can leave a pending order, keep shopping, and only then have the
  payment resolve, so `PendingCheckout` records `lineId -> quantity` at
  `start()` and `CartNotifier.removePurchased` subtracts exactly that. Clearing
  the whole cart would throw away items the order never contained. A marker
  written before this existed carries no lines and falls back to clearing.
  `_applyOutcome` acts only when the order matches the pending marker —
  `verifyOrder` also runs for any order opened from history — and claims that
  marker synchronously, so a resume and the order screen's poll resolving
  together debit the cart once. Recovery itself waits for `authState` to stop
  loading: the cart is per-account, and one built for nobody would discard the
  signed-in buyer's persisted lines and then persist that emptiness.
- **`member_only` is who a product is for, not a blanket prohibition.** The
  buyer's own verified membership (`hasValidMembershipProvider`) decides, the
  same rule the website applies when it filters those products out of the shop
  for non-members. The app checks it twice — on the product page and again at
  checkout, since `CartItem.memberOnly` travels with the line and a membership
  can lapse while it sits in the cart. The server-side check on orders is
  what makes it a real boundary; the app's checks are presentation.
  Membership comes from `hasValidMembershipProvider` in
  `lib/providers/membership/membership_overview_provider.dart` (see Membership
  below), never from the auth state.
- **`unlisted` products are reachable only by link.** List and count reads
  keep rows where `unlisted` is false or null; the by-id read ignores the
  flag, because a link is how those products are meant to be opened.
- **Events are ticketed by a third party** through `ticket_url`. A
  `member_only` event disables the ticket button for non-members; the member
  price is shown, and the ticket seller is what applies it.
- **`addProduct` reports what landed.** The stock hold is written as part of
  the add and the cart is clamped to what the server could hold — per product,
  oldest line first — so the requested configuration can be dropped while
  another variation of the same product survives. The cart therefore cannot be
  used to judge an add; `CartAddResult` is the answer. For the same reason
  `CartNotifier.ready` exists: the cart is built lazily, and a checkout
  resolved at launch must not have its `clear()` undone by the restore landing
  afterwards.
- **Location**: `lib/providers/shop/`, `lib/data/services/shop_api_client.dart`,
  `lib/data/services/order_service.dart`, `lib/presentation/screens/shop/`
- **Routes**: `/explore/products/cart`, `/explore/products/checkout`,
  `/explore/products/order/:orderId`, `/explore/products/orders`

#### 🎫 Membership (verification, BI sign-in, purchase)
- **Source of truth is 24SevenOffice, read by the server.** `GET /api/membership` returns the
  live status (a 24SO customer category matched to a `memberships` row that has not expired —
  valid through its expiry day in Oslo), the same purchase gate as biso.no's join page, and the
  plans on offer. The app never decides membership itself.
- **Verified at launch and on return.** `membershipOverviewProvider` loads as soon as a signed-in
  user is known (`BisoApp.build` listens to it), re-verifies on resume after 10 minutes, and keeps
  the last verified overview per user for offline display (marked `fromCache`).
  `hasValidMembershipProvider` trusts a cached answer for 24 hours; prices are always server-side.
- **Students sign in with BI; there is no account linking.** Sign-in is BI or a login link, as on
  the web (Google and Apple are gone). BI's Azure tenant is reachable only through Appwrite's OIDC
  provider: `BiSignInService` opens `…/account/tokens/oauth2/oidc` (scopes `openid email profile`)
  in an ephemeral browser sheet (`flutter_web_auth_2`, `preferEphemeral: true`), so a BI identity
  never attaches to a session left in Safari or Chrome. The sheet returns to
  `appwrite-callback-biso://bi-sign-in/success` (token `userId` + `secret`) or `/failure`
  (Appwrite `error` JSON; `general_bad_request` means BI could not sign into the existing account
  holding the BI email, and the copy points to a login link). Only on success is the app's
  current session replaced: push is detached first (as on sign-out) for a signed-in student, then
  the old session is deleted and the new one created, so cancelling or failing BI leaves a
  signed-in student signed in. Then `POST /api/auth/bi-sync` copies the student number
  (`BiSyncApiClient`); its errors show the web's `needsBiLink.*` copy, and
  `directory_unavailable` counts as linked. The membership card and the member pass use
  `continueWithBi`: sync first (a student whose app died after BI sign-in needs no second
  sign-in), sign in with BI only for `no_bi_identity`, and on a 401 re-read the auth state (the
  screen then offers sign-in). Its `BiContinueOutcome` keeps a failed BI sign-in (shown with the
  login screen's copy) apart from a sync error. `getCurrentUser` keeps whoever is signed in for an
  offline launch, however they signed in. Android receives the BI return in flutter_web_auth_2's
  `CallbackActivity`.
  `student_id` and the `bi_*` columns are server-written only; profile rows are read-only to
  their owner and profile edits go through `PUT /api/profile`.
- **Purchase** uses `POST /api/payment/{provider}/membership-checkout` with `client: "app"`,
  offering only providers `GET /api/payment/providers` reports as available.
  `MembershipCheckoutController` (built in `BisoApp.build`) persists the order, resolves it at
  launch, on resume and from `biso://membership?orderId=…`, then re-checks the membership until
  24SevenOffice shows it.
- **A membership counts only between its start and expiry (Oslo dates).** One bought for next
  season arrives in `upcomingMemberships`; the student is not a member until it starts, and
  `already_member` without `isMember` means exactly that. The screens say when it starts, and so
  does the member pass (its endpoint answers `not_member` for it).
- **The server decides what is on sale.** `offeredPlans` can hold a `current` and a `next` plan of
  one duration (June, December, renewals). The screen shows one row per duration, never the plan
  `name` (a 24SO product name), and offers the "start next semester" choice only when both exist.
  The Appwrite `memberships` rows' `canPurchase`/`status` are meaningless and never read.
- **Activation** finishes when the bought plan shows among the active *or* upcoming memberships
  (`landedPurchase`); the pending marker remembers the plan's id and dates for that.
- **Location**: `lib/providers/membership/`, `lib/data/services/membership_api_client.dart`,
  `lib/presentation/screens/profile/membership_screen.dart`; BI sign-in in
  `lib/data/services/bi_sign_in_service.dart`, `lib/data/services/bi_sync_api_client.dart`,
  `lib/providers/auth/bi_sign_in_provider.dart`. **Route**: `/profile/membership`.

#### 🪪 Member pass and membership scanning
- **The server signs and decides everything.** `GET /api/member-pass` returns either the pass
  state (`no_bi_identity`, `not_member`, `expired`, `unavailable`) or an active pass with 20
  signed `v1` codes (one per 30 s slot), `serverNow`, the day color and wallet flags. The app
  shows the code for `(now + drift) ~/ 30000`. It refetches below 4 codes, retries every 15 s while
  offline or low, and refetches on resume and on connectivity changes. Network errors keep what
  is shown (offline); other failures keep an active pass only while it has a usable code,
  otherwise show "unavailable"; a 401 shows sign-in. Codes, JWTs and scanned strings stay in
  memory and are never logged.
- **Rules live in pure classes:** `MemberPassSession` (pass) and `ScanGate` (20 s repeat
  filter, keyed by member id) mirror the web `pass-refresh.ts` / `scan-repeat.ts`.
- **Presentation mode** keeps the screen awake at full app brightness, and undoes both when the
  app leaves the foreground or the route closes.
- **The scanner screen stops its camera when the app leaves the foreground** and restarts it on
  return (unless a result is showing), because `mobile_scanner` only handles lifecycle itself when
  it owns its controller.
- **Wallet:** iOS downloads the `.pkpass` and hands it to `PKAddPassesViewController` through the
  `biso/wallet` channel in `AppDelegate.swift`. Android opens the `saveUrl` from
  `GET /api/member-pass/google`. The badges are the official assets in `assets/wallet/`; Apple's
  are converted for flutter_svg by `tool/inline_svg_styles.py`.
- **Scanning access is a server grant**, given by admins to an email address.
  `GET /api/member-pass/scanner` (200 or 403) decides both the Explore tile and the
  `/explore/scan` route guard. `POST /api/member-pass/scan` re-checks the grant on every scan.
  The old controller mode, the `validators` team check and the
  `issue_pass_token`/`verify_pass_token` functions are gone from the app.
- **Before the API deploys**, a 404 from `/api/member-pass` reads as "unavailable" and a 404 from
  `/scanner` reads as "no access". Nothing else treats 404 that way.
- **Location**: `lib/providers/member_pass/`, `lib/data/services/member_pass_api_client.dart`,
  `lib/presentation/screens/profile/member_pass_screen.dart`,
  `lib/presentation/screens/scanner/`. **Routes**: `/profile/member-pass`, `/explore/scan`.
- **Spec**: `docs/superpowers/specs/2026-09-17-member-pass-and-scanner-design.md`.

#### 🔔 Notification inbox (read and cleared state)
- **`announcements` decides what is in the inbox; `user_notifications` only holds state.** The app
  lists broadcasts, topics and targeted sends (`users`, `segment`) from `announcements` (a targeted
  row is readable only by its recipients), then reads the student's `user_notifications` rows for
  exactly those ids. Never the student's newest rows: a row is written whenever one is opened.
- **Every write goes through `apps/api`.** `POST /api/notifications/read` and `/clear` take
  `{announcementIds}` (at most 100) and write with the admin key; the table gives clients no
  create permission. A read sets only `read`, a clear sets `read` and `cleared`, and nothing sets
  them back, so cleared is permanent and follows the account.
- **The inbox shows a read or clear at once and undoes it only if it fails.** A failed read goes
  back to unread quietly; a failed clear puts the rows back and says so. Ids being saved, or saved,
  are laid over every fetch, so a refresh never brings a cleared row back.
- **Clearing:** swipe a row right to left, or "Clear all", which clears exactly the rows on screen
  under the current filter (pinned urgent rows included) after a confirmation.
- **Location**: `lib/data/services/notifications_api_client.dart`,
  `lib/data/services/notification_inbox_service.dart`, `lib/providers/notification/notification_provider.dart`,
  `lib/presentation/screens/notifications/`.
- **Spec**: `docs/superpowers/specs/2026-10-22-inbox-read-and-clear-design.md`.

#### 🙋 Event RSVP (Going / Maybe / Not going)
- **Answers go through `apps/api`**: `GET/POST /api/events/{id}/rsvp`
  (`EventRsvpApiClient`). The `event_rsvps` table has no client write access (each
  student can read only their own row); the server writes with the admin key and decides whether answers are still open.
- **Counts are public, names are not.** Anyone sees "N going · M maybe"; the app never learns who
  answered. A signed-in student also gets their own answer back.
- **Members-only events need membership to answer** (`hasValidMembershipProvider`); a non-member
  sees the counts only. Signed-out visitors get a sign-in button. The card renders nothing for a
  finished or cancelled event, when answers are closed, or when the route is not deployed yet.
- **The card shows an answer at once and undoes it only if saving fails** (a snackbar says so).
  "Going" does not get a ticket; the card says so when the event has a ticket link.
- **Answers are pill buttons outlined in `palette.primary`, the chosen one filled**, not a
  `SegmentedButton` (its chosen tint read as disabled) or the theme's `OutlinedButton` (borderless,
  with a fill close to the page colour). "Going" spans the row and the other two share the next;
  when the reader's text is too large for half a row, all three stack.
- **Location**: `lib/data/models/event_rsvp.dart`, `lib/data/services/event_rsvp_api_client.dart`,
  `lib/providers/events/event_rsvp_provider.dart`,
  `lib/presentation/widgets/event/event_rsvp_card.dart` (placed in `EventDetailBody`).
- **Routes**: none of its own; it sits on the event detail screen.
- **Spec**: BISO-Sites `docs/superpowers/specs/2026-10-27-event-rsvp-design.md`.

#### 🧳 Big events (Winter Games trip screen)
- **The trip screen for a big event**: countdown, buses, room, Now/Next, programme, updates,
  checklist, practical info, contacts and links, arranged by phase (before, during, going home,
  after; the going-home day keeps the Programme, Practical info and Updates tiles, R15). It reads
  `apps/api` `GET /api/big-events?locale=` (the Home card) and
  `GET /api/big-events/<slug>?locale=` (the trip view). The server decides what a student may see
  and which phase it is; the app only draws the view (`BigEventsApiClient`).
- **The saved trip shows first, then the screen refreshes in the background.** A failed fetch
  (network, server, a token hiccup, the route not deployed yet, or anything unexpected) keeps the
  saved view, marked with when it was saved, on the trip screen and its pages. A view saved on an
  earlier Oslo day leaves out Now / Next and today's programme.
- **The offline cache is per account and per language** (`BigEventCache`, SharedPreferences keys
  `big_event_view_<userId>_<slug>_<locale>`). It is cleared on not-participant and not-found, and
  another account's views are dropped the first time a new account uses it. The Home list is kept
  too (`big_event_list_<userId>`), and a list that loads saves each listed trip in the background,
  so a student who has only seen Home can still open the trip offline (R14).
- **Nothing outlives the trip** (R17): saved views, list entries and checklist ticks go once the
  trip ended more than 7 days ago (when the server hides it), and sign-out, or clearing every
  session, forgets the account's all (`BigEventCache.clearAccount`, called by `AuthNotifier`). A
  saved trip holds roommates' names and contact phones.
- **Refreshes on resume and every 5 minutes.** The 5-minute timer is the part that checks the app
  is in front; coming back to the front always fetches. Again when the language or the account
  changes, and when a link or push to the trip, or one of its pages, arrives while it is open
  (R16).
- **A 401 never signs the student out.** It counts as a token hiccup: the saved view stays.
- **Checklist ticks live on the device, per account** (`big_event_checklist_<userId>_<slug>`), not
  on the server. Automatic items ("Ticket connected", "Membership valid") come from the data and
  cannot be tapped.
- **Pinned Important updates stay on top until the trip ends**, then the rest, newest first. On
  the going-home day they come right after the home bus.
- **The room heading never uses the room name** (imported rooms are named after a person); it
  shows the number and the roommates.
- **Neutral words when the event has no travel** ("event", not "trip": `BigEventView.travel`).
- **All times are in Oslo time** (`lib/core/utils/oslo_time.dart`), whatever the phone's zone.
- **Home card**: `lib/presentation/widgets/home/home_big_event_card.dart`, the first sliver on Home,
  and the way into the trip. It refetches when the app resumes and keeps the last list offline
  (R14); it shows nothing signed out, for a hidden phase, or on a failure with nothing saved.
- **Removed**: the old "Your bus" card and its Appwrite segment service. Buses now come from the
  trip view.
- **Location**: `lib/providers/big_events/` (view, checklist, screen providers),
  `lib/data/services/big_events_api_client.dart`, `lib/data/services/big_event_cache.dart`,
  `lib/data/models/big_event_view.dart` + `big_event_parts.dart`,
  `lib/presentation/screens/big_events/`, `lib/presentation/widgets/big_events/`.
- **Routes**: `/big-events/:slug`, with `programme`, `updates` and `info/:infoId` beneath it,
  inside the shell. Deep links: `biso://big-event?slug=<slug>` and
  `https://biso.no/app/big-events/<slug>`. A push tap goes through `announcementRouteForData`
  and its `deep_link`.
- **Spec**: BISO-Sites `docs/superpowers/specs/2026-11-24-big-events-design.md` (D8, D11, D13).
  Backend: BISO-Sites `packages/shared/big-events/view/` and `apps/api/src/app/api/big-events/`.

#### 🚌 Bus check-in (Winter Games bus door)
- **What it is**: helpers with check-in access scan member passes at the bus door, per big event,
  bus and leg, and see the answer. It reads `apps/api` `GET /api/big-events/checkin` (access),
  `GET /api/big-events/checkin/<slug>/buses/<busId>?leg=` (the bus list),
  `POST /api/big-events/checkin/<slug>/scan` and `POST /api/big-events/checkin/<slug>/tick` (`BusCheckinApiClient`). The server decides who may scan which bus.
  Every call sends `?locale=no|en` from the app language, as the trip does.
- **The Explore tile shows only with access.** `BusCheckinAccessNotifier` keeps the answer in
  memory for `maxAge` (5 minutes), and refreshes it on resume and when Explore opens, like the
  scanner tile. A failed check or "not ready" is never kept, so the next one asks again; the
  gate offers Try again for both.
- **The last event, bus and leg are remembered per account** (`bus_checkin_choice_<userId>`). They
  are used only while access still lists that bus and, if chosen on an earlier Oslo day, while the
  leg is still that day's default. The leg defaults per event to Home on the Oslo day any of its
  buses leaves for home, otherwise Out (`defaultBusCheckinLeg`, for both the choose screen and a
  remembered choice).
- **The scanner reuses** `ScannerCamera`, `ScanGate` (one scan per member per 20 s; `forget` frees
  a member whose scan got no answer, so "try again" works; after an expired pass `holdCodeOnly`
  holds only that code, so the pass opened again scans at once) and `PassColors` plus the haptics.
- **The screen stays on while the bus scanner is open** (`wakelock_plus` through
  `busCheckinKeepAwakeProvider`), and may lock again on leaving. The membership scanner doesn't.
- **Answers and tones**: ok green; already checked in amber; wrong bus, no bus and invalid pass red;
  expired pass orange; not on the list grey, with "Open list" (no ticket is connected to that
  account, so they are checked in by hand). No connection, rate limited and failed are the app's
  own, also grey, and the pass can be shown again at once.
- **A scan has 10 s in all** (`scanBudget`: the token, the request and a 401 retry), then it reads
  "No connection". Ticks and list reads keep their 20 s timeouts.
- **403 (and 404 not found) close the scanner and re-check access; only a 503 `not_configured`
  closes it as "not ready"** (any other 503 is a failure to retry). **401 never signs out**: it
  re-checks access and shows "failed". Check-in is online only.
- **The count** is seeded from the bus list when the scanner opens, then follows scan answers and
  list ticks.
- **On the bus list, ticks are optimistic** and put back if the server refuses. It refreshes on
  resume too. Refreshes wait while ticks are pending, and the count always comes back from the
  server.
- **Phones appear only in the bus list.** Nothing is cached beyond the last choice.
- **Location**: `lib/providers/bus_checkin/` (access and choice, scan controller, list),
  `lib/data/services/bus_checkin_api_client.dart`, `lib/data/models/bus_checkin.dart`,
  `lib/presentation/screens/bus_checkin/`, `lib/presentation/widgets/bus_checkin/`,
  `lib/providers/member_pass/scan_gate.dart`. The tile is in `explore_screen.dart`.
- **Routes**: `/explore/bus-checkin` (gate and bus choice), `/explore/bus-checkin/scan` and
  `/explore/bus-checkin/list`, full screen and outside the shell.
- **Spec**: BISO-Sites `docs/superpowers/specs/2026-11-24-big-events-design.md` (D10, D11).
  Backend: BISO-Sites `packages/shared/big-events/checkin/` and
  `apps/api/src/app/api/big-events/checkin/`.

#### 💼 Jobs/Volunteer Board
- **Opportunity Listings**: Browse available positions by campus
  (`lib/presentation/screens/explore/jobs_screen.dart`).
- **Job page and applying**: `lib/presentation/screens/jobs/`. The detail page
  reads one open vacancy by slug or id (`JobService.getJob`); applying follows
  the web form's steps and posts to `apps/api` `POST /api/recruitment/applications`
  (`RecruitmentApiClient`, multipart, each PDF part `application/pdf`). Members-only
  vacancies gate on `hasValidMembershipProvider`; the server decides. The client
  refuses a CV and cover letter over 9 MB together (the API proxy caps bodies at
  10 MB).
- **My applications**: `GET /api/recruitment/applications`, shown at
  `/profile/applications`.
- **Routes**: `/explore/volunteer`, `/explore/volunteer/:jobId` (id or slug),
  `/explore/volunteer/:jobId/apply`, `/profile/applications`. Links:
  `biso://job?id=<id>` and `https://biso.no/app/jobs/<slug>`.

#### 💰 Expense Reimbursement System
- **Multi-Step Form**: 5-step process with validation
- **Norwegian Bank Validation**: MOD11 algorithm for account verification
- **File Uploads**: Receipt attachments with camera/gallery integration
- **Department Selection**: Links expenses to specific departments
- **Location**: `lib/presentation/screens/expense/create_expense_screen.dart`
- **Every write goes through `apps/api`**: receipts upload to `POST /api/expenses/attachments`
  (PDF, PNG or JPEG; photos are re-encoded as JPEG), drafts save and submit through
  `/api/expenses/draft` and `/api/expenses/submit`, and drafts are deleted with
  `DELETE /api/expenses/draft`. Expense rows and the `expenses` bucket give students no write
  access. The screens follow `features.expenses` from `GET /api/config`, which is the admin's
  `expenses_module` switch.
- **Types, switches, occasion and notices**: types come from the active rows of
  `expense_cost_types` (never account numbers); each receipt that needs one is AI picked
  (confidence 0.8 or more, active slug), needs a choice, or chosen
  (`lib/core/utils/expense_type_state.dart`), and `ReceiptTypeChip` opens the searchable picker
  with "use what I typed". One approval card at most (`approvalSwitchFor`) sets
  `submitter_is_financial_manager` or `submitter_is_controller`. The controller card also shows on
  National's Drift BISO (1000) and Operations Unit (1002), as "I'm the controller" with the general
  manager approving instead; other National departments have no card. A type that asks for it makes
  the report ask "What was the occasion, and who attended?" (sent as `occasion`, `null` when
  blank; a server 400 with `field: "occasion"` focuses the field and keeps its `expenseId`).
  Submit is blocked, with the first receipt's picker opened, while any receipt lacks a type;
  drafts are never blocked. `ReceiptNotices` shows scan issues, a possible duplicate and an
  amount that differs by more than 1 kr (both are NOK, so foreign currency is compared too), and
  never blocks submit.
- **Location**: `lib/presentation/screens/expense/widgets/` (`receipt_type_chip.dart`,
  `expense_type_picker_sheet.dart`, `approval_switch_card.dart`, `occasion_field.dart`,
  `receipt_notices.dart`), `lib/core/utils/expense_type_state.dart`,
  `lib/core/utils/expense_approval_switch.dart`, `EXPENSE_V2.md`.
- **Spec**: BISO-Sites `docs/superpowers/specs/2026-11-11-expense-ai-booking-design.md`.

#### 🔐 Smart Authentication
- **Public-First Architecture**: No auth walls on content discovery
- **OTP Email Authentication**: 6-digit code verification
- **Conditional Auth Prompts**: Clear explanations for protected features
- **Session Management**: Secure token handling with Appwrite
- **Location**: `lib/presentation/screens/auth/`, `lib/providers/auth/`

### 🏗️ ARCHITECTURAL PATTERNS ESTABLISHED

#### State Management
- **Riverpod**: All providers follow established patterns
- **Riverpod 3, no legacy API**: notifiers are `Notifier`/`AsyncNotifier` (nothing imports
  `legacy.dart`); `Override` and other test types come from `misc.dart`. Dependencies from
  providers are read in `build()`; plain test seams (clocks, a fake service) stay constructor
  parameters, as `AuthNotifier({authService, notificationService, biSignIn})` does.
- **One instance across rebuilds**: a `Notifier` keeps its instance when `build()` re-runs, and
  `ref.mounted` turns false only at the rebuild, not at the invalidation before it. A notifier
  rebuilt per student/campus/locale therefore keeps that build's data in a session object made
  in `build()` and marked dead from `ref.onDispose` (`_TopicIntentSession`, `_InboxSession`,
  `_OpenedItemsStore`, `EventRsvpNotifier._build`), so work started for one student never
  lands in the next build.
- **Loads started from `build()`** may not touch `state` synchronously, not even in a `catch`:
  `build()` returns the loading state itself, and the first awaited call goes through
  `Future.sync` so a call that throws at once is caught only after `build()` has returned.
- **Test fakes** extend `Notifier<S>` and implement the real notifier
  (`class _Auth extends Notifier<AuthState> implements AuthNotifier`), with `build()` returning
  the state; overrides are `provider.overrideWith(() => fake)`. A fake that must exist before
  a test drives it needs a `container.read(provider)` first, since nothing builds until read.
  For a hand-set value use `testValueProvider` (`test/helpers/test_value.dart`).
- **No automatic retry**: Riverpod 3 retries a failing provider and reports it as loading
  meanwhile. The app shows failures with its own retry instead, so the root `ProviderScope`
  passes `retry: noAutomaticRetry` (`lib/providers/provider_retry.dart`). Every
  `ProviderScope`/`ProviderContainer` a test creates must pass it too, or error-state tests hang.
- **Refresh vs reload**: an `AsyncNotifier` that sets `state = AsyncLoading()` reads as
  `isReloading`. When a manual refresh must read as `isRefreshing` (keep the current value on
  screen), rebuild with `ref.invalidateSelf()` and `await future`, as
  `MembershipOverviewNotifier.refresh` does.
- **Pattern**: `lib/providers/{feature}/{feature}_provider.dart`
- **Models**: Equatable-based with comprehensive copyWith methods

#### Navigation
- **Go Router**: Declarative routing with auth guards
- **Public Routes**: No authentication required for content browsing
- **Protected Routes**: Clear auth prompts for user-specific features

#### UI/UX Patterns
- **Material Design 3**: Consistent theming with BI brand colors
- **Campus Theming**: Dynamic colors based on selected campus
- **Error Handling**: Comprehensive error states with retry mechanisms
- **Loading States**: Skeleton loaders and progress indicators

### 🔄 INTEGRATION POINTS

#### Backend (Appwrite)
- **Database Collections**: user, campus, events, products, jobs, chats, expenses
- **Realtime Subscriptions**: WebSocket connections for live chat
- **File Storage**: Receipt uploads and chat attachments
- **Authentication**: Email/OTP with session management

#### External APIs
- **WordPress**: Events feed from `https://biso.no/wp-json/biso/v1/events`
- **Weather API**: Ready for integration (mock data currently used)

### 📱 TESTING STATUS
- **Build Status**: ✅ Compiles successfully with minimal warnings
- **Platform Support**: Android (minSdk 24), iOS 15.6+
- **Error Resolution**: All critical compilation errors resolved

### ✅ MAJOR UPDATES COMPLETED (Latest Session)

#### 🎯 **Profile Management System** - FULLY IMPLEMENTED
- **✅ Main Profile Screen**: Campus-themed header with avatar, user info display, quick actions
- **✅ Edit Profile Screen**: Comprehensive form with image picker, Norwegian validation, department selection
- **✅ Student ID Management**: Verification system with status tracking, benefits display
- **✅ Settings Screen**: Tabbed interface (General/Notifications/Language), dark mode, preferences persistence
- **✅ Backend Integration**: Enhanced AuthService with profile updates, SharedPreferences for settings
- **✅ Data Models**: Complete StudentIdModel and enhanced user profile structure

#### 🔧 **Navigation System** - CRITICAL FIXES IMPLEMENTED
- **✅ Safe Back Button Handling**: Fixed "GoError: There is nothing to pop" crashes across all screens
- **✅ NavigationUtils Class**: Centralized navigation logic with fallback handling
- **✅ Consistent UX**: All screens now handle back navigation gracefully
- **✅ Future-Proof Architecture**: Reusable navigation components for enhanced user flows

### 🎯 IMMEDIATE NEXT STEPS
1. **🔔 Firebase Messaging**: Implement push notifications with topic-based subscriptions
2. **🤖 AI Copilot**: Add floating assistant with chat interface and campus-specific knowledge
3. **⚡ Performance Optimization**: Image caching, list virtualization, offline support
4. **🔍 Search & Filters**: Enhanced search across events, products, and jobs
5. **📊 Analytics**: User engagement tracking and app performance metrics

### 🚨 KNOWN ISSUES & CONSIDERATIONS
- **Campus Images**: Currently using placeholder paths - replace with actual assets
- **Weather Integration**: Using mock data - implement real weather API
- **File Upload**: Avatar and attachment uploads need Appwrite Storage integration
- **Real-time Features**: Chat typing indicators and presence status
- **Accessibility**: Screen reader support and keyboard navigation improvements

### 🏆 CURRENT APP STATE
- **📱 Build Status**: ✅ Successfully builds with minimal warnings (flutter build apk --debug)
- **🔍 Code Quality**: ✅ Passes flutter analyze with only minor unused warnings
- **🎨 UI/UX**: ✅ Complete campus-centric design with dynamic theming
- **🔐 Authentication**: ✅ Full OTP flow with profile management
- **💬 Chat System**: ✅ Real-time messaging with reactions, replies, file attachments
- **💰 Expense System**: ✅ Multi-step Norwegian bank validation with receipt uploads
- **👤 Profile System**: ✅ Comprehensive user management with settings and student verification
- **🧭 Navigation**: ✅ Crash-free navigation with proper fallback handling

### 🛠️ DEVELOPMENT ENVIRONMENT
- **Flutter**: 3.47.9 (stable channel), **Dart**: 3.13 (`sdk: ^3.13.0`)
- **Android**: AGP 9.2, Gradle 9.4.1, Kotlin 2.4 (applied by the Flutter Gradle Plugin,
  `android.builtInKotlin=false`), Java 17 bytecode, JDK 21; minSdk 24, compileSdk 37
- **iOS**: Swift Package Manager for every plugin but `flutter_background_service_ios` (pulled in
  by appwrite 28), which is why the Podfile remains
- **Appwrite**: SDK 28.x targets server 2.7. Its Android Push (MQTT, boot receivers, a
  foreground service) is stripped from the merged manifest because push goes through FCM; see
  the comment in `android/app/src/main/AndroidManifest.xml` before adopting Appwrite Push.
- **CI pins**: `flutter-version` in `.github/actions/setup-flutter/action.yml` follows the local
  toolchain; it is the only place CI names a Flutter version
- **Releases** (README, "Build, CI, and Release"): every push to `main` ships to Play internal
  testing and TestFlight through `.github/workflows/release.yml`, which also bumps and commits
  `pubspec.yaml`'s version, so don't bump it by hand. iOS builds on GitHub Actions (no Xcode
  Cloud, no fastlane), signed manually with the profiles named in `ios/ExportOptions.plist`,
  which `tool/release/ios_profiles.rb` fetches, or creates when missing or unusable, through the
  App Store Connect API. After both uploads, `store-submissions.yml` readies the unsubmitted App
  Store version (build, What's New) and a Google Play production draft; submitting for review stays
  manual (README, "Submitting for review").

---

This documentation reflects the current state of the BISO Flutter app implementation. The app successfully transformed from an auth-first to a public-access, campus-centric experience that showcases BI's student life across all four Norwegian campuses.