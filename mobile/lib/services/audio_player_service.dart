import 'package:flutter_sound/flutter_sound.dart';
import 'dart:io';

class AudioPlayerService {
  static final FlutterSoundPlayer _player = FlutterSoundPlayer();
  static bool _init = false;

  static Future<void> init() async {
    if (!_init) {
      await _player.openPlayer();
      _init = true;
    }
  }

  static Future<void> playFile(File file) async {
    await init();
    await _player.startPlayer(
      fromURI: file.path,
      codec: Codec.mp3,
    );
  }

  static Future<void> stop() async {
    await _player.stopPlayer();
  }

  static Future<void> dispose() async {
    await _player.closePlayer();
    _init = false;
  }
}