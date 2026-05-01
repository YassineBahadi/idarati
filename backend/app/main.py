from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(
    title="IDARATI API",
    description="Plateforme Nationale Intelligente d'Accès Simplifié aux Services Publics",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def root():
    return {"message": "IDARATI API is running"}

@app.get("/health")
def health():
    return {"status": "ok"}