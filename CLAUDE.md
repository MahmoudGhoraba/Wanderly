# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Run on device/emulator
flutter run

# Build
flutter build apk
flutter build ios

# Lint (Flutter + Dart)
flutter analyze

# Riverpod-specific lint rules
dart run custom_lint

# Tests
flutter test
flutter test test/path/to/specific_test.dart

# Code generation — run after any change to a @riverpod, @freezed, or @JsonSerializable annotation
dart run build_runner build --delete-conflicting-outputs

# Watch mode during active model/provider development
dart run build_runner watch --delete-conflicting-outputs
```

## Architecture

Feature-first folder structure under `lib/`:

```
lib/
├── core/           # Theme tokens, services, utilities
├── features/       # One folder per feature (auth, home, maps, chatbot, reviews, profile, monetization, notifications, chat)
│   └── <feature>/
│       ├── data/        # Firestore repos, Firebase/Supabase calls
│       ├── domain/      # Freezed models
│       └── presentation/ # Screens, widgets, Riverpod providers/notifiers
├── shared/         # Cross-feature models (PlaceModel, UserModel, ReviewModel) + reusable widgets
├── firebase/       # firebase_options.dart (FlutterFire CLI — do not hand-edit)
├── app.dart        # WanderlyApp — MaterialApp.router watching appRouterProvider
└── main.dart       # Firebase + Supabase + Firestore persistence init, ProviderScope, runApp
```

**Stub folders:** `features/search/` is `.gitkeep` only — `SearchScreen` lives in `features/maps/presentation/screens/`.

### Bottom navigation shell

`MainShell` (`features/home/presentation/main_shell.dart`) drives four tabs via `IndexedStack` and owns three background concerns:

1. **Proximity alerts** — starts `ProximityService` after location permission is granted
2. **Chat notifications** — `ref.listen(chatListProvider)` via `_handleChatUpdate`; fires a local notification when `lastSenderId != currentUid` and `lastMessageAt` is newer than the snapshot taken on first emission
3. **Offline banner** — `_OfflineBanner` driven by `isOfflineProvider`; slides in when connectivity is lost

**Chatbot** is a floating 60dp gradient FAB (`_ChatbotBall`) on every tab — not a tab itself. It pushes `ChatbotScreen` via `Navigator.push`.

**Cross-tab signal (Search → Explore):** write a `PlaceModel` to `selectedPlaceProvider` and set `currentTabProvider` to `0`. `ExploreScreen` listens, animates the camera, opens the details sheet, then resets `selectedPlaceProvider` to `null`.

### State management

Riverpod with code generation. Use `@riverpod` / `@Riverpod(keepAlive: true)` annotations everywhere; run `build_runner` after changes.

**Derived provider pattern:** Keep Firestore stream providers `keepAlive: true` so the socket survives navigation. Derive filtered/sorted views from them without reopening the socket. Reference:
- `rawPlacesProvider` (keepAlive, Firestore stream) → `placesProvider` (filters by category, search query, and Super User score)
- Both `ExploreScreen` and `SearchScreen` consume `placesProvider` from the same live cache

**Cross-feature composition:** `favoritePlacesProvider` derives from both `rawPlacesProvider` (maps) and `currentUserProvider` (profile). `currentUserProvider` is a `keepAlive` Firestore stream of `/users/{uid}`.

**Ranking:** `userScoresProvider` (`features/profile/data/user_repository.dart`) streams `Map<uid, contributionScore>` — **premium users only**; non-premium UIDs default to 0. `placesProvider` sorts by this map descending so Super User content surfaces first. `RankingService` awards 10 pts per place, 2 pts per review via `FieldValue.increment`.

**Place categories:** Single source of truth — `const kCategories = ['All', 'Parks', 'Historic', 'Food']` in `category_filter_provider.dart:7`.

### Navigation

Routes declared in `lib/core/navigation/app_router.dart`. Auth routes: `/onboarding`, `/login`, `/signup`. Authenticated root: `/home`. `RouterNotifier` bridges `authStateProvider` to GoRouter's `refreshListenable` for the auth redirect guard.

**Modal sub-screens** (`AddPlaceScreen`, `ChatbotScreen`, `ConversationScreen`) are pushed via `Navigator.push(MaterialPageRoute(...))` — not go_router. Use this pattern for screens that are logically sub-pages of a tab.

### Data models

`freezed` + `json_serializable`. Two serialization patterns — do not mix within a model:

- **`PlaceModel` / `ReviewModel` / `ChatMessage` / `ChatMeta`** — `fromFirestore(DocumentSnapshot)` + `toFirestore()`. Repositories always call the Firestore variants.
- **`UserModel`** — no `fromFirestore`. `UserRepository` reads via `UserModel.fromJson({'uid': uid, ...?doc.data()})` (UID injected manually — it lives in the document ID, not the body). Do not add `fromFirestore` to `UserModel` without updating `UserRepository`.

`PlaceModel.creatorUid` is set at `AddPlaceScreen` submission time and drives both the "Message Owner" button visibility and the Super User score sort.

### Shared widgets

All reusable widgets live in `lib/shared/widgets/`. Always prefer these over raw Material widgets:

| Widget | Purpose |
|---|---|
| `WanderlyButton` | `.primary` / `.secondary` / `.ghost` variants; `isLoading`, `leadingIcon`, `width` props |
| `WanderlyInput` | Themed `TextFormField` wrapper |
| `WanderlyErrorWidget` | Full-screen error state — tonal icon + message + Retry button wired to `ref.invalidate()` |
| `WanderlyEmptyState` | Full-screen empty list state — icon + title + subtitle |
| `PlaceListShimmer` / `ChatListShimmer` | Shimmer skeleton loaders; replace `CircularProgressIndicator` in list screens |

`WanderlyShimmer` is the base shimmer wrapper using `shimmer: ^3.0.0`. Base color = `surfaceContainerHigh`, highlight = `surfaceContainerLowest`.

### Auth state vs auth actions

`authStateProvider` (`Stream<User?>`) is the single source of truth for login status — the router guard reads it. `AuthNotifier` is mutation-only; never read its `.state` to check auth.

`UserRepository.ensureUserExists` bootstraps `/users/{uid}` on first sign-in (no-op if the doc already exists). Every new sign-in/sign-up flow must call it.

**Premium gates:** `isPremium` controls (1) 3-place upload cap for free users — `AddPlaceScreen` counts `creatorUid == uid` against `rawPlacesProvider`; (2) Super User badge (`isPremium && contributionScore > 50`); (3) sort boost — only premium UIDs appear in `userScoresProvider`.

### User-to-user chat

**Firestore schema:**
- `/chats/{chatId}` — `participantIds`, `lastMessage`, `lastMessageAt`, `lastSenderId`, `placeId?`, `placeName?`
- `/chats/{chatId}/messages` — `text`, `senderId`, `timestamp`

`chatId` is deterministic: `[uid1, uid2].sort().join('_')`.

`lastSenderId` is written by `ChatRepository.sendMessage` alongside `lastMessage`. `MainShell._handleChatUpdate` reads it to decide whether to fire a chat notification — avoiding self-notifications when you are the sender.

**`watchChats`** queries `participantIds` (array-contains) and sorts client-side by `lastMessageAt` descending — no composite Firestore index required.

**Chat entry points:** `PlaceDetailsSheet` ("Message Owner" button) and the message icon on each `_ResultTile` in `SearchScreen`. Both call `ChatRepository.getOrCreateChat` then push `ConversationScreen`.

### Notifications

`NotificationService` (`core/services/notification_service.dart`) is a singleton initialized in `main.dart`. Two notification channels:

| Channel ID | Purpose | Method |
|---|---|---|
| `proximity_alerts` | User near a ≥4.5-rated place | `showProximityAlert(placeId, placeName)` |
| `chat_messages` | Incoming chat message | `showChatNotification(chatId, title, body)` |

Notification tap payload: plain `placeId` for proximity; `chat:<chatId>` prefix for chat (routing not yet wired — payload available for future use).

`ProximityService` deduplicates alerts per session via `_notifiedIds`. `MainShell._initProximity()` starts it after location permission is confirmed (so `ExploreScreen`'s initial permission request fires first).

### Connectivity & offline

`core/services/connectivity_service.dart` — two providers:
- `connectivityProvider` — `StreamProvider<bool>` (true = online) via `connectivity_plus`
- `isOfflineProvider` — synchronous `bool` derived from it; read this in widgets

Firestore offline persistence is enabled in `main.dart` (`persistenceEnabled: true`, `CACHE_SIZE_UNLIMITED`). Screens show cached Firestore data through the normal Riverpod providers when offline — no extra code needed.

### Repository pattern

Repositories accept optional injected Firebase instances (e.g. `AuthRepository({FirebaseAuth? firebaseAuth})`), defaulting to singletons. Preserve this so repositories remain testable without a live Firebase connection.

### Backend

| Concern | Technology |
|---|---|
| Auth | Firebase Auth — email/password + Google Sign-In |
| Database | Cloud Firestore — `/users/{uid}`, `/places`, `/places/{id}/reviews`, `/chats/{id}/messages` |
| Image storage | Supabase Storage (bucket `place-images`) via `SupabaseStorageService` — active upload path. `StorageService` (Firebase Storage) exists but is unused. |
| AI | Gemini Flash (`google_generative_ai`) — chatbot + system prompt includes user preferences and all Firestore places as context |
| Maps | `google_maps_flutter` + `geolocator`; Cairo fallback camera (30.0444, 31.2357, zoom 13) |
| Push | Firebase Cloud Messaging + `flutter_local_notifications` |
| Offline | `connectivity_plus` for banner; Firestore persistence for data |
| Secrets | `flutter_dotenv` — `.env` loaded in `main()`. `GEMINI_API_KEY` required. `.env` is a declared Flutter asset; never commit it. |

## Design System — Stitch "Serene Interface"

All visual tokens in `lib/core/theme/stitch_theme.dart`. Never hardcode colors, spacing, or radii.

- `WanderlyColors` — tonal lavender palette; primary `#575B8C`, surface `#FBF8FE`
- `WanderlySpacing` — 4dp scale: `xs(4)` → `huge(48)`
- `WanderlyRadius` — `xs(8)` minimum everywhere → `full(100)` pill; `BorderRadius` helpers on each constant
- `StitchTheme.light` — full `ThemeData` applied at app root

**Hard rules:**
- No 1px borders — use tonal background shifts (`surfaceContainerLow` → `surfaceContainerHigh`) for separation
- Ghost border fallback: `outlineVariant.withAlpha(38)`
- Shadows: tinted with `onSurface (#32323B)`, never pure black
- Chat bubbles: sent = `cs.primary` (dark purple); received = `cs.surfaceContainerLowest` (white) + `outlineVariant.withAlpha(60)` border
- Typography: Manrope for display/headline/title; Inter for body/label

## Dev utilities

`lib/core/utils/firestore_seeder.dart` — `FirestoreSeeder.seedCairoPlaces()` seeds 12 Cairo landmarks. Called every app startup from `main.dart`; idempotent (skips existing names). Remove or gate behind a flag before production.

## Assets

Declared in `pubspec.yaml` — `assets/images/` and `assets/icons/` only. App is portrait-only (locked in `main.dart`).

## Code generation

Three generators produce `.g.dart` / `.freezed.dart` files — always commit generated files alongside model changes:
- `riverpod_generator` → provider boilerplate
- `freezed` → immutable models + `copyWith`
- `json_serializable` → `fromJson` / `toJson`
