import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import requests
import base64

def test_voice_endpoint_with_file():
    """
    Teste l'endpoint /ia/voice avec un fichier audio local.
    """
    
    # 1. Prépare le fichier audio
    audio_path = "test_audio.wav"  # Change selon ton fichier
    
    if not os.path.exists(audio_path):
        print(f"❌ Fichier {audio_path} non trouvé.")
        print("Crée un fichier test avec record_test_audio.py")
        return
    
    # 2. Envoie au backend
    url = "http://localhost:8015/ia/voice"
    
    with open(audio_path, "rb") as f:
        files = {"audio": (audio_path, f, "audio/wav")}
        data = {"user_id": 1}  # Optionnel
        
        response = requests.post(url, files=files, data=data)
    
    # 3. Affiche la réponse
    if response.status_code == 200:
        result = response.json()
        print("\n✅ Réponse reçue:")
        print(f"   📝 Transcription: {result.get('transcription', 'N/A')}")
        print(f"   💬 Réponse: {result.get('reponse', 'N/A')}")
        print(f"   📄 Documents: {result.get('documents', [])}")
        print(f"   📊 Confiance: {result.get('confiance', 0)}")
    else:
        print(f"❌ Erreur: {response.status_code}")
        print(response.text)

if __name__ == "__main__":
    test_voice_endpoint_with_file()