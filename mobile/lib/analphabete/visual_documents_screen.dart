import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'simple_map_screen.dart';

class VisualDocumentsScreen extends StatelessWidget {
  static const routeName = '/analphabete/documents';

  const VisualDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final documents = [
      _VisualDocument('Ancienne carte', Icons.credit_card, const Color(0xFF1A7F64)),
      _VisualDocument('Photos', Icons.photo_camera, const Color(0xFF2D6CDF)),
      _VisualDocument('Famille', Icons.family_restroom, const Color(0xFF8B5CF6)),
      _VisualDocument('Residence', Icons.home_work, const Color(0xFFE29C28)),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        title: const Text('Documents'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Preparez ces papiers',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.scaffold,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.92,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              children: [
                for (final document in documents) _DocumentTile(document: document),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 64,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, SimpleMapScreen.routeName),
                icon: const Icon(Icons.location_on, size: 28),
                label: const Text('Trouver agence'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisualDocument {
  const _VisualDocument(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.document});

  final _VisualDocument document;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE0EAE3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: document.color.withOpacity(0.14),
            child: Icon(document.icon, color: document.color, size: 48),
          ),
          const SizedBox(height: 16),
          Text(
            document.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.scaffold,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
