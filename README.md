# FitPro - Modern Fitness Application

A production-ready, scalable Flutter fitness application with clean architecture, comprehensive workout tracking, nutrition monitoring, progress analytics, and gamification features.

## Features

### Authentication
- Email/password login & registration
- Google Sign-In integration
- Forgot password with email reset
- Remember me functionality
- Onboarding flow for new users

### Home Dashboard
- Personalized greeting with daily motivational quotes
- Calorie summary (consumed vs burned)
- Water intake tracker
- Step counter (mock integration)
- BMI calculator
- Weekly activity chart
- Quick start workout

### Workout Module
- 5 categories: Strength, Cardio, HIIT, Yoga, Stretching
- Search and filter workouts by category/difficulty
- Exercise details with video player support
- Active workout session with timer
- Pause/resume/skip controls
- Auto-next exercise with rest timer
- Workout history & streak tracking
- Custom workout builder
- Favorite workouts
- Offline caching

### Nutrition Module
- Daily calorie & macro tracking
- Meal logging (Breakfast/Lunch/Dinner/Snacks)
- Food search with nutritional info
- Custom meal entry
- Macro pie chart (Protein/Carbs/Fat)
- Water intake tracking
- Weekly nutrition history

### Progress Module
- Weight tracking with line charts
- Body measurements tracking
- Before/After photo comparison
- Workout completion statistics
- Achievement badges & gamification
- Streak tracking SystemUI

### Profile Module
- View and edit profile
- Dark/Light theme toggle
- Notification settings
- Privacy & Terms pages
- Account deletion
- Logout

### Advanced Features
- AI workout recommendation (rule-based)
- Smart rest timer
- Gamification system with badges
- Leaderboard (mock)
- Premium workout locking
- Offline mode support
- Push notification integration

## Architecture

```
lib/
├── main.dart                    # App entry point
├── app.dart                     # Root MaterialApp widget
├── core/
│   ├── constants/               # App, color, API constants
│   ├── errors/                  # Custom exceptions & failures
│   ├── theme/                   # Light & dark Material 3 themes
│   ├── utils/                   # Extensions, validators, helpers
│   └── widgets/                 # Reusable widgets (buttons, fields, loaders)
├── models/                      # Data models (User, Workout, Food, etc.)
├── services/
│   ├── firebase/                # Firebase Auth, Firestore, Storage
│   ├── local/                   # Hive cache, SharedPreferences
│   └── mock/                    # Mock data service for demo mode
├── repositories/                # Repository layer bridging services
├── providers/                   # Riverpod providers & state management
├── routing/                     # GoRouter configuration & route names
├── shell/                       # Bottom navigation shell
└── features/
    ├── auth/                    # Splash, onboarding, login, register
    ├── home/                    # Dashboard, charts, trackers
    ├── workout/                 # Workout list, detail, session, builder
    ├── nutrition/               # Meal tracking, food search, macros
    ├── progress/                # Weight chart, achievements, photos
    ├── profile/                 # Profile, settings, edit
    └── notifications/           # Notification list
```

## Tech Stack

| Category | Technology |
|----------|-----------|
| Framework | Flutter 3.x (latest stable) |
| State Management | Riverpod |
| Navigation | GoRouter |
| Backend | Firebase (Auth, Firestore, Storage, Messaging) |
| Local Storage | Hive + SharedPreferences |
| Charts | fl_chart |
| Theming | Material 3 with Google Fonts (Poppins) |
| Image | cached_network_image, image_picker |
| Video | video_player + chewie |
| Animations | flutter_animate |
| Testing | flutter_test, mockito |

## Getting Started

### Prerequisites

- Flutter SDK >= 3.7.0
- Dart SDK >= 3.7.0
- Android Studio / VS Code
- Firebase CLI (optional, for Firebase setup)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repo-url>
   cd project
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run in demo mode** (no Firebase needed)
   ```bash
   flutter run
   ```
   The app runs in demo mode by default with mock data.

### Firebase Setup (Optional)

To enable real Firebase backend:

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)

2. **Android Setup:**
   - Register your app with package name `com.fitpro.fitpro`
   - Download `google-services.json`
   - Place it in `android/app/`

3. **iOS Setup:**
   - Register your iOS app
   - Download `GoogleService-Info.plist`
   - Place it in `ios/Runner/`

4. **Enable Firebase services:**
   - Authentication (Email/Password, Google)
   - Cloud Firestore
   - Firebase Storage
   - Cloud Messaging

5. **Firestore Collections:**
   ```
   users/
   ├── {userId}
   │   ├── name, email, profileImage, age, gender
   │   ├── height, weight, fitnessGoal, activityLevel
   │   ├── isPremium, streakCount, achievements[]
   │   └── createdAt, updatedAt
   
   workouts/
   ├── {workoutId}
   │   ├── name, description, category, difficulty
   │   ├── durationMinutes, estimatedCalories
   │   ├── exercises[] (embedded)
   │   ├── imageUrl, isPremium, createdBy
   │   └── createdAt
   
   meals/
   ├── {mealId}
   │   ├── userId, category, food{}, foodId
   │   ├── servings, loggedAt
   
   progress/
   ├── {progressId}
   │   ├── userId, date, weight, bodyFatPercentage
   │   ├── measurements{}, photoUrl
   │   ├── caloriesBurned, stepsCount
   │   └── workoutsCompleted, waterIntakeMl
   
   notifications/
   ├── {notificationId}
   │   ├── userId, title, body, type
   │   ├── isRead, createdAt, data{}
   ```

6. **Firestore Indexes** (add in Firebase Console):
   - `meals`: userId ASC, loggedAt DESC
   - `progress`: userId ASC, date DESC
   - `workouts`: category ASC, difficulty ASC

7. **Update code:**
   - Uncomment Firebase initialization in `lib/main.dart`
   - Set `useMockData = false` in service files

## Running Tests

```bash
# Run all tests
flutter test

# Run unit tests only
flutter test test/unit/

# Run widget tests only
flutter test test/widget/

# Run with coverage
flutter test --coverage
```

## Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /workouts/{workoutId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isPremium == true;
    }
    match /meals/{mealId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    match /progress/{progressId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    match /notifications/{notifId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
  }
}
```

## Future Scalability Suggestions

- **Wearable Integration**: Google Fit, Apple Health, Fitbit SDK for real step/heart rate data
- **AI/ML Features**: TensorFlow Lite for pose estimation during workouts
- **Social Features**: Friends, challenges, social feed
- **Meal Plan Generator**: AI-powered weekly meal plans based on goals
- **Workout Scheduling**: Calendar-based workout planning
- **In-App Purchases**: RevenueCat for subscription management
- **Analytics**: Firebase Analytics, Crashlytics for monitoring
- **Localization**: flutter_localizations for multi-language support
- **CI/CD**: GitHub Actions / Codemagic for automated builds
- **Modularization**: Split into separate Dart packages per feature
- **BLoC Migration**: Add BLoC for complex features if needed
- **GraphQL Backend**: Migrate to GraphQL for efficient data fetching
- **Real-time Features**: WebSocket for live leaderboard updates
- **Voice Integration**: Google Speech-to-Text for hands-free workout logging

## License

This project is licensed under the MIT License.
