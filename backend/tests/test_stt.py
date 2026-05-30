import sys
import os

# =========================
# UTF-8 WINDOWS FIX
# =========================
sys.stdout.reconfigure(encoding="utf-8")

# =========================
# PROJECT PATH
# =========================
sys.path.append(
    os.path.dirname(
        os.path.dirname(
            os.path.abspath(__file__)
        )
    )
)

from app.utils.stt import transcribe_audio


# =========================
# RTL FIX FUNCTION
# =========================
def save_rtl_html(text: str):
    """
    Sauvegarde le texte arabe dans un fichier HTML
    pour affichage correct RTL.
    """

    html_content = f"""
    <!DOCTYPE html>
    <html lang="ar" dir="rtl">
    <head>
        <meta charset="UTF-8">
        <title>Whisper Result</title>
    </head>
    <body style="
        font-size: 32px;
        font-family: Arial;
        direction: rtl;
        text-align: right;
        margin: 40px;
    ">
        <p>{text}</p>
    </body>
    </html>
    """

    with open("output.html", "w", encoding="utf-8") as f:
        f.write(html_content)


# =========================
# TEST
# =========================
def test_whisper_with_sample_audio():

    audio_path = "test_audio.wav"

    if not os.path.exists(audio_path):
        print("⚠️ test_audio.wav introuvable")
        return

    try:

        print("\n🎧 Lecture audio...\n")

        with open(audio_path, "rb") as f:
            audio_bytes = f.read()

        texte = transcribe_audio(
            audio_bytes,
            language="ar"
        )

        # =========================
        # TERMINAL OUTPUT
        # =========================
        print("================================")
        print("📝 TRANSCRIPTION")
        print("================================\n")

        # PowerShell inverse parfois RTL
        # donc on écrit aussi dans fichiers
        print(texte)

        # =========================
        # TXT OUTPUT
        # =========================
        with open("output.txt", "w", encoding="utf-8") as f:
            f.write(texte)

        # =========================
        # HTML OUTPUT (BEST)
        # =========================
        save_rtl_html(texte)

        print("\n✅ output.txt créé")
        print("✅ output.html créé")

        print("\n👉 Ouvre output.html dans Chrome")
        print("👉 Le texte arabe sera affiché correctement")

    except Exception as e:
        print(f"\n❌ Erreur : {e}")


# =========================
# MAIN
# =========================
if __name__ == "__main__":
    test_whisper_with_sample_audio()