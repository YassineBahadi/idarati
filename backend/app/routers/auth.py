from datetime import datetime
from pathlib import Path
from uuid import uuid4

from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from pydantic import BaseModel
from sqlalchemy import or_

from app.database import SessionLocal
from app.models.user import User, UserRole
from app.services.security import (
    create_access_token,
    get_current_token_payload,
    hash_password,
    verify_password,
)


router = APIRouter(prefix="/auth", tags=["Authentification"])

UPLOAD_ROOT = Path("uploads/cin_login")


class RegisterRequest(BaseModel):
    nom: str
    prenom: str = ""
    cin: str
    telephone: str
    email: str
    mot_de_passe: str
    mode_interface: str
    ville: str = "Casablanca"
    adresse: str | None = None


class LoginRequest(BaseModel):
    identifiant: str
    mot_de_passe: str


class UserUpdateRequest(BaseModel):
    nom: str | None = None
    prenom: str | None = None
    cin: str | None = None
    telephone: str | None = None
    email: str | None = None
    ville: str | None = None
    adresse: str | None = None
    mode_interface: str | None = None


REQUIRED_PROFILE_FIELDS = {"nom", "prenom", "cin", "telephone", "email"}


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def _normalise_mode(mode: str) -> str:
    value = mode.lower().strip()
    if value in {"classic", "classique", "ecrit", "lettré", "lettre"}:
        return "classique"
    if value in {"vocal", "analphabete", "analphabète", "guide"}:
        return "analphabete"
    raise HTTPException(status_code=422, detail="Mode utilisateur invalide")


def public_user(user: User) -> dict:
    return {
        "id": user.id,
        "nom": user.nom,
        "prenom": user.prenom,
        "cin": user.cin,
        "telephone": user.telephone,
        "email": user.email,
        "adresse": user.adresse,
        "ville": user.ville,
        "role": user.role.value if user.role else None,
        "mode_interface": user.mode_interface,
        "niveau_alphabetisation": user.niveau_alphabetisation,
        "date_naissance": user.date_naissance.isoformat()
        if user.date_naissance
        else None,
    }


def find_user_by_identifier(db, identifier: str) -> User | None:
    clean_identifier = identifier.strip()
    return (
        db.query(User)
        .filter(
            (User.email == clean_identifier)
            | (User.telephone == clean_identifier)
            | (User.cin == clean_identifier)
        )
        .first()
    )


def get_current_user(
    payload: dict = Depends(get_current_token_payload),
    db=Depends(get_db),
) -> User:
    try:
        user_id = int(payload["sub"])
    except (KeyError, TypeError, ValueError) as exc:
        raise HTTPException(status_code=401, detail="Token invalide") from exc
    user = db.query(User).filter(User.id == user_id).first()
    if user is None:
        raise HTTPException(status_code=401, detail="Utilisateur introuvable")
    return user


def auth_response(user: User) -> dict:
    safe_user = public_user(user)
    token = create_access_token(
        subject=str(user.id),
        extra={
            "mode_interface": user.mode_interface,
            "role": user.role.value if user.role else "CITOYEN",
        },
    )
    return {
        "access_token": token,
        "token_type": "bearer",
        "user": safe_user,
        "redirect_to": (
            "analphabete" if user.mode_interface == "analphabete" else "classique"
        ),
    }


def _parse_date_naissance(value: str):
    clean_value = value.strip()
    for date_format in ("%d/%m/%Y", "%Y-%m-%d"):
        try:
            return datetime.strptime(clean_value, date_format).date()
        except ValueError:
            continue
    raise HTTPException(
        status_code=422,
        detail="Date de naissance invalide. Format attendu JJ/MM/AAAA",
    )


async def _save_cin_document(document: UploadFile, cin: str) -> str:
    if not document.filename:
        raise HTTPException(status_code=422, detail="Document CIN obligatoire")

    suffix = Path(document.filename).suffix.lower()
    if suffix not in {".jpg", ".jpeg", ".png", ".webp", ".heic", ".pdf"}:
        raise HTTPException(status_code=422, detail="Format de document non supporte")

    UPLOAD_ROOT.mkdir(parents=True, exist_ok=True)
    file_path = UPLOAD_ROOT / f"{cin}_{uuid4().hex}{suffix}"
    content = await document.read()
    if not content:
        raise HTTPException(status_code=422, detail="Document CIN vide")
    if len(content) > 8 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="Document CIN trop volumineux")
    file_path.write_bytes(content)
    return str(file_path)


@router.post("/register")
def register(payload: RegisterRequest, db=Depends(get_db)):
    email = payload.email.strip().lower()
    telephone = payload.telephone.strip()
    cin = payload.cin.strip().upper()
    if not telephone or not cin:
        raise HTTPException(
            status_code=422,
            detail="Renseignez le telephone et la CIN",
        )
    existing_filters = [
        User.email == email,
        User.telephone == telephone,
        User.cin == cin,
    ]
    if db.query(User).filter(or_(*existing_filters)).first():
        raise HTTPException(status_code=409, detail="Compte deja existant")
    user = User(
        nom=payload.nom.strip(),
        prenom=payload.prenom.strip(),
        cin=cin,
        telephone=telephone,
        email=email,
        mot_de_passe=hash_password(payload.mot_de_passe),
        adresse=payload.adresse,
        ville=payload.ville,
        role=UserRole.CITOYEN,
        niveau_alphabetisation=(
            "analphabete"
            if _normalise_mode(payload.mode_interface) == "analphabete"
            else "lettre"
        ),
        mode_interface=_normalise_mode(payload.mode_interface),
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return {
        "message": "Compte cree avec succes. Connectez-vous pour continuer.",
        "user": public_user(user),
        "redirect_to": "login",
    }


@router.post("/login")
def login(payload: LoginRequest, db=Depends(get_db)):
    user = find_user_by_identifier(db, payload.identifiant)
    if user is None or not verify_password(payload.mot_de_passe, user.mot_de_passe):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Identifiants invalides",
        )
    return auth_response(user)


@router.post("/login-cin")
async def login_cin(
    cin: str = Form(...),
    date_naissance: str = Form(...),
    document: UploadFile = File(...),
    db=Depends(get_db),
):
    clean_cin = cin.strip().upper()
    if not clean_cin:
        raise HTTPException(status_code=422, detail="CIN obligatoire")

    parsed_date = _parse_date_naissance(date_naissance)
    user = db.query(User).filter(User.cin == clean_cin).first()
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="CIN invalide",
        )
    if user.date_naissance is not None and user.date_naissance != parsed_date:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Date de naissance invalide",
        )

    document_path = await _save_cin_document(document, clean_cin)
    response = auth_response(user)
    response["document_uploaded"] = True
    response["document_path"] = document_path
    return response


@router.post("/logout")
def logout():
    return {"message": "Deconnexion effectuee cote client"}


@router.get("/me")
def me(current_user: User = Depends(get_current_user)):
    return public_user(current_user)


users_router = APIRouter(prefix="/users", tags=["Utilisateurs"])


@users_router.get("/me")
def users_me(current_user: User = Depends(get_current_user)):
    return public_user(current_user)


@users_router.put("/me")
def update_me(
    payload: UserUpdateRequest,
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    updates = payload.model_dump(exclude_none=True)
    token_fields_changed = False
    if "mode_interface" in updates:
        updates["mode_interface"] = _normalise_mode(updates["mode_interface"])
        token_fields_changed = True
    if "email" in updates:
        updates["email"] = updates["email"].strip().lower()
    if "cin" in updates:
        updates["cin"] = updates["cin"].strip().upper()
    if "telephone" in updates:
        updates["telephone"] = updates["telephone"].strip()
    for key in ("nom", "prenom", "ville", "adresse"):
        if key in updates and isinstance(updates[key], str):
            updates[key] = updates[key].strip()

    for key in REQUIRED_PROFILE_FIELDS:
        if key in updates and not updates[key]:
            raise HTTPException(status_code=422, detail=f"{key} obligatoire")

    if "email" in updates and "@" not in updates["email"]:
        raise HTTPException(status_code=422, detail="Email invalide")

    conflict_filters = []
    if "email" in updates:
        conflict_filters.append(User.email == updates["email"])
    if "cin" in updates:
        conflict_filters.append(User.cin == updates["cin"])
    if "telephone" in updates and updates["telephone"]:
        conflict_filters.append(User.telephone == updates["telephone"])
    if conflict_filters:
        conflict = (
            db.query(User)
            .filter(or_(*conflict_filters), User.id != current_user.id)
            .first()
        )
        if conflict:
            raise HTTPException(status_code=409, detail="Information deja utilisee")
    allowed_fields = {
        "nom",
        "prenom",
        "cin",
        "telephone",
        "email",
        "adresse",
        "ville",
        "mode_interface",
    }
    for key, value in updates.items():
        if key in allowed_fields:
            setattr(current_user, key, value)
    db.commit()
    db.refresh(current_user)
    if token_fields_changed:
        return auth_response(current_user)
    return {"user": public_user(current_user)}
