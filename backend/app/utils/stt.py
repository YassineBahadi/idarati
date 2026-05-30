import whisper
import tempfile
import os
import re
import logging
from typing import Optional

logging.basicConfig(level=logging.INFO)

MODEL_SIZE = "small"

_model = None


def load_model():
    """
    Charge Whisper une seule fois.
    """

    global _model

    if _model is None:
        logging.info(
            f"🔄 Chargement modèle Whisper : {MODEL_SIZE}"
        )

        _model = whisper.load_model(MODEL_SIZE)

        logging.info(
            "✅ Modèle Whisper chargé"
        )

    return _model


def normalize_text(text: str) -> str:
    """
    Nettoyage léger du texte.
    """

    if not text:
        return ""

    text = text.strip()

    text = re.sub(
        r"\s+",
        " ",
        text
    )

    return text


def transcribe_audio(
    audio_bytes: bytes,
    language: Optional[str] = "ar"
) -> str:
    """
    Transcription audio -> texte avec Whisper.
    """

    model = load_model()

    temp_file = None

    try:

        if not audio_bytes:

            logging.warning(
                "⚠️ Audio vide reçu"
            )

            return ""

        logging.info(
            f"🎤 Audio reçu : {len(audio_bytes)} bytes"
        )

        with tempfile.NamedTemporaryFile(
            delete=False,
            suffix=".m4a"
        ) as temp_audio:

            temp_audio.write(audio_bytes)

            temp_file = temp_audio.name

        logging.info(
            f"📁 Fichier temporaire : {temp_file}"
        )

        result = model.transcribe(
            temp_file,
            language=language,
            task="transcribe",
            fp16=False
        )

        logging.info(
            "========== WHISPER =========="
        )

        logging.info(result)

        logging.info(
            "============================="
        )

        detected_language = result.get(
            "language",
            "unknown"
        )

        logging.info(
            f"🌍 Langue détectée : {detected_language}"
        )

        text = normalize_text(
            result.get(
                "text",
                ""
            )
        )

        logging.info(
            f"📝 Texte détecté : [{text}]"
        )

        return text

    except Exception as e:

        logging.exception(
            f"❌ Erreur Whisper : {str(e)}"
        )

        return ""

    finally:

        if (
            temp_file
            and os.path.exists(temp_file)
        ):
            try:
                os.remove(temp_file)
            except Exception:
                pass