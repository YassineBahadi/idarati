from app.database import SessionLocal
from app.models.document import Document

db = SessionLocal()

documents = db.query(Document).all()
for doc in documents:
    nom = doc.nom.lower()
    if 'photo' in nom:
        doc.url = "uploads/documents/photo.jpg"
        doc.type = "JPEG"
    elif 'cin' in nom or 'ancienne' in nom or 'identite' in nom:
        doc.url = "uploads/documents/cin.pdf"
        doc.type = "PDF"
    else:
        doc.url = "uploads/documents/certificat.pdf"
        doc.type = "PDF"
    print(f"✅ {doc.nom} → {doc.url}")

db.commit()
print("✅ Terminé !")
db.close()