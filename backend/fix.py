from app.database import SessionLocal
from app.models.user import User, UserRole
from app.models.service import Service
from app.models.demarche import Demarche
from app.models.administrative_center import AdministrativeCenter
from app.models.rendez_vous import RendezVous, StatutRDV
from app.models.demande import Demande, StatutDemande
from app.models.document import Document
from app.services.security import hash_password
from datetime import date, time

db = SessionLocal()

# Service
service = db.query(Service).filter(Service.id == 1).first()
if not service:
    service = Service(nom="Agence Casablanca Centre", ville="Casablanca", adresse="Bd Zerktouni")
    db.add(service)
    db.flush()
print(f"Service: {service.id} - {service.nom}")

# Admin
admin = db.query(User).filter(User.email == "chaimaa@idarati.ma").first()
admin.service_id = service.id
db.flush()
print(f"Admin service_id: {admin.service_id}")

# Centre
centre = db.query(AdministrativeCenter).first()
if not centre:
    centre = AdministrativeCenter(
        nom="Prefecture Casa-Centre",
        ville="Casablanca",
        type_demarche="CIN",
        adresse="Bd Zerktouni, Casablanca",
        latitude=33.5899,
        longitude=-7.6039,
    )
    db.add(centre)
    db.flush()
print(f"Centre: {centre.id}")

# Démarche
demarche = db.query(Demarche).first()
print(f"Démarche: {demarche.nom}")

# Citoyens
emails = [
    ("Alami", "Mohamed", "AB123456", "0661234567", "mohamed.alami@test.ma"),
    ("Benali", "Fatima", "CD789012", "0672345678", "fatima.benali@test.ma"),
    ("Cherkaoui", "Youssef", "EF345678", "0683456789", "youssef.cherkaoui@test.ma"),
    ("Idrissi", "Khadija", "GH901234", "0694567890", "khadija.idrissi@test.ma"),
    ("Tazi", "Omar", "IJ567890", "0655678901", "omar.tazi@test.ma"),
]

citoyens = []
for nom, prenom, cin, tel, email in emails:
    c = db.query(User).filter(User.email == email).first()
    if not c:
        c = User(
            nom=nom, prenom=prenom, cin=cin, telephone=tel, email=email,
            mot_de_passe=hash_password("1234"),
            role=UserRole.CITOYEN, ville="Casablanca",
        )
        db.add(c)
        db.flush()
        print(f"Citoyen créé: {prenom} {nom}")
    else:
        print(f"Citoyen existe: {prenom} {nom}")
    citoyens.append(c)

# RDV
rdvs_info = [
    (0, "09:00", StatutRDV.PLANIFIE),
    (1, "09:30", StatutRDV.PLANIFIE),
    (2, "10:00", StatutRDV.TERMINE),
    (3, "10:30", StatutRDV.ANNULE),
    (4, "11:00", StatutRDV.PLANIFIE),
]

for idx, heure, statut in rdvs_info:
    h, m = heure.split(":")
    rdv = RendezVous(
        citoyen_id=citoyens[idx].id,
        service_id=service.id,
        demarche_id=demarche.id,
        centre_id=centre.id,
        date=date.today(),
        heure=time(int(h), int(m)),
        statut=statut,
        localisation="Bd Zerktouni, Casablanca",
    )
    db.add(rdv)

# Dossiers
statuts = [
    StatutDemande.EN_ATTENTE,
    StatutDemande.DOCUMENTS_EN_ATTENTE,
    StatutDemande.EN_COURS,
    StatutDemande.ACCEPTEE,
    StatutDemande.REFUSEE,
]

for i, citoyen in enumerate(citoyens):
    demande_exist = db.query(Demande).filter(Demande.citoyen_id == citoyen.id).first()
    if not demande_exist:
        demande = Demande(
            citoyen_id=citoyen.id,
            demarche_id=demarche.id,
            centre_id=centre.id,
            statut=statuts[i],
        )
        db.add(demande)
        db.flush()
        demande.numero_dossier = f"IDA-2026-{demande.id:04d}"

        docs = [
            Document(demande_id=demande.id, nom="Ancienne CIN", type="PDF", valide=True),
            Document(demande_id=demande.id, nom="Photo identité x2", type="JPEG", valide=i % 2 == 0),
            Document(demande_id=demande.id, nom="Certificat résidence", type="PDF", valide=i > 2),
        ]
        for doc in docs:
            db.add(doc)

db.commit()
print("✅ Tout est inséré avec succès !")
db.close()