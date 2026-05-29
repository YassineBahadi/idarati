from datetime import date
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session

from app.database import SessionLocal
from app.models.demande import Demande, StatutDemande
from app.models.demarche import Demarche
from app.models.document import Document
from app.models.etape import Etape
from app.models.notification import Notification
from app.models.rendez_vous import RendezVous, StatutRDV
from app.models.required_document import RequiredDocument
from app.models.request_status_history import RequestStatusHistory
from app.models.user import User, UserRole
from app.routers.auth import get_current_user

# ============================================================
# ROUTER ADMIN MÉTIER — IDARATI
# ============================================================

router = APIRouter(prefix="/admin-metier", tags=["Admin Métier"])


# ---- Dépendance DB ----
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


# ---- Vérification rôle admin métier ----
def require_admin_metier(
    current_user: User = Depends(get_current_user),
) -> User:
    role = current_user.role.value if current_user.role else ""
    if role not in {"ADMIN_METIER", "ADMIN_GLOBAL"}:
        raise HTTPException(status_code=403, detail="Accès réservé aux agents administratifs")
    return current_user


# ============================================================
# MODÈLES PYDANTIC
# ============================================================

class StatutUpdate(BaseModel):
    statut: str
    note: Optional[str] = None


class NotificationCreate(BaseModel):
    citoyen_id: int
    message: str
    type: str = "INFO"

class CorrectionRequest(BaseModel):
    citoyen_id: int
    demande_id: int
    message: str
    type_correction: str = "document_manquant"
    documents_concernes: Optional[list[str]] = []
    delai_jours: int = 5


class EtapeCreate(BaseModel):
    titre: str
    description: Optional[str] = None
    ordre: int


class EtapeUpdate(BaseModel):
    titre: Optional[str] = None
    description: Optional[str] = None
    ordre: Optional[int] = None


class PresenceUpdate(BaseModel):
    rdv_id: int
    statut: str  # "PRESENT" ou "ABSENT"


# ============================================================
# BFE01 — CONSULTER LES RENDEZ-VOUS PROGRAMMÉS
# ============================================================

@router.get("/rendez-vous")
def get_rendez_vous(
    date_rdv: Optional[date] = None,
    statut: Optional[str] = None,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Consulter tous les rendez-vous programmés"""
    query = db.query(RendezVous)

    if admin.service_id:
        query = query.filter(RendezVous.service_id == admin.service_id)

    if date_rdv:
        query = query.filter(RendezVous.date == date_rdv)

    if statut:
        try:
            query = query.filter(RendezVous.statut == StatutRDV[statut])
        except KeyError:
            raise HTTPException(status_code=422, detail="Statut invalide")

    rdvs = query.order_by(RendezVous.date, RendezVous.heure).all()

    result = []
    for rdv in rdvs:
        citoyen = db.query(User).filter(User.id == rdv.citoyen_id).first()
        demarche = db.query(Demarche).filter(Demarche.id == rdv.demarche_id).first()
        result.append({
            "id": rdv.id,
            "citoyen_id": rdv.citoyen_id,
            "citoyen": f"{citoyen.prenom} {citoyen.nom}" if citoyen else "Inconnu",
            "cin": citoyen.cin if citoyen else None,
            "telephone": citoyen.telephone if citoyen else None,
            "demarche": demarche.nom if demarche else "Inconnue",
            "date": rdv.date.isoformat(),
            "heure": rdv.heure.strftime("%H:%M"),
            "statut": rdv.statut.value,
            "localisation": rdv.localisation,
        })

    return result


# ============================================================
# BFE02 — VALIDER LA PRÉSENCE DU CITOYEN
# ============================================================

@router.put("/rendez-vous/{rdv_id}/presence")
def valider_presence(
    rdv_id: int,
    payload: PresenceUpdate,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Valider ou marquer l'absence d'un citoyen"""
    rdv = db.query(RendezVous).filter(RendezVous.id == rdv_id).first()
    if rdv is None:
        raise HTTPException(status_code=404, detail="Rendez-vous introuvable")

    statut_map = {
        "PRESENT": StatutRDV.TERMINE,
        "ABSENT":  StatutRDV.ANNULE,
    }
    nouveau_statut = statut_map.get(payload.statut.upper())
    if nouveau_statut is None:
        raise HTTPException(status_code=422, detail="Statut invalide. Utilisez PRESENT ou ABSENT")

    rdv.statut = nouveau_statut
    db.commit()
    db.refresh(rdv)

    citoyen = db.query(User).filter(User.id == rdv.citoyen_id).first()

    # Notifier le citoyen si absent
    if payload.statut.upper() == "ABSENT" and citoyen:
        notif = Notification(
            user_id=citoyen.id,
            message="Vous étiez absent à votre rendez-vous. Veuillez replanifier.",
            type="ABSENCE",
            lu=False,
        )
        db.add(notif)
        db.commit()

    return {
        "message": f"Présence mise à jour : {payload.statut}",
        "rdv_id": rdv_id,
        "statut": rdv.statut.value,
    }


# ============================================================
# BFE03 — GÉRER LES ABSENCES
# ============================================================

@router.get("/absences")
def get_absences(
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Lister tous les rendez-vous avec absence (ANNULE)"""
    rdvs = (
        db.query(RendezVous)
        .filter(RendezVous.statut == StatutRDV.ANNULE)
        .order_by(RendezVous.date.desc())
        .all()
    )

    result = []
    for rdv in rdvs:
        citoyen = db.query(User).filter(User.id == rdv.citoyen_id).first()
        demarche = db.query(Demarche).filter(Demarche.id == rdv.demarche_id).first()
        result.append({
            "id": rdv.id,
            "citoyen": f"{citoyen.prenom} {citoyen.nom}" if citoyen else "Inconnu",
            "cin": citoyen.cin if citoyen else None,
            "telephone": citoyen.telephone if citoyen else None,
            "demarche": demarche.nom if demarche else "Inconnue",
            "date": rdv.date.isoformat(),
            "heure": rdv.heure.strftime("%H:%M"),
        })

    return result


@router.post("/absences/{rdv_id}/replanifier")
def replanifier_rdv(
    rdv_id: int,
    nouvelle_date: date,
    nouvelle_heure: str,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Replanifier un rendez-vous absent"""
    rdv = db.query(RendezVous).filter(RendezVous.id == rdv_id).first()
    if rdv is None:
        raise HTTPException(status_code=404, detail="Rendez-vous introuvable")

    from datetime import time as time_type
    h, m = nouvelle_heure.split(":")
    rdv.date = nouvelle_date
    rdv.heure = time_type(int(h), int(m))
    rdv.statut = StatutRDV.PLANIFIE
    db.commit()

    citoyen = db.query(User).filter(User.id == rdv.citoyen_id).first()
    if citoyen:
        notif = Notification(
            user_id=citoyen.id,
            message=f"Votre rendez-vous a été replanifié au {nouvelle_date} à {nouvelle_heure}.",
            type="RDV",
            lu=False,
        )
        db.add(notif)
        db.commit()

    return {"message": "Rendez-vous replanifié avec succès", "rdv_id": rdv_id}


# ============================================================
# BFE04 — DÉFINIR LES ÉTAPES D'UNE DÉMARCHE
# ============================================================

@router.get("/demarches")
def get_demarches(
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Lister toutes les démarches"""
    demarches = db.query(Demarche).all()
    result = []
    for d in demarches:
        etapes = db.query(Etape).filter(Etape.demarche_id == d.id).order_by(Etape.ordre).all()
        docs = db.query(RequiredDocument).filter(RequiredDocument.demarche_id == d.id).all()
        result.append({
            "id": d.id,
            "nom": d.nom,
            "description": d.description,
            "type": d.type,
            "administration": d.administration,
            "etapes": [
                {"id": e.id, "ordre": e.ordre, "titre": e.titre, "description": e.description}
                for e in etapes
            ],
            "documents_requis": [{"id": doc.id, "nom": doc.nom, "ordre": doc.ordre} for doc in docs],
        })
    return result


@router.post("/demarches/{demarche_id}/etapes")
def ajouter_etape(
    demarche_id: int,
    payload: EtapeCreate,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Ajouter une étape à une démarche"""
    demarche = db.query(Demarche).filter(Demarche.id == demarche_id).first()
    if demarche is None:
        raise HTTPException(status_code=404, detail="Démarche introuvable")

    etape = Etape(
        demarche_id=demarche_id,
        titre=payload.titre,
        description=payload.description,
        ordre=payload.ordre,
    )
    db.add(etape)
    db.commit()
    db.refresh(etape)
    return {"message": "Étape ajoutée", "etape_id": etape.id}


@router.put("/demarches/{demarche_id}/etapes/{etape_id}")
def modifier_etape(
    demarche_id: int,
    etape_id: int,
    payload: EtapeUpdate,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Modifier une étape d'une démarche"""
    etape = db.query(Etape).filter(
        Etape.id == etape_id,
        Etape.demarche_id == demarche_id,
    ).first()
    if etape is None:
        raise HTTPException(status_code=404, detail="Étape introuvable")

    if payload.titre is not None:
        etape.titre = payload.titre
    if payload.description is not None:
        etape.description = payload.description
    if payload.ordre is not None:
        etape.ordre = payload.ordre

    db.commit()
    db.refresh(etape)
    return {"message": "Étape mise à jour", "etape": {
        "id": etape.id, "titre": etape.titre,
        "description": etape.description, "ordre": etape.ordre,
    }}


@router.delete("/demarches/{demarche_id}/etapes/{etape_id}")
def supprimer_etape(
    demarche_id: int,
    etape_id: int,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Supprimer une étape d'une démarche"""
    etape = db.query(Etape).filter(
        Etape.id == etape_id,
        Etape.demarche_id == demarche_id,
    ).first()
    if etape is None:
        raise HTTPException(status_code=404, detail="Étape introuvable")

    db.delete(etape)
    db.commit()
    return {"message": "Étape supprimée"}


# ============================================================
# BFE05 — ACCÉDER AUX DOSSIERS DES CITOYENS
# ============================================================

@router.get("/dossiers")
def get_dossiers(
    statut: Optional[str] = None,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Lister tous les dossiers des citoyens"""
    query = db.query(Demande)

    if statut:
        try:
            query = query.filter(Demande.statut == StatutDemande[statut])
        except KeyError:
            raise HTTPException(status_code=422, detail="Statut invalide")

    dossiers = query.order_by(Demande.date_creation.desc()).all()

    result = []
    for d in dossiers:
        citoyen = db.query(User).filter(User.id == d.citoyen_id).first()
        demarche = db.query(Demarche).filter(Demarche.id == d.demarche_id).first()
        documents = db.query(Document).filter(Document.demande_id == d.id).all()
        result.append({
            "id": d.id,
            "citoyen_id": d.citoyen_id,  
            "numero_dossier": d.numero_dossier,
            "citoyen": f"{citoyen.prenom} {citoyen.nom}" if citoyen else "Inconnu",
            "cin": citoyen.cin if citoyen else None,
            "telephone": citoyen.telephone if citoyen else None,
            "demarche": demarche.nom if demarche else "Inconnue",
            "statut": d.statut.value,
            "date_creation": d.date_creation.isoformat() if d.date_creation else None,
            "nb_documents": len(documents),
            "documents_valides": sum(1 for doc in documents if doc.valide),
        })

    return result


@router.get("/dossiers/{dossier_id}")
def get_dossier_detail(
    dossier_id: int,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Voir le détail d'un dossier citoyen"""
    dossier = db.query(Demande).filter(Demande.id == dossier_id).first()
    if dossier is None:
        raise HTTPException(status_code=404, detail="Dossier introuvable")

    citoyen = db.query(User).filter(User.id == dossier.citoyen_id).first()
    demarche = db.query(Demarche).filter(Demarche.id == dossier.demarche_id).first()
    documents = db.query(Document).filter(Document.demande_id == dossier.id).all()
    historique = (
        db.query(RequestStatusHistory)
        .filter(RequestStatusHistory.demande_id == dossier.id)
        .order_by(RequestStatusHistory.date_creation)
        .all()
    )

    return {
        "id": dossier.id,
        "numero_dossier": dossier.numero_dossier,
        "statut": dossier.statut.value,
        "date_creation": dossier.date_creation.isoformat() if dossier.date_creation else None,
        "citoyen": {
            "id": citoyen.id if citoyen else None,
            "nom": f"{citoyen.prenom} {citoyen.nom}" if citoyen else "Inconnu",
            "cin": citoyen.cin if citoyen else None,
            "telephone": citoyen.telephone if citoyen else None,
            "email": citoyen.email if citoyen else None,
        },
        "demarche": {
            "id": demarche.id if demarche else None,
            "nom": demarche.nom if demarche else "Inconnue",
        },
        "documents": [
            {
                "id": doc.id,
                "nom": doc.nom,
                "type": doc.type,
                "valide": doc.valide,
                "url": doc.url,
            }
            for doc in documents
        ],
        "historique": [
            {
                "date": h.date_creation.isoformat() if h.date_creation else None,
                "statut": h.statut,
                "label": h.label,
            }
            for h in historique
        ],
    }


# ============================================================
# BFE06 — VÉRIFIER LES DOCUMENTS SOUMIS
# ============================================================

@router.put("/dossiers/{dossier_id}/documents/{document_id}/valider")
def valider_document(
    dossier_id: int,
    document_id: int,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Valider un document soumis par un citoyen"""
    document = db.query(Document).filter(
        Document.id == document_id,
        Document.demande_id == dossier_id,
    ).first()
    if document is None:
        raise HTTPException(status_code=404, detail="Document introuvable")

    document.valide = True
    db.commit()
    return {"message": f"Document '{document.nom}' validé", "document_id": document_id}


@router.put("/dossiers/{dossier_id}/documents/{document_id}/rejeter")
def rejeter_document(
    dossier_id: int,
    document_id: int,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Rejeter un document soumis par un citoyen"""
    document = db.query(Document).filter(
        Document.id == document_id,
        Document.demande_id == dossier_id,
    ).first()
    if document is None:
        raise HTTPException(status_code=404, detail="Document introuvable")

    document.valide = False
    db.commit()
    return {"message": f"Document '{document.nom}' rejeté", "document_id": document_id}


# ============================================================
# BFE07 — METTRE À JOUR LE STATUT DES DEMANDES
# ============================================================

@router.put("/dossiers/{dossier_id}/statut")
def update_statut_demande(
    dossier_id: int,
    payload: StatutUpdate,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Mettre à jour le statut d'une demande"""
    dossier = db.query(Demande).filter(Demande.id == dossier_id).first()
    if dossier is None:
        raise HTTPException(status_code=404, detail="Dossier introuvable")

    try:
        nouveau_statut = StatutDemande[payload.statut]
    except KeyError:
        raise HTTPException(
            status_code=422,
            detail=f"Statut invalide. Valeurs possibles : {[s.value for s in StatutDemande]}",
        )

    dossier.statut = nouveau_statut
    label = payload.note or f"Statut mis à jour par l'agent : {nouveau_statut.value}"

    db.add(RequestStatusHistory(
        demande_id=dossier.id,
        statut=nouveau_statut.value,
        label=label,
    ))

    # Notifier le citoyen
    notif = Notification(
        user_id=dossier.citoyen_id,
        message=f"Le statut de votre dossier {dossier.numero_dossier} est maintenant : {nouveau_statut.value}",
        type="STATUT",
        lu=False,
    )
    db.add(notif)
    db.commit()
    db.refresh(dossier)

    return {
        "message": "Statut mis à jour",
        "dossier_id": dossier_id,
        "nouveau_statut": nouveau_statut.value,
    }


# ============================================================
# BFE08 — ENVOYER DES NOTIFICATIONS AUX CITOYENS
# ============================================================

@router.post("/notifications")
def envoyer_notification(
    payload: NotificationCreate,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    from app.models.demande import Demande
    dossier = db.query(Demande).filter(Demande.id == payload.dossier_id).first()
    if dossier is None:
        raise HTTPException(status_code=404, detail="Dossier introuvable")
    
    citoyen = db.query(User).filter(User.id == dossier.citoyen_id).first()
    if citoyen is None:
        raise HTTPException(status_code=404, detail="Citoyen introuvable")

    notif = Notification(
        user_id=citoyen.id,
        message=payload.message,
        type=payload.type,
        lu=False,
    )
    db.add(notif)
    db.commit()
    db.refresh(notif)

    return {
        "message": f"Notification envoyée à {citoyen.prenom} {citoyen.nom}",
        "notification_id": notif.id,
    }

@router.get("/notifications")
def get_notifications_envoyees(
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Voir toutes les notifications envoyées"""
    notifs = db.query(Notification).order_by(Notification.date_envoi.desc()).all()
    result = []
    for n in notifs:
        citoyen = db.query(User).filter(User.id == n.user_id).first()
        result.append({
            "id": n.id,
            "citoyen": f"{citoyen.prenom} {citoyen.nom}" if citoyen else "Inconnu",
            "message": n.message,
            "type": n.type,
            "lu": n.lu,
            "date_envoi": n.date_envoi.isoformat() if n.date_envoi else None,
        })
    return result


# ============================================================
# BFE09 — DEMANDER DES CORRECTIONS DE DOSSIER
# ============================================================

@router.post("/corrections")
def demander_correction(
    payload: CorrectionRequest,
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Demander une correction de dossier au citoyen"""
    dossier = db.query(Demande).filter(Demande.id == payload.demande_id).first()
    if dossier is None:
        raise HTTPException(status_code=404, detail="Dossier introuvable")

    citoyen = db.query(User).filter(User.id == payload.citoyen_id).first()
    if citoyen is None:
        raise HTTPException(status_code=404, detail="Citoyen introuvable")

    # Changer le statut du dossier
    dossier.statut = StatutDemande.DOCUMENTS_EN_ATTENTE
    db.add(RequestStatusHistory(
        demande_id=dossier.id,
        statut="DOCUMENTS_EN_ATTENTE",
        label=f"Correction demandée : {payload.type_correction}",
    ))

    # Envoyer une notification
    docs_str = ", ".join(payload.documents_concernes) if payload.documents_concernes else ""
    message_complet = (
        f"{payload.message}"
        + (f" Documents concernés : {docs_str}." if docs_str else "")
        + f" Délai accordé : {payload.delai_jours} jours."
    )

    notif = Notification(
        user_id=payload.citoyen_id,
        message=message_complet,
        type="CORRECTION",
        lu=False,
    )
    db.add(notif)
    db.commit()

    return {
        "message": f"Demande de correction envoyée à {citoyen.prenom} {citoyen.nom}",
        "dossier_id": dossier.id,
        "statut": dossier.statut.value,
    }


# ============================================================
# STATISTIQUES DASHBOARD
# ============================================================

@router.get("/stats")
def get_stats(
    admin: User = Depends(require_admin_metier),
    db: Session = Depends(get_db),
):
    """Statistiques pour le tableau de bord"""
    today = date.today()

    rdv_today = db.query(RendezVous).filter(RendezVous.date == today).count()
    rdv_presents = db.query(RendezVous).filter(
        RendezVous.date == today,
        RendezVous.statut == StatutRDV.TERMINE,
    ).count()
    rdv_absents = db.query(RendezVous).filter(
        RendezVous.date == today,
        RendezVous.statut == StatutRDV.ANNULE,
    ).count()

    dossiers_en_attente = db.query(Demande).filter(
        Demande.statut == StatutDemande.EN_ATTENTE
    ).count()
    dossiers_traites = db.query(Demande).filter(
        Demande.statut.in_([StatutDemande.ACCEPTEE, StatutDemande.TERMINEE])
    ).count()

    return {
        "rdv_total": rdv_today,
        "rdv_presents": rdv_presents,
        "rdv_absents": rdv_absents,
        "rdv_en_attente": rdv_today - rdv_presents - rdv_absents,
        "dossiers_en_attente": dossiers_en_attente,
        "dossiers_traites": dossiers_traites,
        "notifications_envoyees": db.query(Notification).count(),
    }