from datetime import date, datetime, time
from typing import Optional

from fastapi import APIRouter, HTTPException, Query
from pydantic import BaseModel


router = APIRouter(prefix="/citoyen-classique", tags=["Citoyen classique"])


class UserCreate(BaseModel):
    nom: str
    prenom: str
    cin: str
    telephone: str
    email: str
    mot_de_passe: str
    ville: str = "Casablanca"


class LoginRequest(BaseModel):
    identifiant: str
    mot_de_passe: str


class ProfileUpdate(BaseModel):
    nom: Optional[str] = None
    prenom: Optional[str] = None
    telephone: Optional[str] = None
    email: Optional[str] = None
    ville: Optional[str] = None


class DemandeCreate(BaseModel):
    citoyen_id: int = 1
    demarche_id: int
    centre_id: Optional[int] = None
    documents: list[int] = []


class AppointmentCreate(BaseModel):
    citoyen_id: int = 1
    demarche_id: int
    centre_id: int
    date: date
    heure: time


class DocumentCreate(BaseModel):
    citoyen_id: int = 1
    nom: str
    type: str
    url: Optional[str] = None


class NotificationCreate(BaseModel):
    user_id: int = 1
    message: str
    type: str = "INFO"


USERS = {
    1: {
        "id": 1,
        "nom": "Benali",
        "prenom": "Karim",
        "cin": "AB123456",
        "telephone": "0661234567",
        "email": "karim.benali@email.com",
        "ville": "Casablanca",
        "mode_interface": "classique",
    }
}

DEMARCHES = [
    {
        "id": 1,
        "nom": "Renouvellement CNIE",
        "categorie": "CIN",
        "description": "Renouveler la Carte Nationale d'Identite Electronique.",
        "documents_requis": [
            "Ancienne CNIE",
            "Deux photos d'identite recentes",
            "Justificatif de domicile",
            "Recu de paiement des timbres fiscaux",
        ],
        "etapes": [
            "Preparer les documents",
            "Choisir un centre administratif",
            "Prendre rendez-vous",
            "Deposer le dossier",
            "Suivre le traitement",
        ],
        "frais": "75 DH environ",
        "administration": "Direction Generale de la Surete Nationale",
        "delai": "7 a 14 jours ouvrables",
    },
    {
        "id": 2,
        "nom": "Permis de conduire",
        "categorie": "Permis",
        "description": "Demande ou renouvellement du permis de conduire.",
        "documents_requis": [
            "CNIE valide",
            "Certificat medical",
            "Photos d'identite",
            "Justificatif de domicile",
        ],
        "etapes": [
            "Verifier les conditions",
            "Preparer le dossier",
            "Reserver un rendez-vous",
            "Deposer le dossier",
            "Recuperer le document",
        ],
        "frais": "Variable selon la demarche",
        "administration": "Agence Nationale de la Securite Routiere",
        "delai": "2 a 4 semaines",
    },
    {
        "id": 3,
        "nom": "Passeport biometrique",
        "categorie": "Passeport",
        "description": "Nouvelle demande ou renouvellement du passeport.",
        "documents_requis": [
            "CNIE valide",
            "Photos d'identite",
            "Ancien passeport si renouvellement",
            "Recu de paiement",
        ],
        "etapes": [
            "Remplir la demande",
            "Preparer les justificatifs",
            "Prendre rendez-vous",
            "Depot et biometrie",
            "Retrait du passeport",
        ],
        "frais": "500 DH environ",
        "administration": "Province ou prefecture",
        "delai": "10 a 15 jours ouvrables",
    },
    {
        "id": 4,
        "nom": "Acte de naissance",
        "categorie": "Etat civil",
        "description": "Obtenir un extrait ou une copie integrale d'acte de naissance.",
        "documents_requis": [
            "CNIE du demandeur",
            "Informations de l'acte",
            "Commune de naissance",
        ],
        "etapes": [
            "Identifier la commune",
            "Saisir les informations",
            "Valider la demande",
            "Retirer ou telecharger l'acte",
        ],
        "frais": "Gratuit en ligne ou 10 DH en agence",
        "administration": "Bureau d'etat civil",
        "delai": "24 a 48 heures",
    },
]

CENTRES = [
    {
        "id": 1,
        "nom": "Prefecture Casa-Centre",
        "ville": "Casablanca",
        "type_demarche": "CIN",
        "adresse": "Bd Zerktouni, Casablanca",
        "latitude": 33.5899,
        "longitude": -7.6039,
        "distance_km": 1.2,
    },
    {
        "id": 2,
        "nom": "Annexe administrative Maarif",
        "ville": "Casablanca",
        "type_demarche": "Passeport",
        "adresse": "Maarif, Casablanca",
        "latitude": 33.5851,
        "longitude": -7.6324,
        "distance_km": 2.4,
    },
    {
        "id": 3,
        "nom": "Centre NARSA Ain Sebaa",
        "ville": "Casablanca",
        "type_demarche": "Permis",
        "adresse": "Ain Sebaa, Casablanca",
        "latitude": 33.6084,
        "longitude": -7.5266,
        "distance_km": 5.8,
    },
]

SLOTS = ["09:00", "10:00", "11:00", "14:00", "15:00", "16:00"]
DEMANDES = [
    {
        "id": 1,
        "numero_dossier": "IDA-2026-0001",
        "citoyen_id": 1,
        "demarche_id": 1,
        "statut": "EN_COURS",
        "historique": [
            {"date": "2026-05-10", "label": "Dossier soumis"},
            {"date": "2026-05-12", "label": "Rendez-vous confirme"},
        ],
    }
]
APPOINTMENTS = []
DOCUMENTS = [
    {"id": 1, "citoyen_id": 1, "nom": "CNIE", "type": "PDF", "url": None},
    {"id": 2, "citoyen_id": 1, "nom": "Justificatif de domicile", "type": "PDF", "url": None},
]
NOTIFICATIONS = [
    {
        "id": 1,
        "user_id": 1,
        "message": "Votre rendez-vous CNIE est confirme.",
        "type": "RDV",
        "lu": False,
        "date_envoi": "2026-05-17T09:00:00",
    }
]


def _find(items: list[dict], item_id: int, label: str) -> dict:
    item = next((entry for entry in items if entry["id"] == item_id), None)
    if item is None:
        raise HTTPException(status_code=404, detail=f"{label} introuvable")
    return item


@router.post("/auth/register")
def register(payload: UserCreate):
    if any(user["email"] == payload.email or user["cin"] == payload.cin for user in USERS.values()):
        raise HTTPException(status_code=409, detail="Compte deja existant")
    user_id = max(USERS) + 1
    USERS[user_id] = payload.model_dump(exclude={"mot_de_passe"}) | {
        "id": user_id,
        "mode_interface": "classique",
    }
    return {"user": USERS[user_id], "token": f"classique-demo-{user_id}"}


@router.post("/auth/login")
def login(payload: LoginRequest):
    user = next(
        (
            entry
            for entry in USERS.values()
            if payload.identifiant in (entry["email"], entry["telephone"], entry["cin"])
        ),
        None,
    )
    if user is None:
        raise HTTPException(status_code=401, detail="Identifiants invalides")
    return {"user": user, "token": f"classique-demo-{user['id']}"}


@router.post("/auth/logout")
def logout():
    return {"message": "Deconnexion effectuee"}


@router.get("/profile/{user_id}")
def get_profile(user_id: int):
    if user_id not in USERS:
        raise HTTPException(status_code=404, detail="Utilisateur introuvable")
    return USERS[user_id]


@router.patch("/profile/{user_id}")
def update_profile(user_id: int, payload: ProfileUpdate):
    if user_id not in USERS:
        raise HTTPException(status_code=404, detail="Utilisateur introuvable")
    USERS[user_id].update(payload.model_dump(exclude_none=True))
    return USERS[user_id]


@router.get("/demarches")
def list_demarches(q: Optional[str] = Query(None)):
    if not q:
        return DEMARCHES
    needle = q.lower()
    return [
        demarche
        for demarche in DEMARCHES
        if needle in demarche["nom"].lower() or needle in demarche["categorie"].lower()
    ]


@router.get("/demarches/{demarche_id}")
def get_demarche(demarche_id: int):
    return _find(DEMARCHES, demarche_id, "Demarche")


@router.get("/centres")
def list_centres(
    ville: Optional[str] = None,
    type_demarche: Optional[str] = None,
    nearby: bool = False,
):
    centres = CENTRES
    if ville:
        centres = [centre for centre in centres if centre["ville"].lower() == ville.lower()]
    if type_demarche:
        centres = [
            centre
            for centre in centres
            if centre["type_demarche"].lower() == type_demarche.lower()
        ]
    if nearby:
        centres = sorted(centres, key=lambda centre: centre["distance_km"])
    return centres


@router.get("/rendez-vous/creneaux")
def available_slots(centre_id: int, jour: date):
    _find(CENTRES, centre_id, "Centre")
    reserved = {
        appointment["heure"]
        for appointment in APPOINTMENTS
        if appointment["centre_id"] == centre_id
        and appointment["date"] == jour.isoformat()
        and appointment["statut"] != "ANNULE"
    }
    return [{"heure": slot, "disponible": slot not in reserved} for slot in SLOTS]


@router.post("/rendez-vous")
def create_appointment(payload: AppointmentCreate):
    _find(CENTRES, payload.centre_id, "Centre")
    _find(DEMARCHES, payload.demarche_id, "Demarche")
    appointment = payload.model_dump()
    appointment["id"] = len(APPOINTMENTS) + 1
    appointment["date"] = payload.date.isoformat()
    appointment["heure"] = payload.heure.strftime("%H:%M")
    appointment["statut"] = "PLANIFIE"
    APPOINTMENTS.append(appointment)
    NOTIFICATIONS.append(
        {
            "id": len(NOTIFICATIONS) + 1,
            "user_id": payload.citoyen_id,
            "message": "Rendez-vous confirme.",
            "type": "RDV",
            "lu": False,
            "date_envoi": datetime.now().isoformat(),
        }
    )
    return appointment


@router.patch("/rendez-vous/{appointment_id}")
def update_appointment(appointment_id: int, payload: AppointmentCreate):
    appointment = _find(APPOINTMENTS, appointment_id, "Rendez-vous")
    appointment.update(payload.model_dump())
    appointment["date"] = payload.date.isoformat()
    appointment["heure"] = payload.heure.strftime("%H:%M")
    return appointment


@router.delete("/rendez-vous/{appointment_id}")
def cancel_appointment(appointment_id: int):
    appointment = _find(APPOINTMENTS, appointment_id, "Rendez-vous")
    appointment["statut"] = "ANNULE"
    return appointment


@router.post("/demandes")
def create_demande(payload: DemandeCreate):
    _find(DEMARCHES, payload.demarche_id, "Demarche")
    demande_id = len(DEMANDES) + 1
    demande = {
        "id": demande_id,
        "numero_dossier": f"IDA-2026-{demande_id:04d}",
        "citoyen_id": payload.citoyen_id,
        "demarche_id": payload.demarche_id,
        "centre_id": payload.centre_id,
        "documents": payload.documents,
        "statut": "EN_ATTENTE",
        "historique": [{"date": date.today().isoformat(), "label": "Demande creee"}],
    }
    DEMANDES.append(demande)
    return demande


@router.get("/demandes")
def list_demandes(citoyen_id: int = 1):
    return [demande for demande in DEMANDES if demande["citoyen_id"] == citoyen_id]


@router.get("/demandes/{demande_id}")
def get_demande(demande_id: int):
    return _find(DEMANDES, demande_id, "Demande")


@router.patch("/demandes/{demande_id}/statut")
def update_demande_status(demande_id: int, statut: str):
    demande = _find(DEMANDES, demande_id, "Demande")
    demande["statut"] = statut
    demande["historique"].append({"date": date.today().isoformat(), "label": f"Statut: {statut}"})
    return demande


@router.post("/documents")
def upload_document(payload: DocumentCreate):
    document = payload.model_dump()
    document["id"] = len(DOCUMENTS) + 1
    DOCUMENTS.append(document)
    return document


@router.get("/documents")
def list_documents(citoyen_id: int = 1):
    return [document for document in DOCUMENTS if document["citoyen_id"] == citoyen_id]


@router.delete("/documents/{document_id}")
def delete_document(document_id: int):
    document = _find(DOCUMENTS, document_id, "Document")
    DOCUMENTS.remove(document)
    return {"message": "Document supprime"}


@router.post("/documents/{document_id}/associer/{demande_id}")
def attach_document(document_id: int, demande_id: int):
    _find(DOCUMENTS, document_id, "Document")
    demande = _find(DEMANDES, demande_id, "Demande")
    demande.setdefault("documents", [])
    if document_id not in demande["documents"]:
        demande["documents"].append(document_id)
    return demande


@router.post("/notifications")
def create_notification(payload: NotificationCreate):
    notification = payload.model_dump()
    notification["id"] = len(NOTIFICATIONS) + 1
    notification["lu"] = False
    notification["date_envoi"] = datetime.now().isoformat()
    NOTIFICATIONS.append(notification)
    return notification


@router.get("/notifications")
def list_notifications(user_id: int = 1):
    return [notification for notification in NOTIFICATIONS if notification["user_id"] == user_id]


@router.patch("/notifications/{notification_id}/read")
def mark_notification_read(notification_id: int):
    notification = _find(NOTIFICATIONS, notification_id, "Notification")
    notification["lu"] = True
    return notification
