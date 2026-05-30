from gtts import gTTS
import tempfile
import os


def synthetise_parole(text: str) -> bytes:
    try:
        # 🔥 PROTECTION obligatoire
        if not text or not isinstance(text, str):
            print("TTS ERROR: empty text")
            return None

        text = text.strip()

        if len(text) == 0:
            print("TTS ERROR: empty after strip")
            return None

        # gTTS support arabe + français + anglais
        tts = gTTS(text=text, lang="ar")  # ou "fr"

        with tempfile.NamedTemporaryFile(suffix=".mp3", delete=False) as f:
            path = f.name

        tts.save(path)

        with open(path, "rb") as f:
            audio = f.read()

        os.remove(path)

        return audio

    except Exception as e:
        print("TTS ERROR:", e)
        return None