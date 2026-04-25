# RCLOS Backend

**Reality-Centric Learning OS** – FastAPI backend for the Flutter mobile app.

## Quick Start

### 1. Prerequisites
- Python 3.11+
- Firebase project with Firestore + Auth + Storage enabled
- Gemini API key

### 2. Setup

```bash
cd backend
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

### 3. Configure environment

```bash
cp .env.example .env
# Edit .env and fill in:
#   FIREBASE_CREDENTIALS_PATH=path/to/firebase_credentials.json
#   GEMINI_API_KEY=your_key_here
```

Download your Firebase service account JSON from:
Firebase Console → Project Settings → Service Accounts → Generate new private key

### 4. Run

```bash
uvicorn app.main:app --reload --port 8000
```

API docs: http://localhost:8000/docs

---

## Project Structure

```
backend/
├── app/
│   ├── main.py               # FastAPI app + router registration
│   ├── api/                  # Route handlers
│   │   ├── auth.py
│   │   ├── learning.py
│   │   ├── reality_bridge.py
│   │   ├── reality_lab.py
│   │   ├── voice.py
│   │   └── impact.py
│   ├── services/             # Business logic
│   │   ├── learning_service.py
│   │   ├── reality_bridge_service.py
│   │   ├── reality_lab_service.py
│   │   ├── constraint_service.py
│   │   ├── voice_service.py
│   │   └── impact_service.py
│   ├── schemas/              # Pydantic request/response models
│   │   ├── auth.py
│   │   ├── learning.py
│   │   ├── reality_bridge.py
│   │   ├── reality_lab.py
│   │   ├── voice.py
│   │   └── impact.py
│   ├── core/                 # Config, Firebase, Gemini, Security
│   │   ├── config.py
│   │   ├── firebase.py
│   │   ├── gemini.py
│   │   └── security.py
│   └── db/
│       └── firestore_helpers.py
├── firestore_schema.md       # Firestore collections + example docs
├── flow_demo.py              # End-to-end flow demo script
├── Dockerfile
├── requirements.txt
└── .env.example
```

---

## API Reference

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/register` | Register user profile |
| GET | `/auth/me` | Get current user |
| POST | `/learning/evaluate-answer` | AI answer evaluation |
| GET | `/learning/learning-path` | Personalised learning path |
| POST | `/reality-bridge/generate-case-study` | Concept → case study |
| POST | `/lab/problem` | Create a real-world problem |
| GET | `/lab/problems` | List problems |
| GET | `/lab/problem/{id}` | Get single problem |
| POST | `/lab/solution` | Submit a solution |
| POST | `/lab/feedback` | Submit feedback (text/voice) |
| POST | `/voice/parse` | Speech transcript → constraints |
| GET | `/impact/{userId}` | Get impact score |

All endpoints (except `/auth/register`) require:
```
Authorization: Bearer <Firebase ID Token>
```

---

## Flutter Integration Tips

```dart
// Get Firebase ID token
final token = await FirebaseAuth.instance.currentUser?.getIdToken();

// Call API
final response = await http.post(
  Uri.parse('https://your-api.com/learning/evaluate-answer'),
  headers: {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  },
  body: jsonEncode({
    'concept': 'solar energy',
    'question': 'How do solar panels work?',
    'user_answer': userAnswer,
  }),
);
```

---

## Impact Score Formula

| Action | Points |
|--------|--------|
| Submit a solution | +10 |
| Solution validated | +20 |
| Create a problem | +5 |
| Give feedback | +2 |

Badges: Beginner (0) → Contributor (40) → Innovator (100) → Champion (200)

---

## Deploy with Docker

```bash
docker build -t rclos-backend .
docker run -p 8000:8000 \
  -e GEMINI_API_KEY=your_key \
  -v $(pwd)/firebase_credentials.json:/app/firebase_credentials.json \
  rclos-backend
```
