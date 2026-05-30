import requests
import json
from typing import Optional

# Configuration Gemini (gratuit)
GEMINI_API_KEY = "AQ.Ab8RN6LAdcjLacnlp_TCQz-LqutLlGkObvDPj3SU1d8UZAvMYw"  # Remplace par ta clé
GEMINI_URL = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={GEMINI_API_KEY}"

def ask_gemini(question: str) -> Optional[str]:
    """
    Appelle Gemini API en fallback quand Whisper/mapping échouent.
    """
    if not GEMINI_API_KEY or GEMINI_API_KEY == "AQ.Ab8RN6LAdcjLacnlp_TCQz-LqutLlGkObvDPj3SU1d8UZAvMYw":
        return None
    
    prompt = f"""Tu es un assistant administratif marocain. 
Tu réponds UNIQUEMENT en darija (arabe marocain).
Question: {question}
Réponse courte et utile:"""

    payload = {
        "contents": [{
            "parts": [{"text": prompt}]
        }]
    }
    
    try:
        response = requests.post(GEMINI_URL, json=payload, timeout=10)
        if response.status_code == 200:
            data = response.json()
            return data["candidates"][0]["content"]["parts"][0]["text"]
    except Exception as e:
        print(f"Gemini error: {e}")
    
    return None

# Alternative gratuite: Ollama (Llama 3 local)
OLLAMA_URL = "http://localhost:11434/api/generate"

def ask_ollama(question: str) -> Optional[str]:
    """Utilise Llama 3 via Ollama (local, gratuit)"""
    prompt = f"""Tu es un assistant administratif marocain. 
Réponds UNIQUEMENT en darija (arabe marocain).
Question: {question}
Réponse courte:"""
    
    try:
        response = requests.post(
            OLLAMA_URL,
            json={
                "model": "llama3.2:3b",
                "prompt": prompt,
                "stream": False
            },
            timeout=30
        )
        if response.status_code == 200:
            return response.json().get("response", "")
    except Exception as e:
        print(f"Ollama error: {e}")
    
    return None