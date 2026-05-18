import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class VisualTrackingScreen extends StatelessWidget {
  static const routeName = '/analphabete/tracking';

  const VisualTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      _TrackingStep('Documents', Icons.description, Colors.green, true),
      _TrackingStep('Rendez-vous', Icons.calendar_month, Colors.green, true),
      _TrackingStep('En cours', Icons.hourglass_top, Colors.orange, false),
      _TrackingStep('Pret', Icons.check_circle, Colors.grey, false),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        title: const Text('Suivi'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const Icon(Icons.track_changes, color: AppColors.highlight, size: 90),
            const SizedBox(height: 14),
            const Text(
              'Votre dossier avance',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.scaffold,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 28),
            for (final step in steps) _StepCard(step: step),
            const SizedBox(height: 24),
            SizedBox(
              height: 62,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                icon: const Icon(Icons.home, size: 26),
                label: const Text('Accueil'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackingStep {
  const _TrackingStep(this.label, this.icon, this.color, this.done);

  final String label;
  final IconData icon;
  final Color color;
  final bool done;
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step});

  final _TrackingStep step;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: step.color.withOpacity(0.35), width: 2),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: step.color.withOpacity(0.15),
            child: Icon(step.icon, color: step.color, size: 34),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              step.label,
              style: const TextStyle(
                color: AppColors.scaffold,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Icon(
            step.done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: step.color,
            size: 34,
          ),
        ],
      ),
    );
  }
}
