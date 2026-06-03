# Wanderly 🗺️

A feature-rich Flutter application for discovering and sharing local places, managing favorites, and connecting with other travelers through real-time chat.

## 📱 Features

- **Interactive Maps** – Explore places in your area with a beautiful, responsive map interface
- **Place Discovery** – Browse categorized locations (Parks, Historic Sites, Food, etc.)
- **Search & Filter** – Find places by name, category, and Super User ratings
- **Favorites** – Save and manage your favorite places
- **Real-time Chat** – Connect with place owners and other users via Firebase
- **Proximity Alerts** – Get notifications when you're near saved places
- **User Profiles** – Customize your profile and track your contributions
- **Reviews & Ratings** – Share your experiences with detailed reviews
- **Chatbot Assistant** – Floating chatbot for quick assistance
- **Offline Support** – Seamless offline experience with online status indicator
- **Premium Features** – Super User ranking system for high-quality contributors
- **Authentication** – Secure sign-up and login via Firebase Auth

## 🏗️ Architecture

Wanderly follows a **feature-first, clean architecture** pattern using Riverpod for state management and code generation for type safety.

```
lib/
├── core/              # Shared utilities, theme tokens, services
├── features/          # Feature modules (auth, home, maps, chatbot, reviews, profile, etc.)
│   └── <feature>/
│       ├── data/      # Firestore repositories, Firebase/Supabase integration
│       ├── domain/    # Freezed data models (immutable, serializable)
│       └── presentation/ # Screens, widgets, Riverpod providers
├── shared/            # Cross-feature models (PlaceModel, UserModel, ReviewModel)
├── firebase/          # Firebase configuration (auto-generated)
├── app.dart           # WanderlyApp MaterialApp.router
└── main.dart          # App initialization & bootstrap
```

## 🔄 State Management

- **Riverpod** with code generation (`@riverpod` annotations)
- **Derived provider pattern** – Live Firestore streams with filtered/sorted views
- **Keep-alive streams** – Socket persistence across navigation
- **Example flow:**
  - `rawPlacesProvider` (Firestore stream) → `placesProvider` (filtered by category & search)
  - `currentUserProvider` (live user data) → `favoritePlacesProvider` (user's favorites)

## 🗺️ Navigation

- **GoRouter** for authenticated & unauthenticated routes
- **Auth Routes:** `/onboarding`, `/login`, `/signup`
- **Authenticated Root:** `/home` (bottom navigation shell)
- **Modal Sub-screens:** Pushed via `Navigator.push` (AddPlaceScreen, ChatbotScreen, ConversationScreen)
- **Auth Guard:** `RouterNotifier` bridges `authStateProvider` to GoRouter's redirect logic

## 📊 Data Models

Built with `freezed` + `json_serializable` for immutability and type safety:

- **PlaceModel / ReviewModel / ChatMessage** – Use `fromFirestore()` / `toFirestore()`
- **UserModel** – Manual JSON serialization (UID injected from document ID)
- **All models** are immutable and support JSON serialization for Firestore persistence

## 🎨 UI Highlights

- **Bottom Navigation Shell** (`MainShell`) – Four tabs (Explore, Search, Notifications, Profile)
- **Proximity Alerts** – Background service monitors location
- **Chat Notifications** – Real-time local notifications for new messages
- **Offline Banner** – Visual indicator when connectivity is lost
- **Chatbot FAB** – Floating 60dp gradient button on every tab
- **Cross-Tab Signals** – Write to `selectedPlaceProvider` to trigger Explore tab navigation

## ⭐ Premium Features

- **Super User Ranking** – Premium users earn contribution points:
  - 10 pts per place added
  - 2 pts per review posted
- **Ranking Service** – Tracks scores in `userScoresProvider` (Firestore stream)
- **Place Sorting** – High-quality content surfaces first based on Super User scores

## 🛠️ Development

### Prerequisites

- Flutter SDK (latest stable)
- Dart
- Firebase project with Firestore & Authentication enabled
- Supabase account (optional, for additional features)

### Setup

```bash
# Install dependencies
flutter pub get

# Generate code (required for @riverpod, @freezed, @JsonSerializable)
dart run build_runner build --delete-conflicting-outputs

# Watch mode during development
dart run build_runner watch --delete-conflicting-outputs
```

### Commands

```bash
# Run on device/emulator
flutter run

# Build APK
flutter build apk

# Build iOS
flutter build ios

# Lint analysis
flutter analyze
dart run custom_lint

# Run tests
flutter test
flutter test test/path/to/specific_test.dart
```

## 📦 Dependencies

- **Riverpod** – State management with code generation
- **GoRouter** – Navigation & routing
- **Freezed** – Immutable data models
- **Firebase** – Authentication, Firestore, Cloud Messaging
- **Supabase** – Real-time database (optional)
- **Google Maps** – Map integration
- **Location** – GPS & proximity services
- **json_serializable** – JSON serialization

## 🔐 Authentication

- Firebase Authentication with email/password
- OAuth support (Google, etc.)
- Auth state persistence
- Protected routes with automatic redirect to `/onboarding` for unauthenticated users

## 🌍 Firestore Schema

- `/places` – Discoverable locations with creator metadata
- `/users/{uid}` – User profiles & preferences
- `/reviews/{placeId}` – Place reviews & ratings
- `/chats/{conversationId}` – Message history & metadata
- `/userScores` – Super User contribution rankings

## 📍 Key Services

- **ProximityService** – Background location monitoring & alerts
- **ChatService** – Real-time messaging & notifications
- **PlaceRepository** – CRUD operations for places
- **UserRepository** – User profile management
- **RankingService** – Super User score tracking & updates

## 🎯 Design Patterns

- **Feature-First Architecture** – Self-contained feature modules
- **Derived Providers** – Single source of truth with computed views
- **Cross-Feature Composition** – Shared models in `/shared`
- **Repository Pattern** – Firestore abstraction layer
- **Provider Refresh** – Cache invalidation & manual refreshes
- **Modal Navigation** – Material page routes for sub-screens

## 📝 Categories

Default place categories defined in `category_filter_provider.dart`:
- All
- Parks
- Historic
- Food

Categories are easily extensible by updating the constant.

## 🚀 Deployment

### iOS
```bash
flutter build ios --release
# Use Xcode to upload to App Store
```

### Android
```bash
flutter build apk --release
flutter build appbundle --release
# Upload to Google Play Console
```

## 📄 License

This project is provided as-is for educational and commercial purposes.

---

**Happy exploring! 🧭**
