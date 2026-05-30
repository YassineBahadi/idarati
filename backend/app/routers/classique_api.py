from datetime import date, datetime, time
from math import asin, cos, radians, sin, sqrt
from pathlib import Path
from typing import Optional
from uuid import uuid4

from fastapi import APIRouter, Depends, File, HTTPException, Query, UploadFile
from fastapi.responses import FileResponse, Response
from pydantic import BaseModel

from app.database import SessionLocal
from app.models.administrative_center import AdministrativeCenter
from app.models.checklist_item import ChecklistItem
from app.models.coffre_fort import CoffreFort, CoffreFortDocument
from app.models.demande import Demande, StatutDemande
from app.models.demarche import Demarche
from app.models.etape import Etape
from app.models.notification import Notification
from app.models.rendez_vous import RendezVous, StatutRDV
from app.models.required_document import RequiredDocument
from app.models.request_document import RequestDocument
from app.models.request_status_history import RequestStatusHistory
from app.models.user import User
from app.routers.auth import get_current_user
from app.services.notification_service import (
    create_appointment_reminders,
    create_notification,
    deliver_due_reminders,
    notification_to_dict,
)


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


class RequestCreate(BaseModel):
    demarche_id: int
    centre_id: Optional[int] = None
    documents: list[int] = []


class AppointmentCreate(BaseModel):
    demande_id: Optional[int] = None
    demarche_id: int
    centre_id: int
    date: date
    heure: time


class DocumentCreate(BaseModel):
    nom: str
    type: str = "PDF"
    url: Optional[str] = None


class ChecklistUpdate(BaseModel):
    checked: bool


class DeliveryChoice(BaseModel):
    mode: str
    adresse_livraison: Optional[str] = None


class AdminStatusUpdate(BaseModel):
    statut: str
    commentaire: Optional[str] = None


class DeviceTokenPayload(BaseModel):
    token: str
    platform: str = "android"


class TestNotificationPayload(BaseModel):
    titre: str = "Notification de test"
    message: str = "Votre systeme de notifications IDARATI fonctionne."


UPLOAD_DIR = Path(__file__).resolve().parents[2] / "uploads"
MAX_UPLOAD_BYTES = 10 * 1024 * 1024
ALLOWED_EXTENSIONS = {".pdf", ".jpg", ".jpeg", ".png"}
ALLOWED_CONTENT_TYPES = {"application/pdf", "image/jpeg", "image/png"}
MODIFIABLE_REQUEST_STATUSES = {
    StatutDemande.CREEE,
    StatutDemande.DOCUMENTS_EN_ATTENTE,
    StatutDemande.EN_ATTENTE,
}
DOCUMENT_CATEGORY_ALIASES = {
    "cin": {"cin", "cnie", "carte nationale", "carte d'identite", "identite"},
    "permis": {"permis", "permis de conduire"},
    "passeport": {"passeport", "passport"},
    "acte_naissance": {"acte de naissance", "naissance"},
    "certificat_residence": {"certificat de residence", "residence", "domicile"},
    "photo_identite": {"photo", "photo d'identite", "identite photo"},
    "certificat_medical": {"certificat medical", "medical"},
    "timbre_fiscal": {"timbre", "timbre fiscal"},
}


protected = [Depends(get_current_user)]

procedures_router = APIRouter(prefix="/procedures", tags=["Procedures"], dependencies=protected)
requests_router = APIRouter(prefix="/requests", tags=["Demandes administratives"], dependencies=protected)
appointments_router = APIRouter(prefix="/appointments", tags=["Rendez-vous"], dependencies=protected)
centers_router = APIRouter(prefix="/centers", tags=["Centres administratifs"], dependencies=protected)
documents_router = APIRouter(prefix="/documents", tags=["Documents"], dependencies=protected)
notifications_router = APIRouter(prefix="/notifications", tags=["Notifications"], dependencies=protected)
admin_router = APIRouter(prefix="/admin", tags=["Admin"])


def notify_user(
    db,
    user_id: int,
    message: str,
    type_: str = "INFO",
    sms: bool = False,
    email: bool = False,
    push: bool = True,
    title: str | None = None,
    request_id: int | None = None,
    appointment_id: int | None = None,
) -> None:
    channels = ["in_app"]
    if push:
        channels.append("push")
    if sms:
        channels.append("sms")
    if email:
        channels.append("email")
    create_notification(
        db,
        user_id,
        title or "IDARATI",
        message,
        type_,
        channels,
        request_id=request_id,
        appointment_id=appointment_id,
    )


def _normalise_text(value: str | None) -> str:
    return (value or "").lower().replace("é", "e").replace("è", "e").replace("ê", "e").replace("à", "a").replace("ô", "o").strip()


def _category_matches_required(category: str | None, required_name: str) -> bool:
    category_key = _normalise_text(category)
    required_key = _normalise_text(required_name)
    if not category_key or not required_key:
        return False
    if category_key in required_key or required_key in category_key:
        return True
    aliases = DOCUMENT_CATEGORY_ALIASES.get(category_key, {category_key})
    return any(alias in required_key for alias in aliases)


def _required_documents(db, demarche_id: int) -> list[RequiredDocument]:
    return (
        db.query(RequiredDocument)
        .filter(RequiredDocument.demarche_id == demarche_id)
        .order_by(RequiredDocument.ordre)
        .all()
    )


def _request_links(db, demande_id: int) -> list[RequestDocument]:
    return (
        db.query(RequestDocument)
        .filter(RequestDocument.demande_id == demande_id)
        .order_by(RequestDocument.id)
        .all()
    )


def _completion_payload(request: Demande, db) -> dict:
    required = _required_documents(db, request.demarche_id)
    links = _request_links(db, request.id)
    linked_by_required = {link.required_document_id: link for link in links if link.required_document_id}
    rows = []
    for required_doc in required:
        link = linked_by_required.get(required_doc.id)
        document = None
        if link:
            document = (
                db.query(CoffreFortDocument)
                .filter(CoffreFortDocument.id == link.document_id)
                .first()
            )
        rows.append(
            {
                "required_document_id": required_doc.id,
                "nom": required_doc.nom,
                "fourni": document is not None,
                "document": {
                    "id": document.id,
                    "nom": document.nom,
                    "categorie": document.categorie,
                    "url": f"/documents/{document.id}/download" if document.url else None,
                }
                if document
                else None,
            }
        )
    total = len(rows)
    provided = sum(1 for item in rows if item["fourni"])
    return {
        "request_id": request.id,
        "complete": total > 0 and provided == total,
        "provided": provided,
        "missing": total - provided,
        "total": total,
        "progress": 1 if total == 0 else provided / total,
        "documents": rows,
    }


def _sync_request_completion(request: Demande, db) -> dict:
    completion = _completion_payload(request, db)
    if completion["complete"]:
        if request.statut in {
            StatutDemande.CREEE,
            StatutDemande.DOCUMENTS_EN_ATTENTE,
        }:
            request.statut = StatutDemande.EN_ATTENTE
    elif request.statut in {StatutDemande.CREEE, StatutDemande.EN_ATTENTE}:
        request.statut = StatutDemande.DOCUMENTS_EN_ATTENTE
    for item in completion["documents"]:
        checklist = (
            db.query(ChecklistItem)
            .filter(ChecklistItem.demande_id == request.id, ChecklistItem.nom == item["nom"])
            .first()
        )
        if checklist:
            checklist.checked = item["fourni"]
    return completion


def _auto_match_required_document(
    request: Demande,
    document: CoffreFortDocument,
    db,
) -> RequiredDocument | None:
    required = _required_documents(db, request.demarche_id)
    used_ids = {
        link.required_document_id
        for link in _request_links(db, request.id)
        if link.required_document_id
    }
    for required_doc in required:
        if required_doc.id in used_ids:
            continue
        if _category_matches_required(document.categorie, required_doc.nom) or _category_matches_required(document.nom, required_doc.nom):
            return required_doc
    return None


def _get_owned_request(request_id: int, current_user: User, db) -> Demande:
    request = (
        db.query(Demande)
        .filter(Demande.id == request_id, Demande.citoyen_id == current_user.id)
        .first()
    )
    if request is None:
        raise HTTPException(status_code=404, detail="Demande introuvable")
    return request


def _get_owned_document(document_id: int, current_user: User, db) -> CoffreFortDocument:
    coffre = db.query(CoffreFort).filter(CoffreFort.citoyen_id == current_user.id).first()
    if coffre is None:
        raise HTTPException(status_code=404, detail="Document introuvable")
    document = (
        db.query(CoffreFortDocument)
        .filter(
            CoffreFortDocument.id == document_id,
            CoffreFortDocument.coffre_fort_id == coffre.id,
        )
        .first()
    )
    if document is None:
        raise HTTPException(status_code=404, detail="Document introuvable")
    return document


def _require_admin(current_user: User = Depends(get_current_user)) -> User:
    role = current_user.role.value if current_user.role else ""
    if role not in {"ADMIN_METIER", "ADMIN_GLOBAL"}:
        raise HTTPException(status_code=403, detail="Acces admin requis")
    return current_user
    db.add(
        Notification(
            user_id=user_id,
            message=message,
            type=type_,
            lu=False,
            sms_sent=sms,
            email_sent=email,
        )
    )    


def _notification_type_for_status(status: StatutDemande) -> str:
    if status == StatutDemande.PRETE:
        return "document_ready"
    if status == StatutDemande.REFUSEE:
        return "request_rejected"
    if status in {StatutDemande.ACCEPTEE, StatutDemande.TERMINEE}:
        return "request_validated"
    return "status_update"


def procedure_to_dict(procedure: Demarche, db) -> dict:
    documents = (
        db.query(RequiredDocument)
        .filter(RequiredDocument.demarche_id == procedure.id)
        .order_by(RequiredDocument.ordre)
        .all()
    )
    steps = (
        db.query(Etape)
        .filter(Etape.demarche_id == procedure.id)
        .order_by(Etape.ordre)
        .all()
    )
    return {
        "id": procedure.id,
        "nom": procedure.nom,
        "categorie": procedure.type or "",
        "type": procedure.type,
        "description": procedure.description or "",
        "documents_requis": [document.nom for document in documents],
        "etapes": [
            {
                "ordre": step.ordre,
                "titre": step.titre,
                "description": step.description or "",
            }
            for step in steps
        ],
        "frais": procedure.frais or "",
        "administration": procedure.administration or "",
        "delai": f"{procedure.delai_traitement or 0} jours",
    }


def _haversine_km(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    radius_km = 6371.0088
    dlat = radians(lat2 - lat1)
    dlng = radians(lng2 - lng1)
    a = (
        sin(dlat / 2) ** 2
        + cos(radians(lat1)) * cos(radians(lat2)) * sin(dlng / 2) ** 2
    )
    return 2 * radius_km * asin(sqrt(a))


def center_to_dict(center: AdministrativeCenter, distance_km: float | None = None) -> dict:
    procedures = []
    if center.demarches_supportees:
        procedures = [
            item.strip()
            for item in center.demarches_supportees.replace(";", ",").split(",")
            if item.strip()
        ]
    return {
        "id": center.id,
        "nom": center.nom,
        "name": center.nom,
        "ville": center.ville,
        "city": center.ville,
        "type_demarche": center.type_demarche,
        "type": center.type_demarche,
        "adresse": center.adresse,
        "address": center.adresse,
        "latitude": center.latitude,
        "longitude": center.longitude,
        "distance_km": round(distance_km if distance_km is not None else (center.distance_km or 0), 2),
        "horaires": center.horaires or "Lundi - Vendredi, 09:00 - 16:00",
        "opening_hours": center.horaires or "Lundi - Vendredi, 09:00 - 16:00",
        "demarches_supportees": procedures,
        "supported_procedures": procedures,
        "telephone": center.telephone,
        "phone": center.telephone,
    }


def request_to_dict(request: Demande, db) -> dict:
    history = (
        db.query(RequestStatusHistory)
        .filter(RequestStatusHistory.demande_id == request.id)
        .order_by(RequestStatusHistory.date_creation)
        .all()
    )
    checklist = (
        db.query(ChecklistItem)
        .filter(ChecklistItem.demande_id == request.id)
        .order_by(ChecklistItem.id)
        .all()
    )
    linked_documents = []
    for link in _request_links(db, request.id):
        document = (
            db.query(CoffreFortDocument)
            .filter(CoffreFortDocument.id == link.document_id)
            .first()
        )
        required_doc = None
        if link.required_document_id:
            required_doc = (
                db.query(RequiredDocument)
                .filter(RequiredDocument.id == link.required_document_id)
                .first()
            )
        if document:
            linked_documents.append(
                {
                    "id": document.id,
                    "nom": document.nom,
                    "categorie": document.categorie,
                    "required_document_id": link.required_document_id,
                    "required_document": required_doc.nom if required_doc else None,
                    "url": f"/documents/{document.id}/download" if document.url else None,
                }
            )
    completion = _completion_payload(request, db)
    return {
        "id": request.id,
        "numero_dossier": request.numero_dossier,
        "citoyen_id": request.citoyen_id,
        "demarche_id": request.demarche_id,
        "centre_id": request.centre_id,
        "statut": request.statut.value if request.statut else None,
        "historique": [
            {
                "date": item.date_creation.date().isoformat()
                if item.date_creation
                else "",
                "label": item.label,
                "statut": item.statut,
            }
            for item in history
        ],
        "checklist": [
            {"id": item.id, "nom": item.nom, "checked": item.checked}
            for item in checklist
        ],
        "documents": linked_documents,
        "completion": completion,
        "retrait_mode": request.retrait_mode,
        "adresse_livraison": request.adresse_livraison,
        "statut_livraison": request.statut_livraison,
    }


def appointment_to_dict(appointment: RendezVous, db) -> dict:
    center = (
        db.query(AdministrativeCenter)
        .filter(AdministrativeCenter.id == appointment.centre_id)
        .first()
    )
    request = None
    if appointment.demande_id:
        request = db.query(Demande).filter(Demande.id == appointment.demande_id).first()
    procedure = None
    if appointment.demarche_id:
        procedure = db.query(Demarche).filter(Demarche.id == appointment.demarche_id).first()
    documents = []
    if appointment.demarche_id:
        documents = [
            document.nom
            for document in db.query(RequiredDocument)
            .filter(RequiredDocument.demarche_id == appointment.demarche_id)
            .order_by(RequiredDocument.ordre)
            .all()
        ]
    return {
        "id": appointment.id,
        "demande_id": appointment.demande_id,
        "demarche_id": appointment.demarche_id,
        "numero_dossier": request.numero_dossier if request else None,
        "procedure": procedure.nom if procedure else "",
        "date": appointment.date.isoformat(),
        "heure": appointment.heure.strftime("%H:%M"),
        "statut": appointment.statut.value,
        "centre": center_to_dict(center) if center else None,
        "documents_a_apporter": documents,
    }


def ensure_slot_available(
    db,
    center_id: int,
    day: date,
    hour: time,
    ignored_appointment_id: Optional[int] = None,
) -> None:
    query = db.query(RendezVous).filter(
        RendezVous.centre_id == center_id,
        RendezVous.date == day,
        RendezVous.heure == hour,
        RendezVous.statut != StatutRDV.ANNULE,
    )
    if ignored_appointment_id:
        query = query.filter(RendezVous.id != ignored_appointment_id)
    if query.first():
        raise HTTPException(status_code=409, detail="Creneau deja reserve")


@procedures_router.get("")
def procedures(
    category: Optional[str] = None,
    db=Depends(get_db),
):
    query = db.query(Demarche)
    if category:
        query = query.filter(Demarche.type.ilike(category))
    return [procedure_to_dict(item, db) for item in query.order_by(Demarche.id).all()]


@procedures_router.get("/search")
def search_procedures(q: str = Query(""), db=Depends(get_db)):
    query = db.query(Demarche)
    if q:
        needle = f"%{q}%"
        query = query.filter(
            (Demarche.nom.ilike(needle))
            | (Demarche.type.ilike(needle))
            | (Demarche.description.ilike(needle))
        )
    return [procedure_to_dict(item, db) for item in query.order_by(Demarche.id).all()]


@procedures_router.get("/{procedure_id}")
def procedure_detail(procedure_id: int, db=Depends(get_db)):
    procedure = db.query(Demarche).filter(Demarche.id == procedure_id).first()
    if procedure is None:
        raise HTTPException(status_code=404, detail="Demarche introuvable")
    return procedure_to_dict(procedure, db)


@procedures_router.get("/{procedure_id}/documents")
def procedure_documents(procedure_id: int, db=Depends(get_db)):
    return procedure_detail(procedure_id, db)["documents_requis"]


@procedures_router.get("/{procedure_id}/steps")
def procedure_steps(procedure_id: int, db=Depends(get_db)):
    return procedure_detail(procedure_id, db)["etapes"]


@requests_router.post("")
def create_request(
    payload: RequestCreate,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    procedure = db.query(Demarche).filter(Demarche.id == payload.demarche_id).first()
    if procedure is None:
        raise HTTPException(status_code=404, detail="Demarche introuvable")
    request = Demande(
        citoyen_id=current_user.id,
        demarche_id=payload.demarche_id,
        centre_id=payload.centre_id,
        statut=StatutDemande.CREEE,
    )
    db.add(request)
    db.flush()
    request.numero_dossier = f"IDA-{datetime.now().year}-{request.id:04d}"
    db.add(
        RequestStatusHistory(
            demande_id=request.id,
            statut=StatutDemande.CREEE.value,
            label="Demande creee",
        )
    )
    required_documents = (
        db.query(RequiredDocument)
        .filter(RequiredDocument.demarche_id == payload.demarche_id)
        .order_by(RequiredDocument.ordre)
        .all()
    )
    for document in required_documents:
        db.add(ChecklistItem(demande_id=request.id, nom=document.nom, checked=False))
    coffre = db.query(CoffreFort).filter(CoffreFort.citoyen_id == current_user.id).first()
    if coffre:
        for document_id in payload.documents:
            document = (
                db.query(CoffreFortDocument)
                .filter(
                    CoffreFortDocument.id == document_id,
                    CoffreFortDocument.coffre_fort_id == coffre.id,
                )
                .first()
            )
            if document is None:
                continue
            required_doc = _auto_match_required_document(request, document, db)
            if required_doc:
                db.add(
                    RequestDocument(
                        demande_id=request.id,
                        document_id=document.id,
                        required_document_id=required_doc.id,
                    )
                )
    completion = _sync_request_completion(request, db)
    db.add(
        RequestStatusHistory(
            demande_id=request.id,
            statut=request.statut.value,
            label=(
                "Documents complets"
                if completion["complete"]
                else "Documents en attente"
            ),
        )
    )
    notify_user(
        db,
        current_user.id,
        (
            f"Votre demande {request.numero_dossier} est complete et prete a soumettre."
            if completion["complete"]
            else f"Votre demande {request.numero_dossier} a ete creee. Ajoutez les documents manquants."
        ),
        "general",
        email=True,
        title="Demande creee",
        request_id=request.id,
    )
    db.commit()
    db.refresh(request)
    return request_to_dict(request, db)


@requests_router.get("")
def requests(current_user: User = Depends(get_current_user), db=Depends(get_db)):
    rows = (
        db.query(Demande)
        .filter(Demande.citoyen_id == current_user.id)
        .order_by(Demande.date_creation.desc())
        .all()
    )
    return [request_to_dict(item, db) for item in rows]


@requests_router.get("/{request_id}")
def request_detail(
    request_id: int,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    request = (
        db.query(Demande)
        .filter(Demande.id == request_id, Demande.citoyen_id == current_user.id)
        .first()
    )
    if request is None:
        raise HTTPException(status_code=404, detail="Demande introuvable")
    return request_to_dict(request, db)


@requests_router.get("/{request_id}/history")
def request_history(request_id: int, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    return request_detail(request_id, current_user, db)["historique"]


@requests_router.get("/{request_id}/required-documents")
def request_required_documents(
    request_id: int,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    request = _get_owned_request(request_id, current_user, db)
    return _completion_payload(request, db)["documents"]


@requests_router.get("/{request_id}/completion")
def request_completion(
    request_id: int,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    request = _get_owned_request(request_id, current_user, db)
    completion = _sync_request_completion(request, db)
    db.commit()
    return completion


@requests_router.post("/{request_id}/submit")
def request_submit(
    request_id: int,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    request = _get_owned_request(request_id, current_user, db)
    completion = _sync_request_completion(request, db)
    if not completion["complete"]:
        raise HTTPException(
            status_code=422,
            detail={
                "message": "Demande incomplete",
                "completion": completion,
            },
        )
    request.statut = StatutDemande.EN_ATTENTE
    db.add(
        RequestStatusHistory(
            demande_id=request.id,
            statut=StatutDemande.EN_ATTENTE.value,
            label="Demande soumise au dashboard admin",
        )
    )
    notify_user(
        db,
        current_user.id,
        f"Votre demande {request.numero_dossier} a ete soumise a l'administration.",
        "status_update",
        email=True,
        title="Demande soumise",
        request_id=request.id,
    )
    db.commit()
    db.refresh(request)
    return request_to_dict(request, db)


@requests_router.put("/{request_id}/status")
def request_status(
    request_id: int,
    statut: str,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    request = db.query(Demande).filter(Demande.id == request_id, Demande.citoyen_id == current_user.id).first()
    if request is None:
        raise HTTPException(status_code=404, detail="Demande introuvable")
    try:
        status_map = {
            "CREEE": StatutDemande.EN_ATTENTE,
            "DOCUMENTS_EN_ATTENTE": StatutDemande.EN_ATTENTE,
            "RDV_CONFIRME": StatutDemande.EN_COURS,
            "EN_TRAITEMENT": StatutDemande.EN_COURS,
            "PRETE": StatutDemande.ACCEPTEE,
            "DOCUMENT_DISPONIBLE": StatutDemande.PRETE,
            "TERMINEE": StatutDemande.ACCEPTEE,
        }
        request.statut = status_map[statut] if statut in status_map else StatutDemande(statut)
    except ValueError as exc:
        raise HTTPException(status_code=422, detail="Statut invalide") from exc
    db.add(RequestStatusHistory(demande_id=request.id, statut=statut, label=f"Statut: {statut}"))
    notify_user(
        db,
        current_user.id,
        f"Votre demande {request.numero_dossier} est maintenant: {statut}",
        "status_update",
        sms=statut == "DOCUMENT_DISPONIBLE",
        email=True,
        title="Statut mis a jour",
        request_id=request.id,
    )
    db.commit()
    db.refresh(request)
    return request_to_dict(request, db)


@requests_router.put("/{request_id}/delivery")
def request_delivery(
    request_id: int,
    payload: DeliveryChoice,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    request = (
        db.query(Demande)
        .filter(Demande.id == request_id, Demande.citoyen_id == current_user.id)
        .first()
    )
    if request is None:
        raise HTTPException(status_code=404, detail="Demande introuvable")
    mode = payload.mode.strip().lower()
    if mode not in {"retrait", "livraison"}:
        raise HTTPException(status_code=422, detail="Mode retrait/livraison invalide")
    if mode == "livraison" and not payload.adresse_livraison:
        raise HTTPException(status_code=422, detail="Adresse de livraison requise")
    request.retrait_mode = mode
    request.adresse_livraison = payload.adresse_livraison
    request.statut_livraison = "CONFIRMEE" if mode == "livraison" else "RETRAIT_AGENCE"
    notify_user(
        db,
        current_user.id,
        (
            "Livraison a domicile confirmee. Confirmation SMS/email simulee."
            if mode == "livraison"
            else "Retrait en agence confirme. Confirmation email simulee."
        ),
        "LIVRAISON",
        sms=mode == "livraison",
        email=True,
    )
    db.commit()
    db.refresh(request)
    return request_to_dict(request, db)


def _pdf_escape(value: str) -> str:
    return value.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")


def _simple_pdf(lines: list[str]) -> bytes:
    content_lines = ["BT", "/F1 11 Tf", "50 790 Td", "14 TL"]
    for line in lines:
        content_lines.append(f"({_pdf_escape(line)}) Tj")
        content_lines.append("T*")
    content_lines.append("ET")
    stream = "\n".join(content_lines).encode("latin-1", errors="replace")
    objects = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>",
        b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
        b"<< /Length " + str(len(stream)).encode() + b" >>\nstream\n" + stream + b"\nendstream",
    ]
    pdf = bytearray(b"%PDF-1.4\n")
    offsets = [0]
    for index, obj in enumerate(objects, start=1):
        offsets.append(len(pdf))
        pdf.extend(f"{index} 0 obj\n".encode())
        pdf.extend(obj)
        pdf.extend(b"\nendobj\n")
    xref = len(pdf)
    pdf.extend(f"xref\n0 {len(objects) + 1}\n0000000000 65535 f \n".encode())
    for offset in offsets[1:]:
        pdf.extend(f"{offset:010d} 00000 n \n".encode())
    pdf.extend(
        f"trailer << /Size {len(objects) + 1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF".encode()
    )
    return bytes(pdf)


@requests_router.get("/{request_id}/pdf")
def request_pdf(
    request_id: int,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    request = (
        db.query(Demande)
        .filter(Demande.id == request_id, Demande.citoyen_id == current_user.id)
        .first()
    )
    if request is None:
        raise HTTPException(status_code=404, detail="Demande introuvable")
    procedure = db.query(Demarche).filter(Demarche.id == request.demarche_id).first()
    center = None
    if request.centre_id:
        center = (
            db.query(AdministrativeCenter)
            .filter(AdministrativeCenter.id == request.centre_id)
            .first()
        )
    appointment = (
        db.query(RendezVous)
        .filter(RendezVous.demande_id == request.id, RendezVous.statut != StatutRDV.ANNULE)
        .order_by(RendezVous.date.desc())
        .first()
    )
    documents = [
        document.nom
        for document in db.query(RequiredDocument)
        .filter(RequiredDocument.demarche_id == request.demarche_id)
        .order_by(RequiredDocument.ordre)
        .all()
    ]
    lines = [
        "IDARATI - Recepisse de demande",
        f"Nom/Prenom: {current_user.nom} {current_user.prenom}",
        f"CIN: {current_user.cin or '-'}",
        f"Numero de dossier: {request.numero_dossier or '-'}",
        f"Service administratif: {procedure.administration if procedure else '-'}",
        f"Demarche: {procedure.nom if procedure else '-'}",
        f"Centre: {center.nom if center else '-'}",
        f"Adresse centre: {center.adresse if center else '-'}",
        f"Date/heure RDV: {appointment.date.isoformat() + ' ' + appointment.heure.strftime('%H:%M') if appointment else '-'}",
        f"Statut: {request.statut.value if request.statut else '-'}",
        f"Retrait/Livraison: {request.retrait_mode or '-'}",
        f"Adresse livraison: {request.adresse_livraison or '-'}",
        "Documents a apporter:",
        *[f"- {document}" for document in documents],
    ]
    filename = f"recepisse-{request.numero_dossier or request.id}.pdf"
    return Response(
        content=_simple_pdf(lines),
        media_type="application/pdf",
        headers={"Content-Disposition": f'attachment; filename="{filename}"'},
    )


@requests_router.put("/{request_id}/checklist/{item_id}")
def update_checklist_item(
    request_id: int,
    item_id: int,
    payload: ChecklistUpdate,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    request_detail(request_id, current_user, db)
    item = db.query(ChecklistItem).filter(ChecklistItem.id == item_id, ChecklistItem.demande_id == request_id).first()
    if item is None:
        raise HTTPException(status_code=404, detail="Checklist introuvable")
    item.checked = payload.checked
    db.commit()
    db.refresh(item)
    return {"id": item.id, "nom": item.nom, "checked": item.checked}


@requests_router.post("/{request_id}/documents")
def request_document(
    request_id: int,
    document_id: int,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    request = _get_owned_request(request_id, current_user, db)
    if request.statut not in MODIFIABLE_REQUEST_STATUSES:
        raise HTTPException(status_code=409, detail="Demande non modifiable")
    document = _get_owned_document(document_id, current_user, db)
    required_doc = _auto_match_required_document(request, document, db)
    if required_doc is None:
        raise HTTPException(
            status_code=422,
            detail="Ce document ne correspond a aucun document requis manquant",
        )
    exists = (
        db.query(RequestDocument)
        .filter(
            RequestDocument.demande_id == request_id,
            RequestDocument.document_id == document_id,
        )
        .first()
    )
    if exists is None:
        db.add(
            RequestDocument(
                demande_id=request_id,
                document_id=document_id,
                required_document_id=required_doc.id,
            )
        )
        completion = _sync_request_completion(request, db)
        notify_user(
            db,
            current_user.id,
            (
                f"Document {document.nom} associe. Votre demande est complete."
                if completion["complete"]
                else f"Document {document.nom} associe a votre demande."
            ),
            "DOCUMENT",
            email=True,
        )
        db.commit()
    db.refresh(request)
    return request_to_dict(request, db)


@requests_router.delete("/{request_id}/documents/{document_id}")
def request_document_remove(
    request_id: int,
    document_id: int,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    request = _get_owned_request(request_id, current_user, db)
    if request.statut not in MODIFIABLE_REQUEST_STATUSES:
        raise HTTPException(status_code=409, detail="Demande non modifiable")
    _get_owned_document(document_id, current_user, db)
    link = (
        db.query(RequestDocument)
        .filter(
            RequestDocument.demande_id == request_id,
            RequestDocument.document_id == document_id,
        )
        .first()
    )
    if link is None:
        raise HTTPException(status_code=404, detail="Association introuvable")
    db.delete(link)
    _sync_request_completion(request, db)
    notify_user(
        db,
        current_user.id,
        f"Document retire de la demande {request.numero_dossier}.",
        "DOCUMENT",
        email=True,
    )
    db.commit()
    db.refresh(request)
    return request_to_dict(request, db)


@appointments_router.get("/slots")
def appointment_slots(center_id: int, day: date, db=Depends(get_db)):
    center = db.query(AdministrativeCenter).filter(AdministrativeCenter.id == center_id).first()
    if center is None:
        raise HTTPException(status_code=404, detail="Centre introuvable")
    reserved = {
        item.heure.strftime("%H:%M")
        for item in db.query(RendezVous)
        .filter(RendezVous.centre_id == center_id, RendezVous.date == day, RendezVous.statut != StatutRDV.ANNULE)
        .all()
    }
    slots = ["09:00", "10:00", "11:00", "14:00", "15:00", "16:00"]
    return [
        {
            "date": day.isoformat(),
            "heure": slot,
            "disponible": slot not in reserved,
            "centre": center_to_dict(center),
        }
        for slot in slots
    ]


@appointments_router.get("")
def appointment_list(
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    rows = (
        db.query(RendezVous)
        .filter(
            RendezVous.citoyen_id == current_user.id,
            RendezVous.statut != StatutRDV.ANNULE,
        )
        .order_by(RendezVous.date, RendezVous.heure)
        .all()
    )
    return [appointment_to_dict(item, db) for item in rows]


@appointments_router.post("")
def appointment_create(
    payload: AppointmentCreate,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    center = db.query(AdministrativeCenter).filter(AdministrativeCenter.id == payload.centre_id).first()
    if center is None:
        raise HTTPException(status_code=404, detail="Centre introuvable")
    ensure_slot_available(db, payload.centre_id, payload.date, payload.heure)
    request = None
    if payload.demande_id:
        request = (
            db.query(Demande)
            .filter(Demande.id == payload.demande_id, Demande.citoyen_id == current_user.id)
            .first()
        )
    if request is None:
        request = Demande(
            citoyen_id=current_user.id,
            demarche_id=payload.demarche_id,
            centre_id=payload.centre_id,
            statut=StatutDemande.EN_COURS,
        )
        db.add(request)
        db.flush()
        request.numero_dossier = f"IDA-{datetime.now().year}-{request.id:04d}"
        db.add(
            RequestStatusHistory(
                demande_id=request.id,
                statut="RDV_CONFIRME",
                label="Rendez-vous confirme",
            )
        )
        required_documents = (
            db.query(RequiredDocument)
            .filter(RequiredDocument.demarche_id == payload.demarche_id)
            .order_by(RequiredDocument.ordre)
            .all()
        )
        for document in required_documents:
            db.add(ChecklistItem(demande_id=request.id, nom=document.nom, checked=False))
    else:
        request.centre_id = payload.centre_id
        request.statut = StatutDemande.EN_COURS
        db.add(
            RequestStatusHistory(
                demande_id=request.id,
                statut="RDV_CONFIRME",
                label="Rendez-vous confirme",
            )
        )
    appointment = RendezVous(
        citoyen_id=current_user.id,
        service_id=1,
        demande_id=request.id,
        demarche_id=payload.demarche_id,
        centre_id=payload.centre_id,
        date=payload.date,
        heure=payload.heure,
        statut=StatutRDV.PLANIFIE,
        localisation=center.adresse,
    )
    db.add(appointment)
    db.flush()
    notify_user(
        db,
        current_user.id,
        "Rendez-vous confirme. Confirmation SMS/email simulee.",
        "appointment_confirmed",
        sms=True,
        email=True,
        title="Rendez-vous confirme",
        request_id=request.id,
        appointment_id=appointment.id,
    )
    notify_user(
        db,
        current_user.id,
        "Rappel: preparez vos documents avant le rendez-vous.",
        "appointment_reminder",
        sms=True,
        title="Rappel de rendez-vous",
        request_id=request.id,
        appointment_id=appointment.id,
    )
    db.commit()
    db.refresh(appointment)
    return appointment_to_dict(appointment, db)


@appointments_router.put("/{appointment_id}")
def appointment_update(appointment_id: int, payload: AppointmentCreate, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    appointment = db.query(RendezVous).filter(RendezVous.id == appointment_id, RendezVous.citoyen_id == current_user.id).first()
    if appointment is None:
        raise HTTPException(status_code=404, detail="Rendez-vous introuvable")
    center = db.query(AdministrativeCenter).filter(AdministrativeCenter.id == payload.centre_id).first()
    if center is None:
        raise HTTPException(status_code=404, detail="Centre introuvable")
    ensure_slot_available(
        db,
        payload.centre_id,
        payload.date,
        payload.heure,
        ignored_appointment_id=appointment.id,
    )
    appointment.demande_id = payload.demande_id
    appointment.demarche_id = payload.demarche_id
    appointment.centre_id = payload.centre_id
    appointment.date = payload.date
    appointment.heure = payload.heure
    appointment.localisation = center.adresse
    if appointment.demande_id:
        request = (
            db.query(Demande)
            .filter(Demande.id == appointment.demande_id, Demande.citoyen_id == current_user.id)
            .first()
        )
        if request:
            request.centre_id = payload.centre_id
            db.add(
                RequestStatusHistory(
                    demande_id=request.id,
                    statut="RDV_MODIFIE",
                    label="Rendez-vous modifie",
                )
            )
    notify_user(
        db,
        current_user.id,
        "Rendez-vous modifie. Confirmation SMS/email simulee.",
        "appointment_confirmed",
        sms=True,
        email=True,
        title="Rendez-vous modifie",
        request_id=appointment.demande_id,
        appointment_id=appointment.id,
    )
    db.commit()
    db.refresh(appointment)
    return appointment_to_dict(appointment, db)


@appointments_router.delete("/{appointment_id}")
def appointment_cancel(appointment_id: int, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    appointment = db.query(RendezVous).filter(RendezVous.id == appointment_id, RendezVous.citoyen_id == current_user.id).first()
    if appointment is None:
        raise HTTPException(status_code=404, detail="Rendez-vous introuvable")
    appointment.statut = StatutRDV.ANNULE
    notify_user(
        db,
        current_user.id,
        "Rendez-vous annule. Confirmation SMS/email simulee.",
        "general",
        sms=True,
        email=True,
        title="Rendez-vous annule",
        request_id=appointment.demande_id,
        appointment_id=appointment.id,
    )
    db.commit()
    return {"id": appointment.id, "statut": appointment.statut.value}


@centers_router.get("")
def centers(
    ville: Optional[str] = None,
    city: Optional[str] = None,
    type_demarche: Optional[str] = None,
    procedure_type: Optional[str] = None,
    db=Depends(get_db),
):
    effective_city = city or ville
    effective_type = procedure_type or type_demarche
    query = db.query(AdministrativeCenter)
    if effective_city:
        query = query.filter(AdministrativeCenter.ville.ilike(effective_city))
    if effective_type:
        query = query.filter(AdministrativeCenter.type_demarche.ilike(effective_type))
    return [
        center_to_dict(item)
        for item in query.order_by(AdministrativeCenter.ville, AdministrativeCenter.nom).all()
    ]


@centers_router.get("/nearby")
def nearby_centers(
    lat: Optional[float] = None,
    lng: Optional[float] = None,
    ville: Optional[str] = None,
    city: Optional[str] = None,
    type_demarche: Optional[str] = None,
    procedure_type: Optional[str] = None,
    db=Depends(get_db),
):
    effective_city = city or ville
    effective_type = procedure_type or type_demarche
    query = db.query(AdministrativeCenter)
    if effective_city:
        query = query.filter(AdministrativeCenter.ville.ilike(effective_city))
    if effective_type:
        query = query.filter(AdministrativeCenter.type_demarche.ilike(effective_type))
    rows = query.all()
    enriched = []
    for item in rows:
        distance = None
        if lat is not None and lng is not None and item.latitude is not None and item.longitude is not None:
            distance = _haversine_km(lat, lng, item.latitude, item.longitude)
        enriched.append((item, distance if distance is not None else item.distance_km or 999999))
    enriched.sort(key=lambda pair: pair[1])
    return [center_to_dict(item, distance) for item, distance in enriched]


@centers_router.get("/by-city")
def centers_by_city(city: Optional[str] = None, ville: Optional[str] = None, db=Depends(get_db)):
    return centers(city=city or ville, db=db)


@centers_router.get("/{center_id}")
def center_detail(center_id: int, db=Depends(get_db)):
    center = db.query(AdministrativeCenter).filter(AdministrativeCenter.id == center_id).first()
    if center is None:
        raise HTTPException(status_code=404, detail="Centre introuvable")
    return center_to_dict(center)


@documents_router.post("")
def document_create(payload: DocumentCreate, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    coffre = db.query(CoffreFort).filter(CoffreFort.citoyen_id == current_user.id).first()
    if coffre is None:
        coffre = CoffreFort(citoyen_id=current_user.id)
        db.add(coffre)
        db.flush()
    document = CoffreFortDocument(coffre_fort_id=coffre.id, nom=payload.nom, type=payload.type, url=payload.url, valide=True)
    db.add(document)
    db.commit()
    db.refresh(document)
    return {"id": document.id, "nom": document.nom, "type": document.type, "url": document.url}


@documents_router.post("/upload")
async def document_upload(
    file: UploadFile = File(...),
    categorie: str = "general",
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    coffre = db.query(CoffreFort).filter(CoffreFort.citoyen_id == current_user.id).first()
    if coffre is None:
        coffre = CoffreFort(citoyen_id=current_user.id)
        db.add(coffre)
        db.flush()
    suffix = Path(file.filename or "document").suffix.lower()
    if suffix not in ALLOWED_EXTENSIONS:
        raise HTTPException(status_code=422, detail="Format non accepte")
    if file.content_type not in ALLOWED_CONTENT_TYPES:
        raise HTTPException(status_code=422, detail="Type de fichier non accepte")
    duplicate = (
        db.query(CoffreFortDocument)
        .filter(
            CoffreFortDocument.coffre_fort_id == coffre.id,
            CoffreFortDocument.nom == (file.filename or "Document"),
            CoffreFortDocument.categorie == categorie,
        )
        .first()
    )
    if duplicate:
        raise HTTPException(status_code=409, detail="Document deja existant")
    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    stored_name = f"{current_user.id}-{uuid4().hex}{suffix}"
    target = UPLOAD_DIR / stored_name
    content = await file.read()
    if len(content) > MAX_UPLOAD_BYTES:
        raise HTTPException(status_code=413, detail="Fichier trop grand")
    target.write_bytes(content)
    document = CoffreFortDocument(
        coffre_fort_id=coffre.id,
        nom=file.filename or "Document",
        type=file.content_type or "application/octet-stream",
        url=str(target),
        taille=len(content),
        categorie=categorie,
        valide=True,
    )
    db.add(document)
    db.commit()
    db.refresh(document)
    return {
        "id": document.id,
        "nom": document.nom,
        "type": document.type,
        "url": f"/documents/{document.id}/download",
        "taille": document.taille,
        "categorie": document.categorie,
    }


@documents_router.get("")
def documents(current_user: User = Depends(get_current_user), db=Depends(get_db)):
    coffre = db.query(CoffreFort).filter(CoffreFort.citoyen_id == current_user.id).first()
    if coffre is None:
        return []
    rows = db.query(CoffreFortDocument).filter(CoffreFortDocument.coffre_fort_id == coffre.id).order_by(CoffreFortDocument.date_upload.desc()).all()
    return [
        {
            "id": item.id,
            "nom": item.nom,
            "type": item.type,
            "url": f"/documents/{item.id}/download" if item.url else None,
            "taille": item.taille,
            "categorie": item.categorie,
        }
        for item in rows
    ]


@documents_router.get("/{document_id}")
def document_detail(document_id: int, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    document = _get_owned_document(document_id, current_user, db)
    linked_requests = (
        db.query(RequestDocument)
        .filter(RequestDocument.document_id == document.id)
        .all()
    )
    return {
        "id": document.id,
        "nom": document.nom,
        "type": document.type,
        "url": f"/documents/{document.id}/download" if document.url else None,
        "taille": document.taille,
        "categorie": document.categorie,
        "date_upload": document.date_upload.isoformat() if document.date_upload else None,
        "linked_requests": [link.demande_id for link in linked_requests],
    }


@documents_router.get("/{document_id}/download")
def document_download(document_id: int, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    document = _get_owned_document(document_id, current_user, db)
    if not document.url:
        raise HTTPException(status_code=404, detail="Document introuvable")
    path = Path(document.url)
    if not path.exists():
        raise HTTPException(status_code=404, detail="Fichier introuvable")
    return FileResponse(path, media_type=document.type or "application/octet-stream", filename=document.nom)


@documents_router.delete("/{document_id}")
def document_delete(document_id: int, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    coffre = db.query(CoffreFort).filter(CoffreFort.citoyen_id == current_user.id).first()
    if coffre is None:
        raise HTTPException(status_code=404, detail="Document introuvable")
    document = db.query(CoffreFortDocument).filter(CoffreFortDocument.id == document_id, CoffreFortDocument.coffre_fort_id == coffre.id).first()
    if document is None:
        raise HTTPException(status_code=404, detail="Document introuvable")
    linked = db.query(RequestDocument).filter(RequestDocument.document_id == document.id).first()
    if linked:
        request = db.query(Demande).filter(Demande.id == linked.demande_id).first()
        if request and request.statut not in MODIFIABLE_REQUEST_STATUSES:
            raise HTTPException(
                status_code=409,
                detail="Document lie a une demande deja soumise",
            )
        db.query(RequestDocument).filter(RequestDocument.document_id == document.id).delete()
    if document.url:
        path = Path(document.url)
        if path.exists():
            path.unlink()
    db.delete(document)
    db.commit()
    return {"message": "Document supprime"}


@admin_router.get("/requests")
def admin_requests(
    admin: User = Depends(_require_admin),
    db=Depends(get_db),
):
    rows = (
        db.query(Demande)
        .filter(Demande.statut.in_([StatutDemande.EN_ATTENTE, StatutDemande.EN_COURS, StatutDemande.EN_TRAITEMENT, StatutDemande.PRETE, StatutDemande.TERMINEE, StatutDemande.ACCEPTEE, StatutDemande.REFUSEE]))
        .order_by(Demande.date_creation.desc())
        .all()
    )
    return [request_to_dict(item, db) for item in rows]


@admin_router.get("/requests/{request_id}")
def admin_request_detail(
    request_id: int,
    admin: User = Depends(_require_admin),
    db=Depends(get_db),
):
    request = db.query(Demande).filter(Demande.id == request_id).first()
    if request is None:
        raise HTTPException(status_code=404, detail="Demande introuvable")
    return request_to_dict(request, db)


@admin_router.get("/requests/{request_id}/documents")
def admin_request_documents(
    request_id: int,
    admin: User = Depends(_require_admin),
    db=Depends(get_db),
):
    request = db.query(Demande).filter(Demande.id == request_id).first()
    if request is None:
        raise HTTPException(status_code=404, detail="Demande introuvable")
    return request_to_dict(request, db)["documents"]


@admin_router.put("/requests/{request_id}/status")
def admin_request_status(
    request_id: int,
    payload: AdminStatusUpdate,
    admin: User = Depends(_require_admin),
    db=Depends(get_db),
):
    request = db.query(Demande).filter(Demande.id == request_id).first()
    if request is None:
        raise HTTPException(status_code=404, detail="Demande introuvable")
    try:
        new_status = StatutDemande(payload.statut)
    except ValueError as exc:
        raise HTTPException(status_code=422, detail="Statut invalide") from exc
    request.statut = new_status
    label = payload.commentaire or f"Statut admin: {new_status.value}"
    db.add(
        RequestStatusHistory(
            demande_id=request.id,
            statut=new_status.value,
            label=label,
        )
    )
    notify_user(
        db,
        request.citoyen_id,
        f"Le statut de votre demande {request.numero_dossier} est maintenant: {new_status.value}",
        _notification_type_for_status(new_status),
        sms=new_status in {StatutDemande.PRETE, StatutDemande.TERMINEE},
        email=True,
        title="Statut de demande",
        request_id=request.id,
    )
    db.commit()
    db.refresh(request)
    return request_to_dict(request, db)


@notifications_router.get("")
def notifications(current_user: User = Depends(get_current_user), db=Depends(get_db)):
    rows = (
        db.query(Notification)
        .filter(Notification.user_id == current_user.id)
        .order_by(Notification.date_envoi.desc())
        .all()
    )
    return [notification_to_dict(item) for item in rows]


@notifications_router.put("/read-all")
def notifications_read_all(current_user: User = Depends(get_current_user), db=Depends(get_db)):
    rows = (
        db.query(Notification)
        .filter(Notification.user_id == current_user.id, Notification.lu.is_(False))
        .all()
    )
    for item in rows:
        item.lu = True
    db.commit()
    return {"updated": len(rows)}


@notifications_router.post("/test")
def notification_test(
    payload: TestNotificationPayload,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    notification = create_notification(
        db,
        current_user.id,
        payload.titre,
        payload.message,
        "general",
        ["in_app", "push", "sms", "email"],
    )
    db.commit()
    db.refresh(notification)
    return notification_to_dict(notification)


@notifications_router.post("/device-token")
def notification_device_token(
    payload: DeviceTokenPayload,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    current_user.fcm_token = payload.token.strip()
    current_user.push_platform = payload.platform.strip().lower()
    db.commit()
    return {"registered": True, "platform": current_user.push_platform}


@notifications_router.post("/reminders/run")
def notification_run_reminders(
    current_user: User = Depends(_require_admin),
    db=Depends(get_db),
):
    created = create_appointment_reminders(db)
    delivered = deliver_due_reminders(db)
    return {"created": len(created), "delivered": len(delivered)}


@notifications_router.put("/{notification_id}/read")
def notification_read(notification_id: int, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    notification = db.query(Notification).filter(Notification.id == notification_id, Notification.user_id == current_user.id).first()
    if notification is None:
        raise HTTPException(status_code=404, detail="Notification introuvable")
    notification.lu = True
    db.commit()
    db.refresh(notification)
    return notification_to_dict(notification)
