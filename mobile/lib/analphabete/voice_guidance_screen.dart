import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'guided_flow_args.dart';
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
  int _step = 0;

  final _messages = const [
    'Chno bghiti tdir ?',
    'Smeht lik. Ghadi nwerrik l-wra9.',
    'T9der tzid tsawer dyal الوثائق.',
  ];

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
    final args = ModalRoute.of(context)?.settings.arguments as GuidedFlowArgs?;
    if (args == null) {
      return const Scaffold(body: Center(child: Text('Demarche manquante')));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        title: Text(
          args.demarche.categorie.isEmpty ? 'Guide' : args.demarche.categorie,
        ),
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
                        color: AppColors.highlight.withValues(alpha: 0.3),
                        blurRadius: 35,
                        spreadRadius: 12,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.mic, color: Colors.white, size: 92),
                ),
              ),
              const SizedBox(height: 42),
              Text(
                _messages[_step],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.scaffold,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                args.demarche.nom,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF6A7B70), fontSize: 18),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_step < _messages.length - 1) {
                      setState(() => _step++);
                    } else {
                      Navigator.pushNamed(
                        context,
                        VisualDocumentsScreen.routeName,
                        arguments: args,
                      );
                    }
                  },
                  icon: const Icon(Icons.play_arrow, size: 28),
                  label: Text(
                    _step < _messages.length - 1
                        ? 'Simuler voix'
                        : 'Voir papiers',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    VisualDocumentsScreen.routeName,
                    arguments: args,
                  ),
                  icon: const Icon(Icons.touch_app, size: 24),
                  label: const Text('Choisir avec la main'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
