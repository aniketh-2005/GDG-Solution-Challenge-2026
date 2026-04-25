# RCLOS Flutter App

## Setup Steps

### 1. Install Flutter dependencies
```bash
cd flutter_app
flutter pub get
```

### 2. Connect Firebase
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```
This generates `lib/firebase_options.dart` and places config files for Android/iOS.

Then update `main.dart`:
```dart
import 'firebase_options.dart';
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

### 3. Set your backend URL
Edit `lib/core/constants/app_constants.dart`:
```dart
static const String baseUrl = 'https://your-deployed-api.com';
```

### 4. Run
```bash
flutter run
```

---

## App Structure

```
lib/
├── main.dart                    ← Entry point
├── app.dart                     ← Root widget + auth router
├── core/
│   ├── constants/               ← App-wide constants, base URL
│   ├── network/                 ← ApiClient (token-aware HTTP)
│   └── theme/                   ← Colors, typography, theme
├── models/                      ← Data classes (fromJson)
├── services/                    ← API service wrappers
├── providers/                   ← Riverpod state providers
├── widgets/                     ← Reusable UI components
└── screens/
    ├── auth/                    ← Login, Register
    ├── home/                    ← Bottom nav shell
    ├── learning/                ← AI evaluation + case study
    ├── lab/                     ← Problems, solutions, feedback
    ├── impact/                  ← Score + badges
    └── profile/                 ← User profile + sign out
```

---

## Screen Flow

```
Login / Register
      ↓
  Home (Bottom Nav)
  ├── 🧠 Learn
  │     ├── Evaluate Answer  →  AI result + next topic
  │     └── Case Study       →  Real-world application
  ├── 🔬 Lab
  │     ├── Problem List     →  Filter by domain
  │     ├── Problem Detail   →  Constraints + solutions
  │     ├── Create Problem   →  Voice input + form
  │     ├── Submit Solution  →  Auto constraint check
  │     └── Feedback         →  Star rating + comment
  ├── 📊 Impact
  │     ├── Score ring
  │     ├── Stats grid
  │     ├── Score breakdown
  │     └── Badge progression
  └── 👤 Profile
        └── Sign out
```

---

## Key Features

- **Voice input** – tap mic, speak constraints, auto-parsed by backend
- **AI evaluation** – score ring + understanding level + next topic
- **Constraint validation** – solutions auto-checked against problem limits
- **Impact score** – replaces grades with real-world contribution points
- **Offline-friendly** – lightweight JSON, minimal data transfer
