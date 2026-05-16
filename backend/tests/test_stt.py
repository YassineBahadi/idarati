# backend/tests/test_stt.py

import os
import sys

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from app.utils.stt import transcribe_audio


def test_stt_avec_vrai_audio():

    # Chemin direct vers test.mp3 dans le même dossier
    chemin_audio = "tests/test2.mp3"

    print("\n📂 Fichier audio trouvé ✅")
    print("⏳ Envoi à Whisper... attends quelques secondes...")

    with open(chemin_audio, "rb") as f:
        audio_bytes = f.read()

    resultat = transcribe_audio(audio_bytes)

    print("\n" + "="*50)
    print("🎙️ TEXTE TRANSCRIT PAR WHISPER :")
    print(resultat)
    print("="*50)

    assert isinstance(resultat, str)
    assert len(resultat) > 0
    print("\n✅ TEST RÉUSSI ! Whisper fonctionne !")