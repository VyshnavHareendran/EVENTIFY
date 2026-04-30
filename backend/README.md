# EVENTIFY+ FastAPI Backend

## Stack

- FastAPI + Pydantic
- Firebase Admin SDK
- Repository pattern with dual mode:
  - Mock/in-memory (`USE_MOCK_DATA=true`)
  - Firestore-backed (`USE_MOCK_DATA=false`)

## Run

```powershell
cd backend
.\venv\Scripts\python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

## Environment

Create `.env` in `backend/` and set at least:

```env
USE_MOCK_DATA=true
```

For Firestore mode:

```env
USE_MOCK_DATA=false
FIREBASE_CREDENTIALS_PATH=C:/path/to/service-account.json
```

## Auth + Access Control

When `USE_MOCK_DATA=false` and Firebase is connected:

- Backend verifies Firebase ID tokens from `Authorization: Bearer <token>`
- Role guards are enforced:
  - Admin-only: event creation, analytics dashboard, reminder dispatch
  - Staff/Admin: attendance marking
  - Authenticated-only: events list/get, registrations list/create, content home, recommendations

Recommendation access rule:

- Admin can request any user’s recommendations
- Non-admin can request only their own `user_id`

## Repositories

Implemented repositories:

- `app/repositories/event_repository.py`
- `app/repositories/registration_repository.py`
- `app/repositories/attendance_repository.py`
- `app/repositories/notification_repository.py`

Collections used in Firestore mode:

- `events`
- `registrations`
- `attendance`
- `user_device_tokens`

## Notification Flow

- Client upserts device token to: `POST /api/v1/notifications/tokens`
- Admin dispatch endpoint: `POST /api/v1/notifications/reminders/dispatch`
- Scheduler script:

```powershell
cd backend
.\venv\Scripts\python app\scripts\send_event_reminders.py
```

## Seed Firestore

```powershell
cd backend
.\venv\Scripts\python -m app.scripts.seed_firestore
```

Run seed only in Firestore mode (`USE_MOCK_DATA=false`).

## API Surface

Versioned prefix: `/api/v1`

- `GET /health`
- `GET /content/home`
- `GET /events`
- `GET /events/{event_id}`
- `POST /events`
- `POST /registrations`
- `GET /registrations`
- `POST /registrations/attendance`
- `GET /recommendations/users/{user_id}/events`
- `POST /notifications/tokens`
- `POST /notifications/reminders/dispatch`
- `GET /analytics/dashboard`
