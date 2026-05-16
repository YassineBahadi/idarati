import 'dart:io';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:just_audio/just_audio.dart';
import '../services/api_service.dart';

class VocalScreen extends StatefulWidget {
  const VocalScreen({super.key});

  @override
  State<VocalScreen> createState() => _VocalScreenState();
}

class _VocalScreenState extends State<VocalScreen> {

  static const Color vertFonce = Color(0xFF1B4332);
  static const Color orDore   = Color(0xFFB8860B);
  static const Color beigeClair = Color(0xFFF5F0E8);

  final AudioRecorder _recorder = AudioRecorder();
  final ApiService _apiService  = ApiService();

  bool   _estEnregistrement = false;
  String _audioPath         = '';
  DateTime? _debutEnregistrement;
  List<Map<String, String>> _messages = [];

  // ===== DÉMARRER =====
  Future<void> _demarrerEnregistrement() async {
    final permission = await Permission.microphone.request();
    if (!permission.isGranted) {
      _afficherErreur('Permission micro refusée');
      return;
    }

    final directory = await getTemporaryDirectory();
    _audioPath = '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: _audioPath,
    );

    _debutEnregistrement = DateTime.now();

    setState(() {
      _estEnregistrement = true;
    });
  }

  // ===== ARRÊTER ET ENVOYER =====
  Future<void> _arreterEtEnvoyer() async {

    if (_debutEnregistrement != null) {
      final duree = DateTime.now().difference(_debutEnregistrement!);
      if (duree.inSeconds < 2) {
        await Future.delayed(
          Duration(milliseconds: 2000 - duree.inMilliseconds)
        );
      }
    }

    await _recorder.stop();

    setState(() {
      _estEnregistrement = false;
    });

    final resultat = await _apiService.transcribeAudio(_audioPath);

    final texteUtilisateur = resultat['texte_utilisateur'] ?? '';
    final reponseIA        = resultat['reponse'] ?? '';

    setState(() {
      if (texteUtilisateur.isNotEmpty) {
        _messages.add({'type': 'user', 'text': texteUtilisateur});
      }
      if (reponseIA.isNotEmpty) {
        _messages.add({'type': 'bot', 'text': reponseIA});
      }
    });

    if (resultat['audio_base64'] != null) {
      await _jouerAudioReponse(resultat['audio_base64']!);
    }
  }

  // ===== JOUER AUDIO =====
  Future<void> _jouerAudioReponse(String audioHex) async {
    try {
      final audioBytes = _hexToBytes(audioHex);
      final tempDir  = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/reponse.mp3');
      await tempFile.writeAsBytes(audioBytes);

      final player = AudioPlayer();
      await player.setFilePath(tempFile.path);
      await player.play();
    } catch (e) {
      print('Erreur lecture audio: $e');
    }
  }

  // ===== HEX → BYTES =====
  List<int> _hexToBytes(String hex) {
    final result = <int>[];
    for (var i = 0; i < hex.length; i += 2) {
      result.add(int.parse(hex.substring(i, i + 2), radix: 16));
    }
    return result;
  }

  // ===== ERREUR =====
  void _afficherErreur(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // ===== INTERFACE =====
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beigeClair,

      appBar: AppBar(
        backgroundColor: beigeClair,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: vertFonce,
            child: const Icon(Icons.account_balance, color: Colors.white, size: 18),
          ),
        ),
        title: const Text(
          'IDARATI',
          style: TextStyle(
            color: vertFonce,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: 3,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.mic, color: vertFonce),
            onPressed: () {},
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [

            // ===== MESSAGES =====
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  final isUser  = message['type'] == 'user';

                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.all(14),
                      constraints: const BoxConstraints(maxWidth: 280),
                      decoration: BoxDecoration(
                        color: isUser ? orDore : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 5),
                        ],
                      ),
                      child: Text(
                        message['text'] ?? '',
                        style: TextStyle(
                          color: isUser ? Colors.white : vertFonce,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // ===== ONDES =====
            if (_estEnregistrement)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(9, (index) {
                    final heights = [20.0, 35.0, 50.0, 65.0, 80.0, 65.0, 50.0, 35.0, 20.0];
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: 6,
                      height: heights[index],
                      decoration: BoxDecoration(
                        color: index == 4
                            ? vertFonce
                            : vertFonce.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }),
                ),
              ),

            // ===== MICRO =====
            Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: Center(
                child: AvatarGlow(
                  endRadius: 60.0,
                  animate: _estEnregistrement,
                  glowColor: orDore,
                  duration: const Duration(milliseconds: 2000),
                  repeat: true,
                  child: GestureDetector(
                    onTap: _estEnregistrement
                        ? _arreterEtEnvoyer
                        : _demarrerEnregistrement,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: const BoxDecoration(
                        color: orDore,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _estEnregistrement ? Icons.stop : Icons.mic,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }
}