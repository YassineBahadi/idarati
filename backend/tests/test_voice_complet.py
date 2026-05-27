import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import requests

BASE_URL = "http://localhost:8015"

def test_voice_with_file():
    """Teste l'endpoint /ia/voice avec un fichier audio"""
    
    print("\n" + "="*60)
    print("🎤 TEST DE L'ENDPOINT /ia/voice")
    print("="*60)
    
    audio_path = "test_audio.wav"
    
    if not os.path.exists(audio_path):
        print(f"\n❌ Fichier {audio_path} non trouvé!")
        print("\n📌 Pour créer un fichier test:")
        print("   1. Lance: python record_test_audio.py 5")
        print("   2. Parle: 'bghit njedded carte nationale'")
        print("   3. Relance ce test")
        return
    
    print(f"\n📁 Fichier audio: {audio_path}")
    print("🔄 Envoi au backend...")
    
    with open(audio_path, "rb") as f:
        files = {"audio": (audio_path, f, "audio/wav")}
        response = requests.post(f"{BASE_URL}/ia/voice", files=files)
    
    if response.status_code == 200:
        data = response.json()
        print("\n✅ RÉSULTAT:")
        print(f"   📝 Transcription: {data.get('transcription', 'N/A')}")
        print(f"   💬 Réponse: {data.get('reponse', 'N/A')}")
        print(f"   📄 Documents: {data.get('documents', [])}")
        print(f"   📊 Confiance: {data.get('confiance', 0)}")
        
        if data.get('checklist'):
            print(f"   ✅ Checklist: {len(data['checklist'])} documents")
            for item in data['checklist']:
                print(f"      - {item['nom']}")
    else:
        print(f"\n❌ Erreur: {response.status_code}")
        print(response.text)

if __name__ == "__main__":
    test_voice_with_file()