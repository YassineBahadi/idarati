import sys
import os

sys.stdout.reconfigure(encoding="utf-8")

sys.path.append(
    os.path.dirname(
        os.path.dirname(os.path.abspath(__file__))
    )
)

from app.utils.stt import transcribe_audio
from app.database import SessionLocal
from app.services.intention_service import IntentionService


def run_full_pipeline():
    """
    Whisper → Intention detection pipeline
    """

    audio_path = "test_audio.wav"

    if not os.path.exists(audio_path):
        print("⚠️ test_audio.wav introuvable")
        return

    # =========================
    # 1. LOAD AUDIO
    # =========================
    with open(audio_path, "rb") as f:
        audio_bytes = f.read()

    # =========================
    # 2. STT (Whisper)
    # =========================
    print("\n🎧 Étape 1 : Speech-to-Text...\n")

    texte = transcribe_audio(
        audio_bytes,
        language="ar"
    )

    print("\n📝 TEXTE WHISPER:")
    print(texte)

    # =========================
    # 3. INTENTION ANALYSIS
    # =========================
    print("\n🧠 Étape 2 : Intention Analysis...\n")

    db = SessionLocal()
    service = IntentionService(db)

    result = service.analyser_intention(texte)

    print("\n==============================")
    print("🎯 RESULTAT INTENTION")
    print("==============================\n")

    print(f"📄 Texte: {texte}")
    print(f"🏛️ Démarche ID: {result['demarche_id']}")
    print(f"📌 Démarche: {result['demarche_nom']}")
    print(f"⚡ Contexte: {result['contexte']}")
    print(f"📊 Confiance: {result['confiance']}")
    print(f"🔍 Mots: {result['mots_identifies']}")

    db.close()


if __name__ == "__main__":
    run_full_pipeline()