import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProgressHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String backLabel;
  final int step;
  final int total;
  final VoidCallback? onBack;

  const ProgressHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.backLabel,
    required this.step,
    required this.total,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: onBack ?? () => Navigator.maybePop(context),
              child: Row(
                children: [
                  const Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    backLabel,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(
              'Étape $step sur $total',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const Spacer(),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(total, (index) {
            final completed = index < step;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: index == total - 1 ? 0 : 6),
                height: 4,
                decoration: BoxDecoration(
                  color: completed
                      ? AppColors.highlight
                      : AppColors.panelSurface,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
