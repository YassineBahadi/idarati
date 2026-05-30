from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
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
<<<<<<< HEAD
from app.services.classique_db import init_classique_schema, seed_classique_data
from app.routers.admin_global import router as admin_global_router
=======
from app.routers.admin_metier import router as admin_metier_router
from app.services.classique_db import seed_classique_data
try:
    from app.routers import ia
except ModuleNotFoundError:
    ia = None
>>>>>>> ff230d2605825bcd436c8f486e373eef26c27951

app = FastAPI(
    title="IDARATI API",
    description="Plateforme Nationale Intelligente d'Accès Simplifié aux Services Publics",
    version="1.0.0"
)

from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(auth_router)
app.include_router(users_router)
app.include_router(procedures_router)
app.include_router(requests_router)
app.include_router(appointments_router)
app.include_router(centers_router)
app.include_router(documents_router)
app.include_router(notifications_router)
app.include_router(admin_router)
<<<<<<< HEAD
app.include_router(admin_global_router)
=======
app.include_router(suggestions_router)
>>>>>>> ff230d2605825bcd436c8f486e373eef26c27951

if ia is not None:
    app.include_router(ia.router)

app.include_router(admin_metier_router)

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
