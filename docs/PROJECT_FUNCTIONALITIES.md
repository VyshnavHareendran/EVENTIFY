# EVENTIFY+ Project Functionalities (Updated)

## Project State

EVENTIFY+ is now a working full-stack app with:

- Flutter frontend
- FastAPI backend
- Firebase Auth integration
- Firestore-capable repository persistence
- Backend auth and role guards on protected routes

## What Is Implemented

### Frontend

- Firebase app initialization and auth gate
- Email/password sign-in and registration
- Role-based navigation and screens
- Backend API integration for content/events/registrations/attendance/recommendations
- Automatic bearer-token forwarding from Flutter API client
- Notification token upsert from client

### Backend

- Versioned API routing (`/api/v1`)
- Event service with auto-completion status refresh
- Registration service with duplicate and capacity checks
- Attendance marking + persisted attendance record write
- Recommendation ranking endpoint
- Notification reminder dispatch flow
- Repository pattern for persistence

### Persistence Modes

- `USE_MOCK_DATA=true`
  - In-memory repositories
  - Easier local development
- `USE_MOCK_DATA=false`
  - Firestore repositories for:
    - events
    - registrations
    - attendance
    - user device tokens

## Security Status

### Implemented

- Firebase ID token verification dependency for protected routes (when Firebase mode is active)
- Role-based access guards:
  - Admin-only endpoints
  - Staff/Admin endpoints
- User-scoped recommendation access (non-admin can request only own `user_id`)
- Registration ownership check (non-admin cannot register for another user)

### Remaining hardening

- Add endpoint-specific field-level validation for all admin payloads
- Add centralized audit logging for privileged actions
- Add rate limits for auth-sensitive endpoints

## Endpoint Access Summary

- `GET /api/v1/health`: open
- `GET /api/v1/content/home`: authenticated
- `GET /api/v1/events`: authenticated
- `GET /api/v1/events/{event_id}`: authenticated
- `POST /api/v1/events`: admin
- `POST /api/v1/registrations`: authenticated (self unless admin)
- `GET /api/v1/registrations`: authenticated
- `POST /api/v1/registrations/attendance`: staff/admin
- `GET /api/v1/recommendations/users/{user_id}/events`: authenticated (self unless admin)
- `POST /api/v1/notifications/tokens`: authenticated
- `POST /api/v1/notifications/reminders/dispatch`: admin
- `GET /api/v1/analytics/dashboard`: admin

## Run Instructions

### Backend

```powershell
cd D:\MCAMainProject\EVENTIFY\eventify\backend
.\venv\Scripts\python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Frontend

```powershell
cd D:\MCAMainProject\EVENTIFY\eventify
flutter pub get
flutter run --dart-define=API_BASE_URL=http://192.168.1.2:8000/api/v1/
```

### Chrome

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://192.168.1.2:8000/api/v1/
```

## Next High-Impact Steps

1. Add CI (Flutter analyze/test + backend tests).
2. Add backend integration tests for role guards and token verification.
3. Add Dockerized backend deployment profile.
4. Complete production FCM web service worker flow.
5. Enforce HTTPS and production CORS policy.
