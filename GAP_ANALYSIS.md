# Wanderly — Requirements Gap Analysis

Comparison of `wanderly_flutter_md_conversion.md` functional requirements against the current Flutter implementation.

---

## ✅ Fully Implemented

| Module | FR | Notes |
|---|---|---|
| 1 — Auth | FR1 | Email + Google Sign-In, input validation, inline errors, duplicate/weak-password handling |
| 1 — Auth | FR2 | Firestore `/users/{uid}` with name, email, photo, preferredCategories, budgetRange |
| 1 — Auth | FR4 | Firebase Auth session persists locally until sign-out |
| 2 — Map | FR2 | Google Maps markers, tap opens `PlaceDetailsSheet` with name, photo, category |
| 2 — Map | FR3 | Foreground location permission + Geolocator; Cairo fallback camera |
| 4 — Content | FR1 | `AddPlaceScreen` with form validation and free-tier limit guard |
| 4 — Content | FR2 | Image picker → Supabase Storage upload → public URL stored in Firestore |
| 5 — Reviews | FR1 | Add review (star rating + comment) inline in `PlaceDetailsSheet` |
| 5 — Reviews | FR3 | Favorite / unfavorite places; saved list shown on `ProfileScreen` |
| 6 — Chat | FR1 | Real-time 1-on-1 messaging via Firestore `/chats/{chatId}/messages` |
| 7 — Notifications | FR1 | Firebase Cloud Messaging + `flutter_local_notifications` |
| 7 — Notifications | FR2 | `ProximityService` fires local notification within 2 km of places rated ≥ 4.5 |
| 8 — Monetization | FR1 | `RankingService`: +10 pts per place added, +2 pts per review |
| 8 — Monetization | FR2 | Premium users sorted first in Search and Explore results |
| 8 — Monetization | FR3 | Free accounts capped at 3 place uploads |
| 8 — Monetization | FR4 | `PremiumUpgradeScreen` simulates payment and sets `isPremium = true` |
| 9 — Reliability | FR1 | `WanderlyErrorWidget` with Retry button wired to `ref.invalidate()` |
| 9 — Reliability | FR2 | Form validation on auth screens and `AddPlaceScreen` |
| 9 — Reliability | FR3 | Firestore offline persistence (`persistenceEnabled: true`, unlimited cache) + offline banner |
| 10 — Chatbot | FR1 | Floating chatbot ball visible on all tabs in `MainShell` |
| 10 — Chatbot | FR2 | Free-text natural language input |
| 10 — Chatbot | FR3 | User budget + preferred categories injected into Gemini system prompt |
| 10 — Chatbot | FR4 | All Firestore places passed as candidate context to `AiService` |
| 10 — Chatbot | FR5 | Structured system prompt built in `AiService._systemPrompt` |
| 10 — Chatbot | FR6 | Gemini Flash called via `google_generative_ai` SDK |
| 10 — Chatbot | FR7 | Responses rendered as chat bubbles in `ChatbotScreen` |
| 10 — Chatbot | FR8 | Place names bold-wrapped so the UI can render tappable links |
| 10 — Chatbot | FR9 | Error caught in `chatbot_provider.dart`; fallback message shown to user |

---

## ❌ Missing — Not implemented

### Module 1 FR3 — Edit Profile & Preferences

`UserModel` stores `displayName`, `photoUrl`, `preferredCategories`, and `budgetRange` in Firestore, but **there is no screen or form to edit them**. `ProfileScreen` is entirely read-only.

**Impact:** The chatbot's personalised system prompt always reads empty categories and budget because users have no way to set them after sign-up.

---

### Module 3 FR3 — Preference-Based Filters

`SearchScreen` has no budget, rating, or distance **filter** controls. Only a passive distance *sort* (nearest-first when location is available) is present. Budget and rating filters are completely absent.

---

### Module 5 FR2 — Edit / Delete Review

`ReviewRepository` only exposes `addReview`. No `updateReview` or `deleteReview` method exists, and `PlaceDetailsSheet` has no edit or delete action on already-submitted reviews.

---

### Module 5 FR4 — Location-Based Reminders

`ProximityService` auto-fires a notification when the user walks within 2 km of a high-rated place, but users cannot **create, name, or manage** their own location reminders. The spec requires user-configurable reminders.

---

### Module 6 FR2 — Chat Privacy Controls

Any authenticated user can message any place owner. There is no block list, no "allow messages from" toggle, and no way to restrict or decline incoming conversations.

---

## ⚠️ Partial — Implemented but incomplete vs. spec

| Module | FR | What is there | What is missing |
|---|---|---|---|
| 2 | FR1 | All Firestore places displayed on map | No 2 km radius filter; geohash indexing not implemented — every place document is loaded |
| 2 | FR3 | Geolocator foreground permission | Geohash indexing and adjacent-prefix proximity queries not implemented |
| 3 | FR1 | Name search with 300 ms debounce | Description and tags are not searched |
| 3 | FR2 | Filter chips: All / Parks / Historic / Food | Spec lists: Restaurants, Hidden Gems, Cafés, Cultural Sites, Outdoor, Nightlife |
| 3 | FR4 | Sort: Nearest first + Super User score priority | No explicit "Highest Rated" or "Most Popular" sort options |
| 4 | FR3 | Description field in `AddPlaceScreen` | No "tips" or "recommended dishes" fields in `PlaceModel` or the add-place form |

---

## Priority Order for What to Build Next

Ranked by presentation impact:

1. **Edit Profile screen** (Module 1 FR3) — `preferredCategories` and `budgetRange` feed the AI chatbot's personalisation; without editable preferences those fields are always blank for every user.
2. **Edit / Delete Review** (Module 5 FR2) — one `deleteReview` method in `ReviewRepository` plus a swipe-to-delete gesture on `_ReviewTile`.
3. **Rating + Budget filters in Search** (Module 3 FR3) — a filter bottom sheet with budget range chips and a minimum-rating slider.
4. **Tips / Recommended dishes fields** (Module 4 FR3) — add two optional text fields to `PlaceModel`, `AddPlaceScreen`, and `PlaceDetailsSheet`.

The remaining gaps (reminders, privacy controls, geohash radius, expanded categories) are deeper architectural changes or were implied simplifications chosen during development.

---

## Out-of-Scope Features (confirmed not required)

| Feature | Status |
|---|---|
| Multi-Language Translation | Marked out-of-scope in spec — not implemented |
| Leaderboard UI | Marked out-of-scope in spec — ranking *logic* is implemented (`RankingService`, `userScoresProvider`, Super User badge) but a dedicated leaderboard screen is not |
