# backend/app/utils/stt.py
import os
import tempfile
from groq import Groq
from dotenv import load_dotenv

load_dotenv()
client = Groq(api_key=os.getenv("GROQ_API_KEY"))

def transcribe_audio(audio_bytes: bytes) -> str:
    
    temp_path = os.path.join(tempfile.gettempdir(), "audio_flutter.m4a")
    
    with open(temp_path, "wb") as f:
        f.write(audio_bytes)

    try:
        with open(temp_path, "rb") as audio_file:
            response = client.audio.transcriptions.create(
                model="whisper-large-v3",
                file=audio_file,
                language="ar",
                temperature=0,
                prompt="دارجة مغربية: سلام، بغيت، خاصني، واش، كيفاش، بطاقة التعريف، الباسبور، رخصة السياقة"
            )
        
        texte = response.text.strip()
        print(f"🎙️ Transcrit : {texte}")
        
        # Si le texte est du bruit (chiffres, caractères bizarres) → retourne vide
        if len(texte) < 3 or texte.replace(" ", "").isdigit():
            return ""
            
        return texte
        
    finally:
        if os.path.exists(temp_path):
            os.remove(temp_path)