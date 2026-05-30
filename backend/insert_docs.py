from app.database import SessionLocal
from app.models.document import Document
from pathlib import Path
import base64

db = SessionLocal()

# Créer le dossier uploads
Path("uploads/documents").mkdir(parents=True, exist_ok=True)

# Image simple en base64 (image verte 100x100)
img_data = base64.b64decode(
    "iVBORw0KGgoAAAANSUhEUgAAAAoAAAAKCAYAAACNMs+9AAAAFUlEQVR42mNk"
    "+M9Qz0AEYBxVSF+FAAhKDveksOjmAAAAAElFTkSuQmCC"
)

# PDF simple
pdf_data = b"""%PDF-1.4
1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj
2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj
3 0 obj<</Type/Page/MediaBox[0 0 612 792]/Parent 2 0 R/Resources<<>>>>endobj
xref
0 4
0000000000 65535 f
0000000009 00000 n
0000000058 00000 n
0000000115 00000 n
trailer<</Size 4/Root 1 0 R>>
startxref
217
%%EOF"""

# Récupérer tous les documents sans url
documents = db.query(Document).filter(Document.url == None).all()
print(f"Documents sans fichier: {len(documents)}")

for i, doc in enumerate(documents):
    if doc.type == 'JPEG' or 'photo' in doc.nom.lower():
        filename = f"uploads/documents/doc_{doc.id}.jpg"
        Path(filename).write_bytes(img_data)
        doc.type = 'JPEG'
    else:
        filename = f"uploads/documents/doc_{doc.id}.pdf"
        Path(filename).write_bytes(pdf_data)
        doc.type = 'PDF'
    
    doc.url = filename
    print(f"✅ Document {doc.nom} → {filename}")

db.commit()
print("✅ Tous les documents ont été mis à jour !")
db.close()