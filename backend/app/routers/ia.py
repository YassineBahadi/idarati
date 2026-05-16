# backend/app/routers/ia.py

from fastapi import APIRouter, UploadFile, File
from fastapi.responses import Response
from app.utils.stt import transcribe_audio
from app.utils.tts import synthetise_audio

router = APIRouter(prefix="/ia", tags=["IA"])


@router.post("/voice")
async def voice_endpoint(audio: UploadFile = File(...)):
    
    audio_bytes = await audio.read()
    texte_utilisateur = transcribe_audio(audio_bytes)
    
    # Si rien capté → demande de répéter
    if not texte_utilisateur:
        reponse_texte = "ما سمعتكش مزيان، عاود قول ليا"
    else:
        reponse_texte = generer_reponse_basique(texte_utilisateur)
    
    print(f"🤖 Réponse : {reponse_texte}")
    
    reponse_audio = await synthetise_audio(reponse_texte)
    
    return {
        "texte_utilisateur": texte_utilisateur,
        "reponse": reponse_texte,
        "audio_base64": reponse_audio.hex()
    }


@router.post("/chat")
async def chat_endpoint(question: str):
    """
    Endpoint texte simple
    """
    reponse = generer_reponse_basique(question)
    return {"reponse": reponse}


def generer_reponse_basique(question: str) -> str:

    if any(mot in question for mot in ["بطاقة", "cin", "cni"]):
        return "باش تجددي البطاقة الوطنية خاصك البطاقة القديمة وجوج تصاور وشهادة السكنى وطابع"

    elif any(mot in question for mot in ["جواز", "passeport"]):
        return "باش تخرجي الباسبور خاصك البطاقة الوطنية وجوج تصاور وطابع وشهادة الازدياد"

    elif any(mot in question for mot in ["رخصة", "permis"]):
        return "باش تدوزي البرمي خاصك تمشي لمركز التسجيل ومعاك البطاقة الوطنية والتصاور"

    elif any(mot in question for mot in ["سلام", "مرحبا", "hello"]):
        return "سلام لالا مولاتي كيفاش نقدر نعاونك اليوم"

    else:
        return "سمحيليا ما فهمتش مزيان. قولي ليا شنو الوثيقة لي بغيتي"