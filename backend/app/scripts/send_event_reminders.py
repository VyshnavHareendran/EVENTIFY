from app.core.firebase import initialize_firebase
from app.services.notification_service import get_notification_service


if __name__ == "__main__":
    initialize_firebase()
    result = get_notification_service().dispatch_day_before_reminders()
    print(
        f"Reminder dispatch complete | sent={result.sent_count} "
        f"skipped={result.skipped_count} targets={result.total_targets}"
    )
