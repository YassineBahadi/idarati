import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'signup_step3_screen.dart';

class SignupStep2Screen extends StatefulWidget {
  static const routeName = '/signup-step-2';

  const SignupStep2Screen({super.key});

  @override
  State<SignupStep2Screen> createState() => _SignupStep2ScreenState();
}

class _SignupStep2ScreenState extends State<SignupStep2Screen> {
  String selectedMode = 'classic'; // 'classic' or 'vocal'
  String selectedLanguage = 'FR';

  void _next() {
    Navigator.pushNamed(context, SignupStep3Screen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header vert
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              decoration: const BoxDecoration(
                color: AppColors.backgroundTop,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ligne retour + "Informations"
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Informations',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Badge "Étape 2 sur 3"
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Étape 2 sur 3',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // INDICATEUR DE PROGRESSION (3 étapes)
                  Row(
                    children: [
                      // Étape 1 - Terminée
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 18,
                                color: AppColors.backgroundTop,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Étape 1',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Trait entre étape 1 et 2
                      Expanded(
                        child: Container(
                          height: 2,
                          color: Colors.white.withOpacity(0.6),
                        ),
                      ),
                      // Étape 2 - En cours (trait jaune)
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6A017),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  '2',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Étape 2',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            // Petit trait jaune sous l'étape 2
                            Container(
                              width: 30,
                              height: 2,
                              margin: const EdgeInsets.only(top: 4),
                              color: const Color(0xFFE6A017),
                            ),
                          ],
                        ),
                      ),
                      // Trait entre étape 2 et 3
                      Expanded(
                        child: Container(
                          height: 2,
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                      // Étape 3 - À venir
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text(
                                  '3',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Étape 3',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Titre
                  const Text(
                    'Mode d\'accès',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Sous-titre
                  const Text(
                    'Comment souhaitez-vous naviguer ?',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),

            // Contenu (le reste reste identique)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Message d'information
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F7F2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE0ECD0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 20,
                            color: Color(0xFF7A9E7A),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Vous pouvez changer de mode à tout moment depuis les paramètres.',
                              style: TextStyle(
                                color: const Color(0xFF4A6B4A),
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Mode Classique
                    const Text(
                      'RECOMMANDÉ',
                      style: TextStyle(
                        color: Color(0xFFE6A017),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedMode = 'classic';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: selectedMode == 'classic'
                              ? const Color(0xFFE8F5E9)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selectedMode == 'classic'
                                ? AppColors.highlight
                                : const Color(0xFFE5E5E5),
                            width: selectedMode == 'classic' ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: selectedMode == 'classic'
                                    ? AppColors.backgroundTop
                                    : const Color(0xFFF0F0F0),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.touch_app,
                                size: 28,
                                color: selectedMode == 'classic'
                                    ? Colors.white
                                    : const Color(0xFF9E9E9E),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Mode Classique',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.scaffold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Navigation tactile avec textes et menus. Idéal si vous êtes à l\'aise avec les applications mobiles.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: const Color(0xFF757575),
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.bookmark,
                                        size: 14,
                                        color: Color(0xFF9E9E9E),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Français - English - Darija',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: const Color(0xFF9E9E9E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (selectedMode == 'classic')
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: AppColors.highlight,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Mode Vocal
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedMode = 'vocal';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: selectedMode == 'vocal'
                              ? const Color(0xFFE8F5E9)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selectedMode == 'vocal'
                                ? AppColors.highlight
                                : const Color(0xFFE5E5E5),
                            width: selectedMode == 'vocal' ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: selectedMode == 'vocal'
                                    ? AppColors.backgroundTop
                                    : const Color(0xFFF0F0F0),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.mic,
                                size: 28,
                                color: selectedMode == 'vocal'
                                    ? Colors.white
                                    : const Color(0xFF9E9E9E),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Mode Vocal',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.scaffold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Parlez pour naviguer, sans avoir besoin de lire ni d\'écrire. Conçu pour tous.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: const Color(0xFF757575),
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.bookmark,
                                        size: 14,
                                        color: Color(0xFF9E9E9E),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Darija - Amazigh',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: const Color(0xFF9E9E9E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (selectedMode == 'vocal')
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: AppColors.highlight,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Section Langue
                    const Text(
                      'LANGUE',
                      style: TextStyle(
                        color: Color(0xFF9E9E9E),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildLanguageButton(
                          code: 'FR',
                          name: 'Français',
                          isSelected: selectedLanguage == 'FR',
                        ),
                        const SizedBox(width: 12),
                        _buildLanguageButton(
                          code: 'EN',
                          name: 'English',
                          isSelected: selectedLanguage == 'EN',
                        ),
                        const SizedBox(width: 12),
                        _buildLanguageButton(
                          code: 'ع',
                          name: 'Arabic',
                          isSelected: selectedLanguage == 'ع',
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Bouton Continuer
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _next,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.scaffold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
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
                            Icon(Icons.arrow_forward, size: 18),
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

  Widget _buildLanguageButton({
    required String code,
    required String name,
    required bool isSelected,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedLanguage = code;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.backgroundTop : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.highlight : const Color(0xFFE5E5E5),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(
                code,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.scaffold,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                name,
                style: TextStyle(
                  color: isSelected ? Colors.white70 : const Color(0xFF757575),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
