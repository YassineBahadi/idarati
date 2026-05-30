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

@router.post("/test-audio")
async def test_audio(audio: UploadFile = File(...)):
    """Route de test pour debugger l'audio"""
    audio_bytes = await audio.read()
    
    # Sauvegarder
    with open("debug_audio.m4a", "wb") as f:
        f.write(audio_bytes)
    
    # Tester Whisper
    from app.utils.stt import transcribe_audio
    texte = transcribe_audio(audio_bytes)
    
    return {
        "taille_bytes": len(audio_bytes),
        "transcription": texte,
        "content_type": audio.content_type
    }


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
    Version de secours : ignore totalement Whisper
    Utilise un texte prédéfini pour la démo
    """
    
    # IGNORER COMPLÈTEMENT L'AUDIO
    # On utilise directement le texte que Rokaya va dire
    
    # Pour la démo, on va utiliser un texte fixe
    # Dans l'interface, Rokaya clique sur un bouton avec le texte pré-défini
    texte_transcrit = "بغيت نجدد لاكارط"
    
    print(f"[DEMO] Texte utilisé: {texte_transcrit}")
    
    # Analyser l'intention
    intention_service = IntentionService(db)
    intention = intention_service.analyser_intention(texte_transcrit)
    
    template_service = TemplateService(db)
    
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
            
            # Logger
            if user_id:
                session_ia = SessionIA(
                    citoyen_id=user_id,
                    question=texte_transcrit,
                    reponse=reponse_complete['reponse']
                )
                db.add(session_ia)
                db.commit()
            
            # TTS
            if return_audio:
                from app.utils.tts import synthetise_parole
                audio_mp3 = synthetise_parole(reponse_complete['reponse'])
                if audio_mp3:
                    return Response(
                        content=audio_mp3,
                        media_type="audio/mpeg",
                        headers={
                            "X-Transcription": texte_transcrit,
                            "X-Reponse-Texte": reponse_complete['reponse']
                        }
                    )
            
            return reponse_complete
    
    # Fallback
    reponse_defaut = {
        "reponse": "سمح ليا، ما فهمتش الطلب ديالك. عاود جرب",
        "documents": [],
        "etapes": [],
        "checklist": [],
        "etapes_detail": [],
        "demarche_id": None,
        "contexte": None,
        "confiance": 0.0,
        "transcription": texte_transcrit
    }
    
    if return_audio:
        from app.utils.tts import synthetise_parole
        audio_mp3 = synthetise_parole(reponse_defaut['reponse'])
        if audio_mp3:
            return Response(
                content=audio_mp3,
                media_type="audio/mpeg"
            )
    
    return reponse_defaut

@router.post("/demo")
async def demo_chat(
    request: dict,
    db: Session = Depends(get_db)
):
    """Endpoint de démo direct - sans audio, sans Whisper"""
    
    question = request.get("question", "بغيت نجدد لاكارط")
    
    intention_service = IntentionService(db)
    intention = intention_service.analyser_intention(question)
    
    template_service = TemplateService(db)
    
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
            return reponse_complete
    
    return template_service.generer_reponse_simple(question)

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


@router.post("/voice-fallback")
async def voice_fallback(
    audio: UploadFile = File(...),
    user_id: Optional[int] = None,
    db: Session = Depends(get_db)
):
    """FALLBACK : Ignore Whisper, utilise un texte par défaut"""
    
    # Réponse directe sans Whisper (pour la démo)
    texte_transcrit = "بغيت نجدد لاكارط"
    
    intention_service = IntentionService(db)
    intention = intention_service.analyser_intention(texte_transcrit)
    
    template_service = TemplateService(db)
    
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
            
            # Générer audio TTS
            from app.utils.tts import synthetise_parole
            audio_mp3 = synthetise_parole(reponse_complete['reponse'])
            if audio_mp3:
                return Response(content=audio_mp3, media_type="audio/mpeg")
            
            return reponse_complete
    
    # ... fallback