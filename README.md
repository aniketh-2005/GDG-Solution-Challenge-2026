# RCLOS – Reality-Centric Learning OS
### GDG Solution Challenge 2026

> A mobile-first learning platform that replaces grades with real-world impact scores. Students learn concepts, apply them to real problems, and get evaluated on their contributions — not exams.

---

## 🏗 Project Structure

```
GDG-Solution-Challenge-2026/
├── backend/                  # FastAPI Python backend
│   ├── app/
│   │   ├── api/              # Route handlers
│   │   ├── services/         # Business logic
│   │   ├── schemas/          # Pydantic models
│   │   ├── core/             # Firebase, Gemini, Security
│   │   └── db/               # Firestore helpers
│   ├── firebase_credentials.example.json
│   ├── .env.example
│   ├── requirements.txt
│   └── Dockerfile
│
├── flutter_app/              # Flutter Android app
│   ├── lib/
│   │   ├── core/             # Theme, API client, constants
│   │   ├── models/           # Data classes
│   │   ├── services/         # API service wrappers
│   │   ├── providers/        # Riverpod state
│   │   ├── screens/          # UI screens
│   │   └── widgets/          # Reusable components
│   └── android/
│
├── HOW_TO_RUN.txt            # Complete setup guide for any machine
└── README.md
```

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| 🧠 AI Learning | Evaluate answers, detect misconceptions, suggest next concept |
| 🌍 Reality Bridge | Convert any concept into a real-world case study |
| 🔬 Reality Lab | Post real problems, submit solutions, get AI constraint validation |
| 🎙 Voice Input | Describe constraints in plain words → AI extracts structure |
| 📊 Impact Score | Replaces grades — earn points by contributing real solutions |
| 🔐 Auth | Email/Password + Google Sign-In via Firebase |

---

## 🛠 Tech Stack

| Layer | Technology |
|-------|-----------|
| Mobile App | Flutter (Dart) |
| State Management | Riverpod |
| Backend | FastAPI (Python) |
| Database | Firebase Firestore |
| Authentication | Firebase Auth |
| AI | Gemini 1.5 Flash |
| Storage | Firebase Storage |

---

## 🚀 Quick Start

See **[HOW_TO_RUN.txt](HOW_TO_RUN.txt)** for the complete step-by-step guide.

### Prerequisites
- Windows 10/11
- Python 3.11+
- Flutter SDK (stable)
- Android SDK + Emulator
- Firebase project (free tier works)

### 1. Clone the repo
```bash
git clone https://github.com/aniketh-chakravarthy/GDG-Solution-Challenge-2026.git
cd GDG-Solution-Challenge-2026
```

### 2. Firebase Setup
1. Create a project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Firestore**, **Authentication** (Email + Google)
3. Download service account key → save as `backend/firebase_credentials.json`
4. Download `google-services.json` → save as `flutter_app/android/app/google-services.json`

### 3. Backend
```bash
cd backend
python -m venv venv
venv\Scripts\activate          # Windows
pip install -r requirements.txt
cp .env.example .env           # Edit with your credentials
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

### 4. Flutter App
```bash
cd flutter_app
flutter pub get

# Start emulator first, then:
adb reverse tcp:8000 tcp:8000
flutter run -d emulator-5554
```

---

## 📡 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/register` | Register user profile |
| GET | `/auth/me` | Get current user |
| POST | `/learning/evaluate-answer` | AI answer evaluation |
| GET | `/learning/learning-path` | Personalised learning path |
| POST | `/reality-bridge/generate-case-study` | Concept → case study |
| POST | `/lab/problem` | Create a real-world problem |
| GET | `/lab/problems` | List problems |
| POST | `/lab/solution` | Submit a solution |
| POST | `/lab/feedback` | Submit feedback |
| POST | `/voice/parse` | Text → structured constraints |
| GET | `/impact/{userId}` | Get impact score |

Full interactive docs at `http://localhost:8000/docs` when backend is running.

---

## 📊 Impact Score Formula

| Action | Points |
|--------|--------|
| Create a problem | +5 |
| Submit a solution | +10 |
| Solution validated | +20 |
| Give feedback | +2 |

**Badges:** Beginner (0) → Contributor (40) → Innovator (100) → Champion (200)

---

## 🔒 Environment Variables

Copy `.env.example` to `.env` in the `backend/` folder:

```env
APP_ENV=production
APP_NAME=RCLOS
FIREBASE_CREDENTIALS_PATH=firebase_credentials.json
GEMINI_API_KEY=your_key_here   # Optional – uses mock AI if blank
```

Get a free Gemini API key at: https://aistudio.google.com/app/apikey

---

## 🐳 Docker (Backend)

```bash
cd backend
docker build -t rclos-backend .
docker run -p 8000:8000 \
  -e GEMINI_API_KEY=your_key \
  -v $(pwd)/firebase_credentials.json:/app/firebase_credentials.json \
  rclos-backend
```

---

## 👥 Team

Built for **GDG Solution Challenge 2026**

---

## 📄 License

MIT License — free to use, modify, and distribute.
