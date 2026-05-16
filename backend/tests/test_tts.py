# backend/tests/test_tts.py

import os
import sys

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from app.utils.tts import synthetise_audio


def test_tts_genere_audio():
    """
    Test interactif :
    l'utilisateur écrit un texte au clavier
    → génération du MP3
    """

    # Demande le texte à l'utilisateur
    texte_test = input("\n📝 Entre le texte à transformer en audio :\n> ")

    # Vérifie que le texte n'est pas vide
    assert texte_test.strip() != "", "❌ Tu dois entrer un texte !"

    print(f"\n⏳ Génération audio pour : {texte_test}")

    # Génération audio
    audio_bytes = synthetise_audio(texte_test)

    # Vérifications
    assert isinstance(audio_bytes, bytes), "❌ Le résultat n'est pas des bytes !"
    assert len(audio_bytes) > 0, "❌ L'audio est vide !"

    # Sauvegarde MP3
    output_path = "tests/reponse_test.mp3"

    with open(output_path, "wb") as f:
        f.write(audio_bytes)

    print("\n✅ Audio généré avec succès !")
    print(f"📁 Fichier sauvegardé : {output_path}")
    print(f"📊 Taille : {len(audio_bytes)} bytes")
    print("🎵 Ouvre le fichier MP3 pour écouter !")