from datetime import UTC, datetime

ROLE_BRIEFS = [
    {
        "title": "Student",
        "subtitle": "Discover events, scan attendance, and track certificates.",
        "metrics": ["Interest-based recommendations", "Club history", "College ID barcode"],
    },
    {
        "title": "Outsider",
        "subtitle": "Register quickly, receive event QR, and download certificates.",
        "metrics": ["Simple onboarding", "QR-based check-in", "External event access"],
    },
    {
        "title": "Staff",
        "subtitle": "Validate attendance at entry points with low-friction scanning.",
        "metrics": ["Live participant list", "Duplicate prevention", "Fast verification"],
    },
    {
        "title": "Admin",
        "subtitle": "Own event operations, analytics, reports, and user governance.",
        "metrics": ["Capacity controls", "Attendance insights", "CSV-ready exports"],
    },
]

RECOMMENDATION_SIGNALS = [
    "Matches AI and entrepreneurship interests",
    "High attendance overlap with previous technical events",
    "Seats still available for external guests",
]

EVENTS = [
    {
        "id": "evt-001",
        "title": "Innovation Sprint 2026",
        "category": "Hackathon",
        "summary": "A flagship sprint for builders, clubs, and startup-minded teams.",
        "description": "Innovation Sprint 2026 brings student clubs, mentors, and external participants into a high-energy product build cycle. Teams move from idea validation to demos, with live feedback, attendance verification, and certificate issuance handled through EVENTIFY+ workflows.",
        "venue": "Main Auditorium",
        "starts_at": datetime(2026, 5, 12, 9, 0, tzinfo=UTC),
        "capacity": 320,
        "registered_count": 248,
        "tags": ["AI", "Product", "Team Event"],
        "is_completed": False,
        "recommended_score": 0.94,
        "gradient_colors": [0xFF143642, 0xFF0F766E, 0xFFF4B400],
    },
    {
        "id": "evt-002",
        "title": "Cultural Night Rehearsal",
        "category": "Club Activity",
        "summary": "Performance coordination for stage teams before the main cultural night.",
        "description": "This rehearsal coordinates dance, music, and stage logistics across multiple club groups. It helps organizers control participation, venue flow, and final lineup readiness while giving students a clear schedule and attendance trail.",
        "venue": "Open Air Theatre",
        "starts_at": datetime(2026, 5, 15, 17, 30, tzinfo=UTC),
        "capacity": 140,
        "registered_count": 109,
        "tags": ["Dance", "Music", "Performance"],
        "is_completed": False,
        "recommended_score": 0.72,
        "gradient_colors": [0xFF3A2D32, 0xFF9F5255, 0xFFE7A977],
    },
    {
        "id": "evt-003",
        "title": "Startup Founder Roundtable",
        "category": "Talk",
        "summary": "A tighter networking session with founders, mentors, and aspiring entrepreneurs.",
        "description": "The roundtable is built for discussion-heavy learning rather than passive attendance. Students and outsiders can interact with founders, ask tactical questions, and build mentorship links while admins retain clean registration and reporting data.",
        "venue": "Innovation Lab",
        "starts_at": datetime(2026, 5, 18, 14, 0, tzinfo=UTC),
        "capacity": 90,
        "registered_count": 84,
        "tags": ["Entrepreneurship", "Networking", "Mentorship"],
        "is_completed": False,
        "recommended_score": 0.91,
        "gradient_colors": [0xFF1D3557, 0xFF457B9D, 0xFFA8DADC],
    },
]

USERS = [
    {
        "userId": "std-001",
        "name": "Aarav Kumar",
        "email": "aarav@student.edu",
        "role": "student",
        "interests": ["AI", "Startups", "Design"],
        "collegeId": "CSE24001",
    },
    {
        "userId": "out-001",
        "name": "Priya Shah",
        "email": "priya@example.com",
        "role": "outsider",
        "interests": ["Music", "Networking"],
        "collegeId": "",
    },
]

REGISTRATIONS = [
    {"id": "reg-001", "eventId": "evt-001", "userId": "std-001", "type": "student"},
    {"id": "reg-002", "eventId": "evt-003", "userId": "out-001", "type": "outsider"},
]

ATTENDANCE = [
    {
        "id": "att-001",
        "eventId": "evt-001",
        "userId": "std-001",
        "status": "present",
        "timestamp": datetime(2026, 4, 12, 9, 12, tzinfo=UTC),
    },
]

CERTIFICATES = [
    {
        "id": "cert-001",
        "eventId": "evt-001",
        "userId": "std-001",
        "qrCode": "CERT-evt-001-std-001",
        "issuedAt": datetime(2026, 4, 12, 17, 0, tzinfo=UTC),
    },
]
