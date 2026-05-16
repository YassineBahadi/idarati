# backend/app/utils/tts.py
# TTS = Text To Speech = texte → audio
# On utilise Edge TTS de Microsoft (gratuit, pas de clé API !)

import edge_tts
import os
import tempfile


async def _generer_audio_async(texte: str) -> bytes:
    """
    Génère l'audio MP3 avec Edge TTS
    """

    VOIX = "ar-MA-MounaNeural"

    temp_path = os.path.join(
        tempfile.gettempdir(),
        "reponse_tts.mp3"
    )

    communicate = edge_tts.Communicate(texte, VOIX)

    await communicate.save(temp_path)

    with open(temp_path, "rb") as f:
        audio_bytes = f.read()

    os.remove(temp_path)

    return audio_bytes


"""
    Reçoit un texte
    Retourne l'audio MP3 en bytes
    
    Exemple:
        audio = synthetise_audio("مرحبا، كيف يمكنني مساعدتك؟")
    """

# ✅ IMPORTANT : async ici
async def synthetise_audio(texte: str) -> bytes:
    
    return await _generer_audio_async(texte)