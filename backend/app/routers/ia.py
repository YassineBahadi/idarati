from fastapi import APIRouter, Depends, HTTPException, status,UploadFile, File 
from sqlalchemy.orm import Session
from pydantic import BaseModel
from typing import Optional, List, Dict, Any
from fastapi.responses import Response 
from app.utils.tts import synthetise_parole


from app.database import get_db
from app.services.intention_service import IntentionService
from app.services.template_service import TemplateService
from app.models.session_ia import SessionIA
from app.models.user import User
from app.utils.stt import transcribe_audio 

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


@router.post("/test")
async def test_intention(request: dict):
    """Route de test pour debugger l'analyse d'intention"""
    texte = request.get("texte", "")
    from app.utils.darija_mapping import detect_intention
    result = detect_intention(texte)
    return result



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



@router.post("/voice")
async def voice(
    audio: UploadFile = File(...),
    user_id: Optional[int] = None,
    return_audio: bool = True,
    db: Session = Depends(get_db)
):
    """
    Upload audio -> Whisper -> IA -> TTS
    """

    # Lire audio
    audio_bytes = await audio.read()

    if not audio_bytes:
        raise HTTPException(
            status_code=400,
            detail="Fichier audio vide"
        )

    # TRANSCRIPTION
    try:
        texte_transcrit = transcribe_audio(
            audio_bytes,
            language=None
        )

        print("TRANSCRIPTION :", texte_transcrit)

    except Exception as e:
        print("❌ Whisper ERROR:", str(e))

        return {
            "reponse": "ما قدرناش نفهمو الصوت",
            "documents": [],
            "etapes": [],
            "checklist": [],
            "etapes_detail": [],
            "demarche_id": None,
            "contexte": None,
            "confiance": 0.0,
            "transcription": ""
        }

    # Si rien compris
    if not texte_transcrit or texte_transcrit.strip() == "":
        return {
            "reponse": "ما قدرناش نفهمو السؤال. عاود جرب",
            "documents": [],
            "etapes": [],
            "checklist": [],
            "etapes_detail": [],
            "demarche_id": None,
            "contexte": None,
            "confiance": 0.0,
            "transcription": ""
        }

    # IA
    intention_service = IntentionService(db)
    intention = intention_service.analyser_intention(
        texte_transcrit
    )

    template_service = TemplateService(db)

    # Réponse intelligente
    if intention['demarche_id'] and intention['contexte']:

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

            reponse_complete['confiance'] = intention['confiance']
            reponse_complete['transcription'] = texte_transcrit

            # TTS
            if return_audio:

                audio_mp3 = synthetise_parole(
                    reponse_complete['reponse']
                )

                if audio_mp3:

                    return Response(
                        content=audio_mp3,
                        media_type="audio/mpeg"
                    )

            return reponse_complete

    # FALLBACK
    reponse_defaut = template_service.generer_reponse_simple(
        texte_transcrit
    )

    reponse_defaut['confiance'] = intention['confiance']
    reponse_defaut['transcription'] = texte_transcrit

    # TTS fallback
    if return_audio:

        audio_mp3 = synthetise_parole(
            reponse_defaut['reponse']
        )

        if audio_mp3:

            return Response(
                content=audio_mp3,
                media_type="audio/mpeg"
            )

    return reponse_defaut



@router.post("/synthesize")
async def synthesize_text(request: dict):
    texte = request.get("texte")

    if not texte or not texte.strip():
        raise HTTPException(status_code=400, detail="Texte requis")

    from app.utils.tts import synthetise_parole

    audio = synthetise_parole(texte)

    if not audio:
        raise HTTPException(status_code=500, detail="Erreur TTS")

    return Response(content=audio, media_type="audio/mpeg")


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