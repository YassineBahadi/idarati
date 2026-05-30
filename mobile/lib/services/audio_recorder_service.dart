import 'dart:io';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class AudioRecorderService {
  static final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  static bool _isInitialized = false;

  /// INIT (obligatoire)
  static Future<void> init() async {
    if (!_isInitialized) {
      await _recorder.openRecorder();
      _isInitialized = true;
    }
  }

  /// Permission micro
  static Future<bool> hasPermission() async {
    final status = await Permission.microphone.request();
    return status == PermissionStatus.granted;
  }

/// Start recording (format WAV pour meilleure compatibilité)
static Future<String> startRecording() async {
  await init();
  
  final dir = await getTemporaryDirectory();
  final filePath = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.wav';
  
  await _recorder.startRecorder(
    toFile: filePath,
    codec: Codec.pcm16WAV,  // ← CHANGÉ : WAV au lieu de AAC
  );
  
  return filePath;
}

  /// Stop recording
  static Future<File> stopRecording() async {
    final path = await _recorder.stopRecorder();

    if (path == null) {
      throw Exception("Aucun fichier audio généré");
    }

    return File(path);
  }

  /// Cancel recording
  static Future<void> cancelRecording() async {
    await _recorder.stopRecorder();
  }

  /// Dispose
  static Future<void> dispose() async {
    await _recorder.closeRecorder();
    _isInitialized = false;
  }
}