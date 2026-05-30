from collections import Counter

from sqlalchemy import func

from app.models.administrative_center import AdministrativeCenter
from app.models.coffre_fort import CoffreFort, CoffreFortDocument
from app.models.demande import Demande
from app.models.demarche import Demarche
from app.models.rendez_vous import RendezVous, StatutRDV
from app.models.suggestion import Suggestion
from app.models.user import User


def suggestion_to_dict(suggestion: Suggestion) -> dict:
    demarche = suggestion.demarche
    return {
        "id": suggestion.id,
        "procedure_id": suggestion.demarche_id,
        "demarche_id": suggestion.demarche_id,
        "title": suggestion.title,
        "description": suggestion.description or "",
        "reason": suggestion.reason or "",
        "priority": suggestion.priority,
        "type": suggestion.type,
        "is_read": suggestion.is_read,
        "icon": _icon_for(suggestion.type, demarche.nom if demarche else suggestion.title),
        "procedure": {
            "id": demarche.id,
            "nom": demarche.nom,
            "categorie": demarche.type or "",
            "description": demarche.description or "",
        }
        if demarche
        else None,
        "created_at": suggestion.created_at.isoformat() if suggestion.created_at else None,
        "updated_at": suggestion.updated_at.isoformat() if suggestion.updated_at else None,
    }


def refresh_user_suggestions(db, user: User) -> list[Suggestion]:
    rows = _build_candidates(db, user)
    db.query(Suggestion).filter(Suggestion.user_id == user.id).delete()
    suggestions = [
        Suggestion(
            user_id=user.id,
            demarche_id=row.get("demarche_id"),
            title=row["title"],
            description=row.get("description", ""),
            reason=row.get("reason", ""),
            priority=row.get("priority", 0),
            type=row.get("type", "procedure"),
        )
        for row in _dedupe(rows)
    ]
    db.add_all(suggestions)
    db.commit()
    for suggestion in suggestions:
        db.refresh(suggestion)
    return suggestions


def get_user_suggestions(db, user: User) -> list[Suggestion]:
    suggestions = (
        db.query(Suggestion)
        .filter(Suggestion.user_id == user.id)
        .order_by(Suggestion.priority.desc(), Suggestion.created_at.desc())
        .limit(8)
        .all()
    )
    if suggestions:
        return suggestions
    return refresh_user_suggestions(db, user)


def frequent_suggestions(db, user: User, limit: int = 6) -> list[dict]:
    counts = (
        db.query(Demarche, func.count(Demande.id).label("usage_count"))
        .join(Demande, Demande.demarche_id == Demarche.id)
        .group_by(Demarche.id)
        .order_by(func.count(Demande.id).desc(), Demarche.id.asc())
        .limit(limit)
        .all()
    )
    if not counts:
        counts = [(item, 0) for item in db.query(Demarche).order_by(Demarche.id).limit(limit).all()]
    rows = [
        _candidate(
            demarche=demarche,
            title=demarche.nom,
            description=demarche.description or "Demarche frequente chez les citoyens.",
            reason=f"Demarche demandee {count} fois." if count else "Demarche disponible dans IDARATI.",
            priority=50 + int(count or 0),
            type_="frequent",
        )
        for demarche, count in counts
    ]
    return _darija_rows(rows) if user.mode_interface == "analphabete" else rows


def city_suggestions(db, user: User, limit: int = 6) -> list[dict]:
    city = (user.ville or "").strip()
    query = db.query(AdministrativeCenter)
    if city:
        query = query.filter(AdministrativeCenter.ville.ilike(city))
    centers = query.order_by(AdministrativeCenter.distance_km.asc().nullslast(), AdministrativeCenter.id.asc()).limit(limit).all()
    suggestions = []
    for center in centers:
        demarche = _find_by_category(db, center.type_demarche)
        suggestions.append(
            {
                "procedure_id": demarche.id if demarche else None,
                "demarche_id": demarche.id if demarche else None,
                "title": demarche.nom if demarche else center.nom,
                "description": center.adresse,
                "reason": f"Centre disponible a {center.ville}.",
                "priority": 70,
                "type": "city",
                "icon": _icon_for("city", demarche.nom if demarche else center.type_demarche or ""),
                "procedure": {
                    "id": demarche.id,
                    "nom": demarche.nom,
                    "categorie": demarche.type or "",
                    "description": demarche.description or "",
                }
                if demarche
                else None,
                "center": {
                    "id": center.id,
                    "nom": center.nom,
                    "ville": center.ville,
                    "adresse": center.adresse,
                    "distance_km": center.distance_km,
                },
            }
        )
    return _darija_rows(suggestions) if user.mode_interface == "analphabete" else suggestions


def _build_candidates(db, user: User) -> list[dict]:
    candidates: list[dict] = []
    user_requests = db.query(Demande).filter(Demande.citoyen_id == user.id).all()
    user_rdv = db.query(RendezVous).filter(RendezVous.citoyen_id == user.id).all()
    documents = _user_documents(db, user)
    requested_ids = {request.demarche_id for request in user_requests}

    for request in user_requests:
        demarche = db.query(Demarche).filter(Demarche.id == request.demarche_id).first()
        if demarche and str(request.statut) not in {"StatutDemande.TERMINEE", "TERMINEE"}:
            candidates.append(
                _candidate(
                    demarche,
                    "Suivre ma demande",
                    f"Dossier {request.numero_dossier or request.id} en cours.",
                    "Vous avez deja une demande ouverte.",
                    95,
                    "follow_up",
                )
            )

    if user_requests and not any(rdv.statut == StatutRDV.PLANIFIE for rdv in user_rdv):
        latest = sorted(user_requests, key=lambda item: item.date_creation or 0, reverse=True)[0]
        demarche = db.query(Demarche).filter(Demarche.id == latest.demarche_id).first()
        if demarche:
            candidates.append(
                _candidate(
                    demarche,
                    "Prendre rendez-vous",
                    "Choisissez un centre et un creneau pour avancer votre dossier.",
                    "Vous avez une demande sans rendez-vous planifie.",
                    90,
                    "appointment",
                )
            )

    for document in documents:
        text = f"{document.nom} {document.categorie}".lower()
        if "cin" in text or "carte" in text:
            demarche = _find_by_keyword(db, "cin")
            if demarche and demarche.id not in requested_ids:
                candidates.append(
                    _candidate(
                        demarche,
                        "Renouveler la CIN",
                        "Preparez le renouvellement avec les documents deja presents.",
                        "Votre coffre contient un document CIN.",
                        85,
                        "document",
                    )
                )

    candidates.extend(city_suggestions(db, user, limit=3))
    candidates.extend(frequent_suggestions(db, user, limit=4))

    if user.mode_interface == "analphabete":
        candidates = _darija_rows(candidates)

    return sorted(candidates, key=lambda item: item.get("priority", 0), reverse=True)[:8]


def _user_documents(db, user: User) -> list[CoffreFortDocument]:
    coffre = db.query(CoffreFort).filter(CoffreFort.citoyen_id == user.id).first()
    if not coffre:
        return []
    return (
        db.query(CoffreFortDocument)
        .filter(CoffreFortDocument.coffre_fort_id == coffre.id)
        .order_by(CoffreFortDocument.date_upload.desc())
        .all()
    )


def _candidate(
    demarche: Demarche,
    title: str,
    description: str,
    reason: str,
    priority: int,
    type_: str,
) -> dict:
    return {
        "demarche_id": demarche.id,
        "title": title,
        "description": description,
        "reason": reason,
        "priority": priority,
        "type": type_,
    }


def _dedupe(rows: list[dict]) -> list[dict]:
    result = []
    seen = set()
    for row in rows:
        key = (row.get("demarche_id"), row.get("type"), row.get("title"))
        if key in seen:
            continue
        seen.add(key)
        result.append(row)
    return result


def _darija_rows(rows: list[dict]) -> list[dict]:
    return [_darija_row(row) for row in rows]


def _darija_row(row: dict) -> dict:
    result = dict(row)
    type_ = result.get("type", "procedure")
    if type_ == "follow_up":
        result["title"] = "تبع طلبي"
        result["description"] = "شوف فين وصل الملف ديالك."
        result["reason"] = "عندك طلب محلول."
    elif type_ == "appointment":
        result["title"] = "ناخد موعد"
        result["description"] = "ختار المركز والوقت اللي مناسبين ليك."
        result["reason"] = "خاصك موعد باش تكمل الطلب."
    elif type_ == "document":
        result["title"] = "جدد البطاقة"
        result["description"] = "وجد الوثائق ديالك وجدد البطاقة الوطنية."
        result["reason"] = "لقينا وثيقة ديال البطاقة فالكوفرة."
    elif type_ == "city":
        result["title"] = "قريب منك"
        result["description"] = "كاين مركز قريب فمدينتك."
        result["reason"] = "مناسب للمدينة ديالك."
    elif type_ == "frequent":
        result["title"] = "خدمة مطلوبة"
        result["description"] = "هاد الخدمة كيقلبو عليها بزاف."
        result["reason"] = "مقترحة حيث مطلوبة بزاف."
    else:
        result["title"] = "خدمة مقترحة"
        result["description"] = _short(result.get("description", "خدمة تقدر تحتاجها."))
        result["reason"] = "مقترحة حسب المعلومات ديالك."
    result["priority"] = result.get("priority", 0) + 5
    return result


def _find_by_keyword(db, keyword: str) -> Demarche | None:
    value = f"%{keyword}%"
    return (
        db.query(Demarche)
        .filter((Demarche.nom.ilike(value)) | (Demarche.type.ilike(value)))
        .order_by(Demarche.id)
        .first()
    )


def _find_by_category(db, category: str | None) -> Demarche | None:
    if not category:
        return None
    return _find_by_keyword(db, category)


def _short(value: str, max_len: int = 70) -> str:
    return value if len(value) <= max_len else f"{value[: max_len - 3]}..."


def _icon_for(type_: str, text: str) -> str:
    lower = f"{type_} {text}".lower()
    if "rdv" in lower or "appointment" in lower:
        return "calendar"
    if "cin" in lower or "carte" in lower:
        return "id_card"
    if "passeport" in lower or "passport" in lower:
        return "passport"
    if "permis" in lower:
        return "car"
    if "city" in lower or "centre" in lower:
        return "location"
    if "follow" in lower or "suivre" in lower:
        return "tracking"
    return "procedure"
