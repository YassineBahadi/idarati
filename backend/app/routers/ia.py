from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from pydantic import BaseModel
from typing import Optional, List, Dict, Any

from app.database import get_db
from app.services.intention_service import IntentionService
from app.services.template_service import TemplateService
from app.models.session_ia import SessionIA
from app.models.user import User
from app.utils.stt import transcribe_audio  # Pour l'étape 6

router = APIRouter(prefix="/ia", tags=["IA"])


# ===== MODÈLES PYDANTIC =====

class ChatRequest(BaseModel):
    """Requête pour /ia/chat (texte)"""
    question: str
    user_id: Optional[int] = None  # Optionnel pour les tests


class VoiceRequest(BaseModel):
    """Requête pour /ia/voice (audio en base64)"""
    audio_base64: Optional[str] = None
    user_id: Optional[int] = None


class IAResponse(BaseModel):
    """Réponse standard de l'IA"""
    reponse: str
    documents: List[str]
    etapes: List[str]
    checklist: List[Dict[str, Any]]
    etapes_detail: List[Dict[str, Any]]
    demarche_id: Optional[int]
    contexte: Optional[str]
    confiance: float


# ===== ENDPOINTS =====

@router.post("/chat", response_model=IAResponse)
async def chat(
    request: ChatRequest,
    db: Session = Depends(get_db)
):
    """
    Endpoint pour envoyer une question par TEXTE.
    
    Exemple: POST /ia/chat avec {"question": "bghit njedded carte nationale"}
    """
    
    # 1. Analyser l'intention
    intention_service = IntentionService(db)
    intention = intention_service.analyser_intention(request.question)
    
    # 2. Générer la réponse
    template_service = TemplateService(db)
    
    if intention['demarche_id'] and intention['contexte']:
        # Récupérer le template
        template_brut = intention_service.obtenir_template(
            intention['demarche_id'],
            intention['contexte']
        )
        
        if template_brut:
            reponse_complete = template_service.generer_reponse(
                template_brut,
                intention['demarche_id'],
                intention['contexte']
            )
            
            # Ajouter la confiance
            reponse_complete['confiance'] = intention['confiance']
            
            # Logger la conversation en base (si user_id fourni)
            if request.user_id:
                session_ia = SessionIA(
                    citoyen_id=request.user_id,
                    question=request.question,
                    reponse=reponse_complete['reponse']
                )
                db.add(session_ia)
                db.commit()
            
            return reponse_complete
    
    # 3. Si intention non reconnue ou template manquant
    reponse_defaut = template_service.generer_reponse_simple(request.question)
    reponse_defaut['confiance'] = intention['confiance']
    
    # Logger quand même
    if request.user_id:
        session_ia = SessionIA(
            citoyen_id=request.user_id,
            question=request.question,
            reponse=reponse_defaut['reponse']
        )
        db.add(session_ia)
        db.commit()
    
    return reponse_defaut


@router.get("/demarches")
async def get_demarches_ia(db: Session = Depends(get_db)):
    """
    Retourne la liste des démarches disponibles pour l'IA.
    Utile pour le frontend.
    """
    from app.models.demarche import Demarche
    
    demarches = db.query(Demarche).all()
    return [
        {
            "id": d.id,
            "nom": d.nom,
            "description": d.description
        }
        for d in demarches
    ]


@router.get("/health")
async def ia_health():
    """Vérifier que l'IA est opérationnelle"""
    return {"status": "ok", "service": "IA - CIN only for now"}