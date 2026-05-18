import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'visual_tracking_screen.dart';

class SimpleMapScreen extends StatelessWidget {
  static const routeName = '/analphabete/map';

  const SimpleMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        title: const Text('Agence proche'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1F1EA),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: const Color(0xFFC6DFD1)),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 60,
                        left: 28,
                        right: 28,
                        child: Container(height: 12, color: Colors.white),
                      ),
                      Positioned(
                        top: 170,
                        left: 40,
                        right: 20,
                        child: Container(height: 12, color: Colors.white),
                      ),
                      Positioned(
                        bottom: 120,
                        left: 20,
                        right: 50,
                        child: Container(height: 12, color: Colors.white),
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 94,
                              height: 94,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE64A4A),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.location_on,
                                color: Colors.white,
                                size: 56,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Text(
                                'Centre administratif Essaouira',
                                style: TextStyle(
                                  color: AppColors.scaffold,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    VisualTrackingScreen.routeName,
                  ),
                  icon: const Icon(Icons.check_circle, size: 28),
                  label: const Text('J ai compris'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
