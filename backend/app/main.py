from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import os
from app.routers.auth import router as auth_router
from app.routers.auth import users_router
from app.routers.classique_api import appointments_router
from app.routers.classique_api import admin_router
from app.routers.classique_api import centers_router
from app.routers.classique_api import documents_router
from app.routers.classique_api import notifications_router
from app.routers.classique_api import procedures_router
from app.routers.classique_api import requests_router
from app.routers.suggestions import router as suggestions_router
from app.database import SessionLocal
from app.routers.admin_metier import router as admin_metier_router
from app.routers.admin_global import router as admin_global_router 
from app.services.classique_db import seed_classique_data
try:
    from app.routers import ia
except ModuleNotFoundError:
    ia = None

app = FastAPI(
    title="IDARATI API",
    description="Plateforme Nationale Intelligente d'Accès Simplifié aux Services Publics",
    version="1.0.0"
)

from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Accepte toutes les origines
    allow_credentials=False,  # Doit être False quand allow_origins=["*"]
    allow_methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allow_headers=["*"],
    expose_headers=["*"],
)

# Création des dossiers pour les fichiers statiques
UPLOAD_DIR = "uploads"
DOCUMENTS_DIR = "documents"

os.makedirs(UPLOAD_DIR, exist_ok=True)
os.makedirs(os.path.join(UPLOAD_DIR, "documents"), exist_ok=True)
os.makedirs(DOCUMENTS_DIR, exist_ok=True)

# Monter les dossiers statiques
app.mount("/uploads", StaticFiles(directory=UPLOAD_DIR), name="uploads")
app.mount("/documents", StaticFiles(directory=DOCUMENTS_DIR), name="documents")  # ← AJOUT IMPORTANT
app.include_router(auth_router)
app.include_router(users_router)
app.include_router(procedures_router)
app.include_router(requests_router)
app.include_router(appointments_router)
app.include_router(centers_router)
app.include_router(documents_router)
app.include_router(notifications_router)
app.include_router(admin_router)
app.include_router(suggestions_router)

if ia is not None:
    app.include_router(ia.router)

app.include_router(admin_metier_router)
app.include_router(admin_global_router)

@app.on_event("startup")
def startup() -> None:
    db = SessionLocal()
    try:
        seed_classique_data(db)
    finally:
        db.close()

@app.get("/")
def root():
    return {"message": "IDARATI API is running"}

@app.get("/health")
def health():
    return {"status": "ok"}