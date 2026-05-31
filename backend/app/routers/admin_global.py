from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import Optional
from datetime import datetime, timedelta
from app.database import SessionLocal
from app.models.user import User
from app.models.service import Service
from app.models.demande import Demande
from app.models.rendez_vous import RendezVous
from app.services.security import get_current_token_payload

router = APIRouter(prefix="/api/admin", tags=["Administrateur Global"])

# ==================== Database Helper ====================

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def get_current_admin(payload: dict = Depends(get_current_token_payload)):
    """Vérifie que l'utilisateur est un Admin Global"""
    if payload.get("role") != "ADMIN_GLOBAL":
        raise HTTPException(status_code=403, detail="Accès réservé à l'administrateur global")
    return payload


# ==================== PARTIE 1: GESTION DES UTILISATEURS ====================

@router.get("/users")
def get_all_users(
    skip: int = 0,
    limit: int = 100,
    role: Optional[str] = Query(None, description="Filtrer par rôle"),
    search: Optional[str] = Query(None, description="Rechercher par nom, email ou CIN"),
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Récupérer tous les utilisateurs"""
    query = db.query(User)
    
    if role:
        query = query.filter(User.role == role)
    
    if search:
        query = query.filter(
            (User.nom.ilike(f"%{search}%")) |
            (User.email.ilike(f"%{search}%")) |
            (User.cin.ilike(f"%{search}%"))
        )
    
    users = query.offset(skip).limit(limit).all()
    
    return [
        {
            "id": u.id,
            "nom": u.nom,
            "prenom": u.prenom,
            "cin": u.cin,
            "telephone": u.telephone,
            "email": u.email,
            "adresse": u.adresse,
            "ville": u.ville,
            "role": u.role.value if hasattr(u.role, 'value') else str(u.role),
            "date_naissance": str(u.date_naissance) if u.date_naissance else None,
            "niveau_alphabetisation": u.niveau_alphabetisation,
            "mode_interface": u.mode_interface
        }
        for u in users
    ]


@router.get("/users/{user_id}")
def get_user_by_id(
    user_id: int,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Récupérer un utilisateur par son ID"""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="Utilisateur non trouvé")
    
    return {
        "id": user.id,
        "nom": user.nom,
        "prenom": user.prenom,
        "cin": user.cin,
        "telephone": user.telephone,
        "email": user.email,
        "adresse": user.adresse,
        "ville": user.ville,
        "role": user.role.value if hasattr(user.role, 'value') else str(user.role),
        "date_naissance": str(user.date_naissance) if user.date_naissance else None,
        "niveau_alphabetisation": user.niveau_alphabetisation,
        "mode_interface": user.mode_interface
    }


@router.post("/users")
def create_user(
    user_data: dict,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Créer un nouvel utilisateur"""
    from app.services.security import hash_password
    
    # Vérifier si email ou CIN existe déjà
    existing = db.query(User).filter(
        (User.email == user_data.get("email")) | (User.cin == user_data.get("cin"))
    ).first()
    
    if existing:
        raise HTTPException(status_code=400, detail="Email ou CIN déjà utilisé")
    
    hashed_password = hash_password(user_data.get("mot_de_passe", "default123"))
    
    new_user = User(
        nom=user_data.get("nom"),
        prenom=user_data.get("prenom"),
        cin=user_data.get("cin"),
        telephone=user_data.get("telephone"),
        email=user_data.get("email"),
        adresse=user_data.get("adresse"),
        ville=user_data.get("ville"),
        mot_de_passe=hashed_password,
        role=user_data.get("role", "CITOYEN"),
        date_naissance=user_data.get("date_naissance"),
        niveau_alphabetisation=user_data.get("niveau_alphabetisation"),
        mode_interface=user_data.get("mode_interface")
    )
    
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    
    return {
        "message": "Utilisateur créé avec succès",
        "user_id": new_user.id,
        "nom": new_user.nom,
        "prenom": new_user.prenom
    }


@router.put("/users/{user_id}")
def update_user(
    user_id: int,
    user_data: dict,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Modifier un utilisateur"""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="Utilisateur non trouvé")
    
    updatable_fields = ["nom", "prenom", "telephone", "adresse", "ville", "niveau_alphabetisation", "mode_interface"]
    
    for field in updatable_fields:
        if field in user_data and user_data[field] is not None:
            setattr(user, field, user_data[field])
    
    db.commit()
    db.refresh(user)
    
    return {"message": "Utilisateur modifié avec succès", "user_id": user.id}


@router.delete("/users/{user_id}")
def delete_user(
    user_id: int,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Supprimer un utilisateur"""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="Utilisateur non trouvé")
    
    db.delete(user)
    db.commit()
    
    return {"message": f"Utilisateur {user.nom} {user.prenom} supprimé avec succès"}


@router.put("/users/{user_id}/role")
def update_user_role(
    user_id: int,
    role_data: dict,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Modifier le rôle d'un utilisateur"""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="Utilisateur non trouvé")
    
    user.role = role_data.get("role")
    db.commit()
    
    return {"message": "Rôle modifié avec succès", "nouveau_role": role_data.get("role")}


# ==================== PARTIE 2: GESTION DES SERVICES (TABLE services) ====================

@router.get("/services")
def get_all_services(
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Récupérer tous les services"""
    services = db.query(Service).all()
    return [
        {
            "id": s.id,
            "nom": s.nom,
            "adresse": s.adresse,
            "ville": s.ville
        }
        for s in services
    ]


@router.get("/services/{service_id}")
def get_service_by_id(
    service_id: int,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Récupérer un service par son ID"""
    service = db.query(Service).filter(Service.id == service_id).first()
    if not service:
        raise HTTPException(status_code=404, detail="Service non trouvé")
    
    return {
        "id": service.id,
        "nom": service.nom,
        "adresse": service.adresse,
        "ville": service.ville
    }


@router.post("/services")
def create_service(
    service_data: dict,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Créer un nouveau service"""
    new_service = Service(
        nom=service_data.get("nom"),
        adresse=service_data.get("adresse"),
        ville=service_data.get("ville")
    )
    db.add(new_service)
    db.commit()
    db.refresh(new_service)
    
    return {
        "message": "Service créé avec succès",
        "id": new_service.id,
        "nom": new_service.nom
    }


@router.put("/services/{service_id}")
def update_service(
    service_id: int,
    service_data: dict,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Modifier un service"""
    service = db.query(Service).filter(Service.id == service_id).first()
    if not service:
        raise HTTPException(status_code=404, detail="Service non trouvé")
    
    if "nom" in service_data:
        service.nom = service_data["nom"]
    if "adresse" in service_data:
        service.adresse = service_data["adresse"]
    if "ville" in service_data:
        service.ville = service_data["ville"]
    
    db.commit()
    db.refresh(service)
    
    return {
        "message": "Service modifié avec succès",
        "id": service.id,
        "nom": service.nom
    }


@router.delete("/services/{service_id}")
def delete_service(
    service_id: int,
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Supprimer un service"""
    service = db.query(Service).filter(Service.id == service_id).first()
    if not service:
        raise HTTPException(status_code=404, detail="Service non trouvé")
    
    db.delete(service)
    db.commit()
    
    return {"message": f"Service '{service.nom}' supprimé avec succès"}


# ==================== PARTIE 3: SUPERVISION & ANALYSE ====================

@router.get("/analytics/dashboard")
def get_dashboard_stats(
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Statistiques générales pour le tableau de bord"""
    
    total_users = db.query(User).count()
    total_citoyens = db.query(User).filter(User.role == "CITOYEN").count()
    
    # ✅ CORRECTION : Filtrer uniquement les agents métier
    # Les agents métier sont ceux avec le rôle ADMIN_METIER (pas ADMIN_GLOBAL)
    total_agents = db.query(User).filter(User.role == "ADMIN_METIER").count()
    
    # Ajouter le nombre d'administrateurs globaux (optionnel)
    total_admins = db.query(User).filter(User.role == "ADMIN_GLOBAL").count()
    
    total_demandes = db.query(Demande).count()
    total_services = db.query(Service).count()
    
    # Demandes par statut
    demandes_par_statut = {}
    if hasattr(Demande, 'statut'):
        statuts = ["CREEE", "DOCUMENTS_EN_ATTENTE", "EN_TRAITEMENT", "TERMINEE", "ACCEPTEE", "REFUSEE", "PRETE"]
        for statut in statuts:
            count = db.query(Demande).filter(Demande.statut == statut).count()
            if count > 0:
                demandes_par_statut[statut] = count
    
    return {
        "total_users": total_users,
        "total_citoyens": total_citoyens,
        "total_agents": total_agents,
        "total_admins": total_admins,
        "total_demandes": total_demandes,
        "demandes_par_statut": demandes_par_statut,
        "total_services": total_services,
        "taux_utilisation": round((total_demandes / max(total_users, 1)) * 100, 2)
    }


@router.get("/analytics/daily-usage")
def get_daily_usage(
    days: int = Query(30, ge=1, le=90),
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Utilisation quotidienne pour les graphiques"""
    
    dates = []
    demandes_counts = []
    
    for i in range(days - 1, -1, -1):
        date = datetime.now().date() - timedelta(days=i)
        
        demandes = db.query(Demande).filter(
            Demande.date_creation >= date,
            Demande.date_creation < date + timedelta(days=1)
        ).count()
        
        dates.append(date.strftime("%Y-%m-%d"))
        demandes_counts.append(demandes)
    
    return {
        "dates": dates,
        "demandes": demandes_counts
    }


@router.get("/analytics/blockage-points")
def get_blockage_points(
    db: Session = Depends(get_db),
    current_admin = Depends(get_current_admin)
):
    """Identifier les points de blocage"""
    
    blocked_demandes = []
    
    if hasattr(Demande, 'statut') and hasattr(Demande, 'date_creation'):
        seven_days_ago = datetime.now() - timedelta(days=7)
        
        demandes_bloquees = db.query(Demande).filter(
            Demande.statut == "DOCUMENTS_EN_ATTENTE",
            Demande.date_creation < seven_days_ago
        ).all()
        
        blockage_map = {}
        for demande in demandes_bloquees:
            if demande.demarche:
                nom = demande.demarche.nom
                blockage_map[nom] = blockage_map.get(nom, 0) + 1
        
        blocked_demandes = [
            {"service_nom": nom, "nombre_blocages": count, "etape": "Documents en attente"}
            for nom, count in blockage_map.items()
        ]
    
    return sorted(blocked_demandes, key=lambda x: x["nombre_blocages"], reverse=True)[:10]