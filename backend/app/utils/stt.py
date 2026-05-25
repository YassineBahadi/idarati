import whisper
import tempfile
import os
from typing import Optional

# =========================
# CONFIGURATION
# =========================

MODEL_SIZE = "small"
DEFAULT_LANGUAGE = "ar"

_model = None


# =========================
# LOAD MODEL
# =========================
def get_model():
    """
    Charge Whisper une seule fois en mémoire.
    """

    global _model

    if _model is None:
        print(f"\n🔄 Chargement modèle Whisper : {MODEL_SIZE}")
        _model = whisper.load_model(MODEL_SIZE)
        print("✅ Modèle Whisper chargé\n")

    return _model


# =========================
# TRANSCRIPTION
# =========================
def transcribe_audio(
    audio_bytes: bytes,
    language: Optional[str] = None
) -> str:
    """
    Convertit un audio en texte.
    """

    model = get_model()

    lang = language or DEFAULT_LANGUAGE

    tmp_path = None

    try:
        # =========================
        # TEMP AUDIO FILE
        # =========================
        with tempfile.NamedTemporaryFile(
            suffix=".wav",
            delete=False
        ) as tmp_file:

            tmp_file.write(audio_bytes)
            tmp_path = tmp_file.name

        # =========================
        # WHISPER
        # =========================
        result = model.transcribe(
            tmp_path,
            language=lang,
            task="transcribe",
            fp16=False,
            temperature=0,
            verbose=False
        )

        text = result.get("text", "").strip()

        return text

    except Exception as e:
        print(f"\n❌ Erreur Whisper : {e}")
        return ""

    finally:
        # =========================
        # CLEAN TEMP FILE
        # =========================
        if tmp_path and os.path.exists(tmp_path):
            os.remove(tmp_path)