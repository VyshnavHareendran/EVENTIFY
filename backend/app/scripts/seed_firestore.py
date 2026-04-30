from app.core.firebase import get_firestore_client, initialize_firebase
from app.data.seed_data import ATTENDANCE, CERTIFICATES, EVENTS, REGISTRATIONS, ROLE_BRIEFS, USERS


def _upsert_many(collection_name: str, rows: list[dict], id_key: str = "id") -> None:
    client = get_firestore_client()
    if client is None:
        raise RuntimeError("Firebase is not connected. Configure credentials before seeding Firestore.")

    for row in rows:
        document_id = row.get(id_key) or row.get("userId") or row.get("eventId")
        if document_id is None:
            raise ValueError(f"Missing document id for collection {collection_name}")
        client.collection(collection_name).document(str(document_id)).set(row)


def main() -> None:
    initialize_firebase()
    _upsert_many("roles", ROLE_BRIEFS, id_key="title")
    _upsert_many("users", USERS, id_key="userId")
    _upsert_many("events", EVENTS, id_key="id")
    _upsert_many("registrations", REGISTRATIONS, id_key="id")
    _upsert_many("attendance", ATTENDANCE, id_key="id")
    _upsert_many("certificates", CERTIFICATES, id_key="id")
    print("Firestore seed completed.")


if __name__ == "__main__":
    main()
