import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ServiceDetailScreen extends StatelessWidget {
  static const routeName = '/service-detail';

  const ServiceDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        title: const Text('Detail demarche'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heroCard(),
              const SizedBox(height: 16),
              _infoStrip(),
              const SizedBox(height: 20),
              const Text('Etapes', style: _sectionTitle),
              const SizedBox(height: 12),
              const _DetailStep(
                number: 1,
                title: 'Choisir un centre',
                description: 'Selectionnez la prefecture ou l annexe la plus proche.',
                done: true,
              ),
              const _DetailStep(
                number: 2,
                title: 'Preparer les documents',
                description: 'CIN, justificatif de domicile et photo recente.',
              ),
              const _DetailStep(
                number: 3,
                title: 'Prendre rendez-vous',
                description: 'Choisissez un creneau disponible et confirmez.',
              ),
              const SizedBox(height: 8),
              _documentsCard(),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: const Text('Prendre rendez-vous'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundTop,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.credit_card, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text(
            'Renouvellement CNIE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Procedure simple pour renouveler votre carte nationale avec suivi et rendez-vous.',
            style: TextStyle(color: Color(0xFFDCEBDF), height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _infoStrip() {
    return Row(
      children: const [
        Expanded(
          child: _InfoBadge(
            icon: Icons.schedule_outlined,
            label: '7-14 jours',
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _InfoBadge(
            icon: Icons.payments_outlined,
            label: '75 DH',
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _InfoBadge(
            icon: Icons.verified_outlined,
            label: 'CIN',
          ),
        ),
      ],
    );
  }

  Widget _documentsCard() {
    final docs = [
      'Ancienne CNIE',
      'Photo d identite',
      'Justificatif de domicile',
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Documents requis', style: _sectionTitle),
          const SizedBox(height: 12),
          for (final doc in docs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.mint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: AppColors.highlight,
                      size: 15,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(doc, style: _bodyText)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.beige,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFEADDC4)),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.accent, size: 20),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailStep extends StatelessWidget {
  const _DetailStep({
    required this.number,
    required this.title,
    required this.description,
    this.done = false,
  });

  final int number;
  final String title;
  final String description;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: done ? AppColors.highlight : AppColors.mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: done
                  ? const Icon(Icons.check, color: Colors.white, size: 19)
                  : Text(
                      '$number',
                      style: const TextStyle(
                        color: AppColors.highlight,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _cardTitle),
                const SizedBox(height: 5),
                Text(description, style: _bodyText),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _sectionTitle = TextStyle(
  color: AppColors.textPrimary,
  fontSize: 17,
  fontWeight: FontWeight.w900,
);

const _cardTitle = TextStyle(
  color: AppColors.textPrimary,
  fontSize: 15,
  fontWeight: FontWeight.w800,
);

const _bodyText = TextStyle(
  color: AppColors.textSecondary,
  fontSize: 13,
  height: 1.45,
);
