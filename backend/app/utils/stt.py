import whisper
import tempfile
import os
import subprocess
import logging
from typing import Optional

logging.basicConfig(level=logging.DEBUG)

MODEL_SIZE = "base"
_model = None

def load_model():
    global _model
    if _model is None:
        logging.info(f"🔄 Chargement Whisper: {MODEL_SIZE}")
        _model = whisper.load_model(MODEL_SIZE)
    return _model

def convert_to_wav(input_bytes: bytes) -> Optional[bytes]:
    """Convertit l'audio en WAV 16kHz mono via ffmpeg"""
    try:
        with tempfile.NamedTemporaryFile(suffix=".input", delete=False) as f_in:
            f_in.write(input_bytes)
            input_path = f_in.name
        
        output_path = input_path + ".wav"
        
        # Conversion avec ffmpeg
        cmd = [
            "ffmpeg",
            "-i", input_path,
            "-ar", "16000",      # 16kHz
            "-ac", "1",          # Mono
            "-c:a", "pcm_s16le", # PCM 16-bit
            "-y",                # Écraser
            output_path
        ]
        
        subprocess.run(cmd, capture_output=True, check=True)
        
        with open(output_path, "rb") as f:
            wav_bytes = f.read()
        
        # Nettoyer
        os.remove(input_path)
        os.remove(output_path)
        
        return wav_bytes
        
    except Exception as e:
        logging.error(f"Conversion échouée: {e}")
        return None

def transcribe_audio(audio_bytes: bytes, language: Optional[str] = "ar") -> str:
    """Transcription avec conversion préalable"""
    
    # Convertir en WAV si nécessaire
    wav_bytes = convert_to_wav(audio_bytes)
    if wav_bytes is None:
        # Fallback sur l'audio original
        wav_bytes = audio_bytes
    
    model = load_model()
    
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp_file:
        tmp_file.write(wav_bytes)
        tmp_path = tmp_file.name
    
    try:
        result = model.transcribe(
            tmp_path,
            language="ar",
            fp16=False,
            task="transcribe"
        )
        text = result.get("text", "").strip()
        logging.info(f"📝 Transcription Whisper: '{text}'")
        return text
        
    except Exception as e:
        logging.error(f"Erreur transcription: {e}")
        return ""
    finally:
        if os.path.exists(tmp_path):
            os.remove(tmp_path)