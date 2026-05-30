from app.database import SessionLocal
from app.models.document import Document

db = SessionLocal()
docs = db.query(Document).all()
for doc in docs:
    print(f"id={doc.id} nom={doc.nom} url={doc.url}")
db.close()