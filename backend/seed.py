from app.database import SessionLocal
from app.models.demande import Demande
from app.models.document import Document

db = SessionLocal()

# Ajouter les documents manquants
demandes = db.query(Demande).all()
print(f"Dossiers trouvés: {len(demandes)}")

for i, demande in enumerate(demandes):
    docs_existants = db.query(Document).filter(Document.demande_id == demande.id).count()
    if docs_existants == 0:
        docs = [
            Document(demande_id=demande.id, nom="Ancienne CIN", type="PDF", valide=True),
            Document(demande_id=demande.id, nom="Photo identité x2", type="JPEG", valide=i % 2 == 0),
            Document(demande_id=demande.id, nom="Certificat résidence", type="PDF", valide=i > 2),
        ]
        for doc in docs:
            db.add(doc)

db.commit()
print("✅ Documents ajoutés !")
db.close()