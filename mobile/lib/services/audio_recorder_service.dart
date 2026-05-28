import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class AudioRecorderService {
  static final AudioRecorder _recorder = AudioRecorder();
  static String? _currentFilePath;
  
  /// Vérifier les permissions
  static Future<bool> hasPermission() async {
    return await _recorder.hasPermission();
  }
  
  /// Commencer l'enregistrement
  static Future<void> startRecording() async {
    if (!await _recorder.hasPermission()) {
      throw Exception('Permission microphone refusée');
    }
    
    final directory = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    _currentFilePath = path.join(directory.path, 'recording_$timestamp.m4a');
    
    await _recorder.start(
      RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 16000,
      ),
      path: _currentFilePath!,
    );
  }
  
  /// Arrêter l'enregistrement et retourner le fichier
  static Future<File> stopRecording() async {
    final path = await _recorder.stop();
    if (path == null) {
      throw Exception('Enregistrement vide');
    }
    return File(path);
  }
  
  /// Annuler l'enregistrement
  static Future<void> cancelRecording() async {
    await _recorder.cancel();
    _currentFilePath = null;
  }
}