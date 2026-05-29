import whisper
import tempfile
import os

model = None


def load_model():
    global model

    if model is None:
        print("🔄 Chargement modèle Whisper : small")
        model = whisper.load_model("small")
        print("✅ Modèle Whisper chargé")

    return model


def transcribe_audio(audio_bytes, language=None):

    model = load_model()

    temp_file = None

    try:

        # IMPORTANT : .m4a
        with tempfile.NamedTemporaryFile(
            delete=False,
            suffix=".m4a"
        ) as temp_audio:

            temp_audio.write(audio_bytes)
            temp_file = temp_audio.name

        result = model.transcribe(
            temp_file,
            language=language,
            fp16=False
        )

        texte = result["text"].strip()

        print("📝 Transcription:", texte)

        return texte

    except Exception as e:

        print("❌ Erreur Whisper :", str(e))
        return ""

    finally:

        if temp_file and os.path.exists(temp_file):
            os.remove(temp_file)
