# Eventify

Eventify is a Flutter + FastAPI full-stack event platform with Firebase Auth and Firestore-backed persistence support.

## Current Architecture

- Frontend: Flutter (`lib/`)
- Backend: FastAPI (`backend/app/`)
- Auth: Firebase Authentication (client) + Firebase ID token verification (backend, when enabled)
- Persistence:
  - `USE_MOCK_DATA=true`: in-memory repositories (development fallback)
  - `USE_MOCK_DATA=false`: Firestore repositories for events, registrations, attendance, and notification tokens

## Implemented Core Features

- Role-aware UI navigation and screens (student/outsider/staff/admin)
- Event listing, details, and admin event creation
- Event registration with duplicate/capacity checks
- Attendance marking with duplicate prevention
- Event/registration expiry handling based on event date
- Personalized recommendation endpoint
- Notification token registration + reminder dispatch endpoint/script

## Backend Security

Protected backend routes now require authenticated actors (except health):

- Events: authenticated, create requires admin
- Registrations: authenticated, attendance mark requires staff/admin
- Analytics dashboard: admin only
- Notifications dispatch: admin only
- Recommendations: authenticated, non-admin can only access own user ID
- Content home: authenticated

The Flutter API client sends `Authorization: Bearer <firebase-id-token>` automatically.

## Quick Start

### 1. Frontend

```bash
cd eventify
flutter pub get
flutter run --dart-define=API_BASE_URL=http://<YOUR_PC_IP>:8000/api/v1/
```

For Chrome/web:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://<YOUR_PC_IP>:8000/api/v1/
```

### 2. Backend

```powershell
cd eventify\backend
.\venv\Scripts\python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

## Firebase Setup Notes

- Ensure FlutterFire config exists: `lib/firebase_options.dart`
- Ensure backend Firebase Admin creds are configured when using Firestore mode.

## Important Env Modes

- `USE_MOCK_DATA=true`
  - No strict Firebase token verification
  - In-memory repositories used
- `USE_MOCK_DATA=false`
  - Firebase Admin expected
  - Firestore repositories used
  - ID token verification enforced for protected routes

## Useful Endpoints

- Health: `GET /api/v1/health`
- API docs: `GET /docs`
- Reminder dispatch (admin): `POST /api/v1/notifications/reminders/dispatch`

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase for Flutter](https://firebase.google.com/docs/flutter/setup)
- [FastAPI](https://fastapi.tiangolo.com/)
