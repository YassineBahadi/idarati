from fastapi import APIRouter, UploadFile, File

router = APIRouter(prefix="/ia", tags=["IA"])

@router.post("/voice")
async def voice_assistant(audio: UploadFile = File(...)):
    return {
        "reponse": "Salam, je suis l'assistant IDARATI. Je serai prêt bientôt!",
        "checklist": []
    }

@router.post("/chat")
async def chat_assistant(question: str):
    return {"reponse": "Chno bghiti t'hadar 3lih?"}