import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import '../screens/home_screen.dart';
import '../theme/app_theme.dart';
import 'voice_guidance_screen.dart';

class AnalphabeteHomeScreen extends StatelessWidget {
  static const routeName = '/analphabete';

  const AnalphabeteHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      _GuidedService('CIN', Icons.credit_card, const Color(0xFF1A7F64)),
      _GuidedService('Passeport', Icons.travel_explore, const Color(0xFF2D6CDF)),
      _GuidedService('Permis', Icons.directions_car, const Color(0xFFE29C28)),
      _GuidedService('Etat civil', Icons.family_restroom, const Color(0xFF8B5CF6)),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        title: const Text('Mode guide'),
        actions: [
          IconButton(
            onPressed: () {
              AuthSession.logout();
              Navigator.pushNamedAndRemoveUntil(
                context,
                HomeScreen.routeName,
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Deconnexion',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.backgroundTop,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  Icon(Icons.record_voice_over, color: Colors.white, size: 72),
                  SizedBox(height: 12),
                  Text(
                    'Rokaya',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Touchez une image pour commencer',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.95,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              children: [
                for (final service in services)
                  _ServiceButton(
                    service: service,
                    onTap: () => Navigator.pushNamed(
                      context,
                      VoiceGuidanceScreen.routeName,
                      arguments: service.label,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GuidedService {
  const _GuidedService(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class _ServiceButton extends StatelessWidget {
  const _ServiceButton({required this.service, required this.onTap});

  final _GuidedService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: service.color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: service.color.withOpacity(0.25),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(service.icon, color: Colors.white, size: 64),
            const SizedBox(height: 16),
            Text(
              service.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
