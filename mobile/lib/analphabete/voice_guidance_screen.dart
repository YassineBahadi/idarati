import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'visual_documents_screen.dart';

class VoiceGuidanceScreen extends StatefulWidget {
  static const routeName = '/analphabete/voice';

  const VoiceGuidanceScreen({super.key});

  @override
  State<VoiceGuidanceScreen> createState() => _VoiceGuidanceScreenState();
}

class _VoiceGuidanceScreenState extends State<VoiceGuidanceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      lowerBound: 0.88,
      upperBound: 1.08,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = ModalRoute.of(context)?.settings.arguments as String? ?? 'CIN';

    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        title: Text(service),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              ScaleTransition(
                scale: _controller,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    color: AppColors.highlight,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.highlight.withOpacity(0.3),
                        blurRadius: 35,
                        spreadRadius: 12,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.mic, color: Colors.white, size: 92),
                ),
              ),
              const SizedBox(height: 42),
              const Text(
                'Parlez maintenant',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.scaffold,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Simulation du guidage vocal',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF6A7B70), fontSize: 18),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    VisualDocumentsScreen.routeName,
                    arguments: service,
                  ),
                  icon: const Icon(Icons.arrow_forward, size: 28),
                  label: const Text('Continuer'),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.home, size: 24),
                  label: const Text('Retour'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
