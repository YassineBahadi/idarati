import 'dart:io';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../services/ia_service.dart';
import '../services/tts_service.dart';
import '../services/audio_recorder_service.dart';
import 'guided_flow_args.dart';
import 'visual_documents_screen.dart';
import '../services/audio_player_service.dart';

import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class VoiceGuidanceScreen extends StatefulWidget {
  static const routeName = '/analphabete/voice';

  const VoiceGuidanceScreen({super.key});

  @override
  State<VoiceGuidanceScreen> createState() => _VoiceGuidanceScreenState();
}

class _VoiceGuidanceScreenState extends State<VoiceGuidanceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  
  // États
  bool _isRecording = false;
  bool _isProcessing = false;
  bool _isSpeaking = false;
  IAResponse? _iaResponse;
  String _currentMessage = "اشنو بغيت تدير؟";
  String _currentSubtitle = "تكلّم معايا باش نعاونك";
   String? _iaResponseText;
  String? _transcription;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      lowerBound: 0.88,
      upperBound: 1.08,
    )..repeat(reverse: true);
    
    // Initialiser TTS
    TTSService.init();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    TTSService.stop();
    super.dispose();
  }
  
  Future<void> _startRecording() async {
    final hasPermission = await AudioRecorderService.hasPermission();
    if (!hasPermission) {
      _showSnack('عذراً، ماعنديش صلاحية للميكروفون');
      return;
    }
    
    setState(() {
      _isRecording = true;
      _currentMessage = "كتسمع فيك...";
      _currentSubtitle = "تكلّم دابا";
      _controller.repeat(reverse: true);
    });
    
    await AudioRecorderService.startRecording();
    
    // Arrêter automatiquement après 10 secondes
    Future.delayed(const Duration(seconds: 10), () {
      if (_isRecording) {
        _stopRecordingAndProcess();
      }
    });
  }
  
Future<void> _stopRecordingAndProcess() async {
  if (!_isRecording) return;

  setState(() {
    _isRecording = false;
    _isProcessing = true;
    _currentMessage = "تالا بينا شوية...";
    _currentSubtitle = "كتفهم السؤال ديالك";
  });

  try {
    // Stop audio recording
    final audioFile = await AudioRecorderService.stopRecording();

    // Send to backend
    final response =
        await IAService.sendAudioWithAudioReturn(audioFile);

    if (!mounted) return;

    setState(() {
      _iaResponseText = response.reponseTexte;
      _transcription = response.transcription;

      _isProcessing = false;

      _currentMessage = response.reponseTexte.isNotEmpty
          ? response.reponseTexte
          : "سمح ليا، ما فهمتش الطلب";

      _currentSubtitle = response.transcription.isNotEmpty
          ? response.transcription
          : "هاد شنو خاصك تدير";
    });

    // Play backend audio if exists
    if (response.audioBytes != null) {
      await _playAudioFromBytes(response.audioBytes!);
    } else {
      // Fallback local TTS
      await TTSService.speak(response.reponseTexte);
    }

  } catch (e) {

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
      _currentMessage =
          "عذراً، ما فهمتش. عاود تكلّم؟";
      _currentSubtitle =
          "ضغط على الميكروفون باش تهضر";
    });

    _showSnack(
      'ما قدرناش نفهمو السؤال. عاود جرب',
    );

    print("VOICE ERROR: $e");
  }
}

Future<void> _playAudioFromBytes(
  Uint8List audioBytes,
) async {

  try {

    final directory =
        await getTemporaryDirectory();

    final filePath = path.join(
      directory.path,
      'response_${DateTime.now().millisecondsSinceEpoch}.mp3',
    );

    final file = File(filePath);

    await file.writeAsBytes(audioBytes);

    await AudioPlayerService.playFile(file);

  } catch (e) {

    print("AUDIO PLAY ERROR: $e");

    // fallback
    if (_iaResponseText != null) {
      await TTSService.speak(_iaResponseText!);
    }
  }
}
  
  void _monitorSpeech() async {
    setState(() => _isSpeaking = true);
    
    // Vérifier toutes les 200ms si le TTS a fini
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 200));
      if (!mounted) return false;
      final speaking = await TTSService.isSpeaking();
      if (!speaking && mounted) {
        setState(() => _isSpeaking = false);
        return false;
      }
      return true;
    });
  }
  
  void _cancelRecording() async {
    if (_isRecording) {
      await AudioRecorderService.startRecording();
      setState(() {
        _isRecording = false;
        _currentMessage = "اشنو بغيت تدير؟";
        _currentSubtitle = "تكلّم معايا باش نعاونك";
      });
    }
  }
  
  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as GuidedFlowArgs?;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          args?.demarche.categorie.isEmpty ?? true
              ? 'مرشد صوتي'
              : (args?.demarche.categorie ?? 'خدمة'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            TTSService.stop();
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              
              // Animation du micro avec état
              GestureDetector(
                onTap: _isRecording ? _stopRecordingAndProcess : 
                       (_isProcessing ? null : _startRecording),
                onLongPressCancel: _cancelRecording,
                child: ScaleTransition(
                  scale: _controller,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isRecording
                            ? [Colors.red, Colors.redAccent]
                            : (_isProcessing
                                ? [Colors.orange, Colors.orangeAccent]
                                : [const Color(0xFF1A7F64), const Color(0xFF0D5C48)]),
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_isRecording ? Colors.red : const Color(0xFF1A7F64))
                              .withOpacity(0.4),
                          blurRadius: 35,
                          spreadRadius: 12,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Container(
                        color: Colors.transparent,
                        child: Icon(
                          _isRecording ? Icons.stop : 
                          (_isProcessing ? Icons.hourglass_empty : Icons.mic),
                          color: Colors.white,
                          size: 70,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 36),
              
              // Indicateur d'enregistrement/processing
              if (_isRecording)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('تسجيل...', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              
              if (_isProcessing)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'جاري المعالجة...',
                    style: TextStyle(color: Colors.orange),
                  ),
                ),
              
              if (_isSpeaking)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A7F64).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.volume_up, size: 16, color: Color(0xFF1A7F64)),
                      SizedBox(width: 8),
                      Text('كتقرا الجواب...', style: TextStyle(color: Color(0xFF1A7F64))),
                    ],
                  ),
                ),
              
              const SizedBox(height: 20),
              
              // Message principal
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      _currentMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF1A2E35),
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _currentSubtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF6B7E82),
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Afficher la checklist si disponible
              if (_iaResponse != null && _iaResponse!.checklist.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '📋 الوثائق المطلوبة:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      ..._iaResponse!.checklist.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              item.checked ? Icons.check_circle : Icons.circle_outlined,
                              size: 18,
                              color: item.checked ? Colors.green : Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(item.nom)),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              
              const Spacer(),
              
              // Bouton Voir les documents
              if (_iaResponse != null && _iaResponse!.demarcheId != null)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      TTSService.stop();
                      if (args != null) {
                        Navigator.pushNamed(
                          context,
                          VisualDocumentsScreen.routeName,
                          arguments: args,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A7F64),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.visibility, color: Colors.white),
                        SizedBox(width: 12),
                        Text(
                          'شوف الوثائق و الاجراءات',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              
              const SizedBox(height: 12),
              
              // Bouton Re-parler
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: _isRecording || _isProcessing ? null : _startRecording,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1A7F64), width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.refresh,
                        size: 20,
                        color: _isRecording || _isProcessing ? Colors.grey : const Color(0xFF1A7F64),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'عاود تكلّم',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _isRecording || _isProcessing ? Colors.grey : const Color(0xFF1A7F64),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}