import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final FlutterTts _flutterTts = FlutterTts();

  static bool _isInitialized = false;
  static bool _isSpeaking = false;

  /// Initialiser le TTS
  static Future<void> init() async {
    if (_isInitialized) return;

    await _flutterTts.setLanguage("ar-MA");
    await _flutterTts.setSpeechRate(0.9);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setVolume(1.0);

    // Callbacks
    _flutterTts.setStartHandler(() {
      _isSpeaking = true;
    });

    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
    });

    _flutterTts.setCancelHandler(() {
      _isSpeaking = false;
    });

    _flutterTts.setErrorHandler((message) {
      _isSpeaking = false;
    });

    _isInitialized = true;
  }

  /// Lire un texte
  static Future<void> speak(String text) async {
    await init();

    await _flutterTts.stop();
    await _flutterTts.speak(text);
  }

  /// Stopper la lecture
  static Future<void> stop() async {
    _isSpeaking = false;
    await _flutterTts.stop();
  }

  /// Etat actuel
  static Future<bool> isSpeaking() async {
    return _isSpeaking;
  }
}