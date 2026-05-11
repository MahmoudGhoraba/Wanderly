# Wanderly Flutter Project Documentation

## Team Information

- **Team Name:** Wanderly
- **Team ID:** 12

### Team Members

- Amr Khaled Hussein — 13002176
- Mahmoud Ghoraba — 13006543
- Abdullah Mahmoud — 13007442
- Hamza Ahmed — 13007020
- Amr Mostafa — 13001312

---

# Wanderly — Mobile Application Documentation

## Overview

Wanderly is a Flutter-based tourism and discovery application that helps users explore nearby places, discover hidden gems, contribute content, interact with communities, and receive AI-powered personalized recommendations.

The application uses:

- Flutter
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Google Maps Flutter
- Geolocator
- Gemini API
- Cloud Functions

---

# Module 1 — User Management

## Description

Handles user authentication, profile data, and user preferences using Firebase Authentication and Firestore.

---

## Functional Requirements

### FR1 — Register/Login

Users can register with:

- Email and password
- Google Sign-In

Features include:

- Input validation
- Inline error handling
- Weak password detection
- Duplicate email handling

### FR2 — Store User Data

User profile data is stored in Firestore under:

```text
/users/{uid}
```

Stored data includes:

- Name
- Email
- Profile photo
- Preferred categories
- Budget range

### FR3 — Edit Profile & Preferences

Users can update:

- Display name
- Profile image
- Categories
- Budget preferences

### FR4 — Session Management

Firebase Authentication persists login sessions locally until logout.

---

## Non-Functional Requirements

### NFR1 — Security

- Firebase Authentication token-based sessions
- Firestore security rules

### NFR2 — Performance

- Login response within 2 seconds

### NFR3 — Privacy

- User preferences remain private
- Data protected by Firestore rules

---

## Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant App
    participant FirebaseAuth
    participant Firestore

    User->>App: Register/Login Request
    App->>FirebaseAuth: Send Credentials
    FirebaseAuth-->>App: Auth Token + UID

    App->>Firestore: Query /users/{uid}

    alt User Exists
        Firestore-->>App: Return User Profile
    else New User
        App->>Firestore: Create User Profile
        Firestore-->>App: Profile Created
    end

    App-->>User: Load User Data
    FirebaseAuth-->>App: Persist Session Locally
```

---

## User Stories

1. As a user, I want to create an account so that I can save my preferences and contributions.
2. As a user, I want to log in with Google so that I can skip filling out registration forms.
3. As a user, I want to edit my categories and budget preferences so recommendations improve over time.

---

# Module 2 — Place Discovery & Map

## Description

Allows users to explore nearby places on an interactive map and view complete place details.

---

## Functional Requirements

### FR1 — Nearby Places Feed

Fetch nearby places within a 2 km radius ordered by distance.

### FR2 — Interactive Map View

Render markers using Google Maps Flutter.

Marker tap displays:

- Place name
- Photo
- Category

### FR3 — Location Detection

Uses:

- Foreground location permission
- Geolocator package
- Geohash indexing

Nearby places are queried using adjacent geohash prefixes.

### FR4 — Place Detail Screen

Displays:

- Photos
- Descriptions
- Local tips
- Recommended dishes
- Reviews

---

## Non-Functional Requirements

### NFR1 — Accuracy

GPS minimum accuracy of 20 meters.

### NFR2 — Performance

Markers should render within 1.5 seconds.

### NFR3 — Responsiveness

Location updates occur only on significant movement.

---

## Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant App
    participant Geolocator
    participant Firestore
    participant GoogleMaps

    User->>App: Open Map Screen
    App->>Geolocator: Request Current Location
    Geolocator-->>App: GPS Coordinates

    App->>Firestore: Query Nearby Places
    Firestore-->>App: Return Places

    App->>GoogleMaps: Render Markers

    User->>App: Tap Marker
    App->>Firestore: Fetch Place Details
    Firestore-->>App: Return Details

    App-->>User: Show Bottom Sheet + Details
```

---

## User Stories

1. As a tourist, I want to explore nearby places on a map.
2. As a user, I want to tap markers and view photos and tips.
3. As a user, I want detailed place information including reviews and dishes.

---

# Module 3 — Search & Filtering

## Description

Provides search, filtering, sorting, and AI-powered recommendations.

---

## Functional Requirements

### FR1 — Keyword Search

Search places by:

- Name
- Description
- Tags

### FR2 — Category Filter

Categories include:

- Restaurants
- Hidden Gems
- Cafés
- Cultural Sites
- Outdoor
- Nightlife

### FR3 — Preference-Based Filter

Filters:

- Budget
- Rating
- Distance

### FR4 — Sort Options

Sort by:

- Nearest
- Highest Rated
- Most Popular
- Super User Priority

### FR5 — AI-Powered Suggestions

Gemini API provides personalized recommendations.

---

## Non-Functional Requirements

### NFR1 — Speed

Search results appear within 1 second using a 300ms debounce.

### NFR2 — Accuracy

Filters strictly match selected criteria.

### NFR3 — Scalability

Firestore compound indexes optimize queries.

---

## Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant App
    participant Firestore
    participant GeminiAPI

    User->>App: Open Search Screen
    App->>Firestore: Fetch Preferences
    Firestore-->>App: User Preferences

    App->>GeminiAPI: Request Recommendations
    GeminiAPI-->>App: Suggested Places

    User->>App: Enter Query / Filters
    App->>App: Apply 300ms Debounce

    App->>Firestore: Query Places
    Firestore-->>App: Filtered Results

    App->>App: Sort Results
    App-->>User: Display Results
```

---

## User Stories

1. As a user, I want to search places by name.
2. As a user, I want to filter places by category and budget.
3. As a tourist, I want trusted recommendations from super users.
4. As a user, I want AI-powered recommendations automatically.

---

# Module 4 — Content Contribution

## Description

Allows users to contribute places, media, descriptions, and tips.

---

## Functional Requirements

### FR1 — Add Place

Users can add new places.

### FR2 — Upload Media

Upload images and videos.

### FR3 — Add Content

Users can write:

- Descriptions
- Tips
- Recommended dishes

---

## Non-Functional Requirements

### NFR1 — Upload Speed

Efficient media uploads.

### NFR2 — Optimization

Automatic media compression.

### NFR3 — Reliability

Secure Firebase storage.

---

## Workflow Diagram

```mermaid
flowchart TD
    A[User Opens Add Place Form] --> B[Enter Place Details]
    B --> C[Upload Media]
    C --> D[Firebase Storage]
    D --> E[Cloud Function Compresses Media]
    E --> F[Optimized Media Stored]
    F --> G[Submit Descriptions and Tips]
    G --> H[Store Final Content]
    H --> I[Success Confirmation]
```

---

## User Stories

1. As a user, I want to add places to share experiences.
2. As a user, I want to upload media so others can preview the place.

---

# Module 5 — Reviews & Interaction

## Description

Handles reviews, saved places, and reminders.

---

## Functional Requirements

### FR1 — Add Review

Users can write reviews.

### FR2 — Edit/Delete Review

Users can modify or delete reviews.

### FR3 — Save Places

Users can pin favorite places.

### FR4 — Reminders

Users can create location-based reminders.

---

## Non-Functional Requirements

### NFR1 — Consistency

Reliable synchronization.

### NFR2 — Speed

Fast updates.

### NFR3 — Reliability

Preserve user-generated data.

---

## User Stories

1. As a user, I want to write reviews.
2. As a user, I want to edit or delete reviews.
3. As a user, I want to save places for later.

---

# Module 6 — Chat Module

## Description

Provides real-time messaging between users.

---

## Functional Requirements

### FR1 — Messaging

Send and receive messages.

### FR2 — Privacy Controls

Users can control who can message them.

---

## Non-Functional Requirements

### NFR1 — Real-Time

Instant message delivery.

### NFR2 — Latency

Low communication delay.

### NFR3 — Security

Secure communication channels.

---

## User Stories

1. As a user, I want to chat with post owners.
2. As a user, I want to control messaging permissions.

---

# Module 7 — Notifications & Background Services

## Description

Handles push notifications and location-triggered alerts.

---

## Functional Requirements

### FR1 — Push Notifications

Deliver notifications.

### FR2 — Location Trigger

Notify users near relevant places.

---

## Non-Functional Requirements

### NFR1 — Efficiency

Optimized background processing.

### NFR2 — Battery Usage

Low power consumption.

### NFR3 — Reliability

Consistent notification delivery.

---

## Sequence Diagram

```mermaid
sequenceDiagram
    participant App
    participant LocationService
    participant Backend
    participant NotificationService
    actor User

    App->>LocationService: Track Location
    LocationService-->>App: GPS Updates

    App->>Backend: Send Coordinates
    Backend->>Backend: Check Nearby Triggers

    alt User Near Place
        Backend->>NotificationService: Trigger Notification
        NotificationService-->>User: Push Notification
    else No Nearby Place
        Backend-->>App: No Action
    end
```

---

## User Stories

1. As a user, I want notifications near recommended places.

---

# Module 8 — Super User & Monetization

## Description

Handles rankings, feature limits, and premium upgrades.

---

## Functional Requirements

### FR1 — Ranking

Rank users by activity.

### FR2 — Prioritization

Show top users' posts first.

### FR3 — Limits

Restrict feature usage.

### FR4 — Payment

Require upgrades after free-tier limits.

---

## Non-Functional Requirements

### NFR1 — Fairness

Balanced ranking logic.

### NFR2 — Scalability

Support many users.

### NFR3 — Security

Secure payment handling.

---

## Workflow Diagram

```mermaid
flowchart TD
    A[User Uses Feature] --> B[Backend Checks Limits]

    B --> C{Within Free Limit?}

    C -->|Yes| D[Allow Access]

    C -->|No| E[Block Feature]
    E --> F[Show Upgrade Prompt]
    F --> G[Payment Gateway]
    G --> H[Payment Success]
    H --> I[Upgrade Account]
    I --> J[Unlock Premium Features]
```

---

## User Stories

1. As a user, I want top contributors highlighted.
2. As a user, I want free access before upgrading.

---

# Module 9 — System Reliability

## Description

Ensures stability, validation, offline support, and graceful recovery.

---

## Functional Requirements

### FR1 — Error Handling

Handle connection issues.

### FR2 — Validation

Prevent invalid inputs.

### FR3 — Offline Mode

Provide cached data.

---

## Non-Functional Requirements

### NFR1 — Reliability

Stable performance.

### NFR2 — Fault Tolerance

Graceful error handling.

### NFR3 — Recovery

Fast system recovery.

---

## Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant App
    participant Backend
    participant Cache

    User->>App: Request Data

    alt Internet Available
        App->>Backend: Fetch Live Data
        Backend-->>App: Response
        App->>Cache: Store Response
        App-->>User: Display Live Data
    else No Internet
        App->>Cache: Retrieve Cached Data

        alt Cache Exists
            Cache-->>App: Cached Data
            App-->>User: Display Cached Data
        else No Cache
            App-->>User: Show Error Message
        end
    end
```

---

## User Stories

1. As a user, I want the app to work with poor internet.
2. As a user, I want clear error messages.

---

# Module 10 — Chatbot Module

## Description

AI assistant that provides personalized recommendations using user preferences and app data.

---

## Functional Requirements

### FR1 — Open Chatbot Screen

Accessible through navigation or floating button.

### FR2 — Natural Language Query

Users can type free-text questions.

### FR3 — Retrieve User Context

System loads:

- Preferences
- Profile data
- Optional location

### FR4 — Retrieve Candidate Places

Relevant places fetched from Firebase.

### FR5 — Build AI Prompt

System structures:

- User query
- User preferences
- Candidate places

### FR6 — Call AI API

Prompt sent to external AI service.

### FR7 — Display AI Reply

Responses shown in chat bubbles.

### FR8 — Suggest Places

Recommendations embedded in replies.

### FR9 — API Failure Handling

Fallback error handling.

---

## Non-Functional Requirements

### NFR1 — Graceful Loading

Typing/loading indicators.

### NFR2 — Error Handling

Network failures handled cleanly.

### NFR3 — Context Relevance

Only relevant app data sent.

### NFR4 — Clean Mobile UI

Native chat experience.

---

## AI Flow Diagram

```mermaid
flowchart TD
    A[User Query] --> B[Fetch User Preferences]
    B --> C[Fetch Nearby Places]
    C --> D[Build Structured Prompt]
    D --> E[Call AI API]

    E --> F{API Success?}

    F -->|Yes| G[Return Recommendations]
    F -->|No| H[Show Fallback Error Message]
```

---

## User Stories

1. As a tourist, I want chatbot recommendations for local places.
2. As a user, I want responses personalized to my preferences.
3. As a tourist, I want recommendations from real app content.
4. As a user, I want clear feedback during API issues.

---

# Out-of-Scope Feature 1 — Multi-Language Translation

## Description

Automatic translation for reviews and place descriptions.

---

## Functional Requirements

### FR1 — Detect Language

Detect or allow selection of preferred language.

### FR2 — Translate Reviews

Translate reviews dynamically.

### FR3 — Translate Descriptions

Translate descriptions and tips.

### FR4 — Toggle Translation

Switch between original and translated text.

---

## Workflow Diagram

```mermaid
flowchart TD
    A[User Opens Review] --> B{Translation Cached?}

    B -->|Yes| C[Load Cached Translation]

    B -->|No| D[Call Translation API]
    D --> E[Receive Translation]
    E --> F[Store Translation in Cache]
    F --> G[Display Translated Content]

    D --> H{API Failure?}
    H -->|Yes| I[Show Original Text + Error Message]
```

---

## User Stories

1. As a tourist, I want reviews translated into my language.
2. As a user, I want translated descriptions for foreign places.
3. As a user, I want to toggle translation visibility.

---

# Out-of-Scope Feature 2 — Leaderboard & Contribution Ranking

## Description

Ranks users based on contribution activity.

---

## Functional Requirements

### FR1 — Track Contributions

Track:

- Posts
- Reviews
- Interactions

### FR2 — Rank Users

Compute contribution scores.

### FR3 — Display Leaderboard

Show top contributors.

### FR4 — Highlight Top Posts

Prioritize quality content.

### FR5 — Assign Badges

Award contribution badges.

---

## Workflow Diagram

```mermaid
flowchart TD
    A[User Performs Action] --> B[Update Firestore Activity]
    B --> C[Ranking Engine Recalculates Score]
    C --> D[Fetch Latest Statistics]
    D --> E[Generate Updated Rankings]
    E --> F[Store Leaderboard]
    F --> G[Refresh User Interface]

    G --> H{Viewing Feed?}
    H -->|Yes| I[Load Top Ranked Posts]
```

---

## User Stories

1. As a user, I want to see trusted contributors.
2. As a user, I want recognition for my contributions.
3. As a user, I want high-quality posts prioritized.

---

# Suggested Flutter Architecture

## Recommended Structure

```text
lib/
│
├── core/
│   ├── constants/
│   ├── services/
│   ├── theme/
│   ├── utils/
│   └── widgets/
│
├── features/
│   ├── auth/
│   ├── home/
│   ├── maps/
│   ├── search/
│   ├── chatbot/
│   ├── reviews/
│   ├── chat/
│   ├── notifications/
│   ├── profile/
│   └── monetization/
│
├── shared/
│   ├── models/
│   ├── providers/
│   └── repositories/
│
├── firebase/
│
├── app.dart
└── main.dart
```

---

# Recommended Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter |
| Authentication | Firebase Auth |
| Database | Cloud Firestore |
| Storage | Firebase Storage |
| Maps | Google Maps Flutter |
| Location | Geolocator |
| AI | Gemini API |
| Backend Logic | Firebase Cloud Functions |
| Notifications | Firebase Cloud Messaging |

---

# Conclusion

Wanderly combines location-based exploration, social interaction, AI-powered recommendations, and community contributions into a unified Flutter application. The system is designed with scalability, performance, security, and extensibility in mind using Firebase and modern mobile development practices.

