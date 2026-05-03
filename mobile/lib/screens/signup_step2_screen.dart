import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_header.dart';
import '../widgets/selection_card.dart';
import 'signup_step3_screen.dart';

class SignupStep2Screen extends StatefulWidget {
  static const routeName = '/signup-step-2';

  const SignupStep2Screen({super.key});

  @override
  State<SignupStep2Screen> createState() => _SignupStep2ScreenState();
}

class _SignupStep2ScreenState extends State<SignupStep2Screen> {
  bool classic = true;
  String language = 'FR';

  void _next() {
    Navigator.pushNamed(context, SignupStep3Screen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: const BoxDecoration(
                color: AppColors.backgroundTop,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: ProgressHeader(
                title: 'Mode d’accès',
                subtitle: 'Comment souhaitez-vous naviguer ?',
                backLabel: 'Informations',
                step: 2,
                total: 3,
                onBack: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3FBF6),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFDDEFDE)),
                      ),
                      child: const Text(
                        'Vous pouvez changer de mode à tout moment depuis les paramètres.',
                        style: TextStyle(
                          color: Color(0xFF556D5B),
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SelectionCard(
                      selected: classic,
                      title: 'Mode Classique',
                      subtitle:
                          'Navigation tactile avec textes et menus. Idéal si vous êtes à l’aise avec les applications mobiles.',
                      label: 'Français · العربية · Darija',
                      icon: Icons.menu,
                      onTap: () {
                        setState(() {
                          classic = true;
                        });
                      },
                    ),
                    SelectionCard(
                      selected: !classic,
                      title: 'Mode Vocal',
                      subtitle:
                          'Parlez pour naviguer, sans avoir besoin de lire ni d’écrire. Conçu pour tous.',
                      label: 'Darija · Amazigh',
                      icon: Icons.mic,
                      onTap: () {
                        setState(() {
                          classic = false;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Langue',
                      style: TextStyle(
                        color: AppColors.scaffold,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _languageButton('FR', 'Français'),
                        const SizedBox(width: 10),
                        _languageButton('ع', 'العربية'),
                        const SizedBox(width: 10),
                        _languageButton('د', 'Darija'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _next,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.scaffold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Continuer',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_ios, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _languageButton(String text, String label) {
    final selected = language == text;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            language = text;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.scaffold : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDDEFE0), width: 1.3),
          ),
          child: Column(
            children: [
              Text(
                text,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.scaffold,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white70 : const Color(0xFF7A8B7A),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
