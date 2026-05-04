import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/idarati_logo.dart';
import 'signup_step1_screen.dart';

class LoginCinScreen extends StatefulWidget {
  static const routeName = '/login-cin';

  const LoginCinScreen({super.key});

  @override
  State<LoginCinScreen> createState() => _LoginCinScreenState();
}

class _LoginCinScreenState extends State<LoginCinScreen> {
  final _cinController = TextEditingController();
  final _dateController = TextEditingController();

  @override
  void dispose() {
    _cinController.dispose();
    _dateController.dispose();
    super.dispose();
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
                  // Ligne retour + "Retour"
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
                        'Retour',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Logo centré
                  const Center(child: IdaratiLogo(height: 70)),
                  const SizedBox(height: 20),

                  // Titre "Connexion"
                  const Center(
                    child: Text(
                      'Connexion',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Sous-titre "Vérifiez votre CIN"
                  const Center(
                    child: Text(
                      'Vérifiez votre CIN',
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Contenu
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5FBF7),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFE0EFE2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ========== ZONE DE SCAN CIN ==========
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFE5E5E5),
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F8EE),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.highlight,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 40,
                                    color: AppColors.highlight,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Placez votre CIN face à la caméra',
                                  style: TextStyle(
                                    color: AppColors.scaffold,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Remplissage automatique',
                                  style: TextStyle(
                                    color: Color(0xFF7A8B7A),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ========== FORMULAIRE MANUEL ==========
                          const Text(
                            'ou saisir manuellement',
                            style: TextStyle(
                              color: Color(0xFF9E9E9E),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Numéro CIN
                          const Text(
                            'Numéro CIN',
                            style: TextStyle(
                              color: AppColors.scaffold,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: TextField(
                              controller: _cinController,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Ex: AB123456',
                                hintStyle: const TextStyle(
                                  color: Color(0xFFBDBDBD),
                                ),
                                prefixIcon: const Icon(
                                  Icons.credit_card,
                                  color: Color(0xFF5F795F),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Date de naissance
                          const Text(
                            'Date de naissance',
                            style: TextStyle(
                              color: AppColors.scaffold,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: TextField(
                              controller: _dateController,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: 'JJ/MM/AAAA',
                                hintStyle: const TextStyle(
                                  color: Color(0xFFBDBDBD),
                                ),
                                prefixIcon: const Icon(
                                  Icons.calendar_today,
                                  color: Color(0xFF5F795F),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ========== MESSAGE DE SÉCURITÉ ==========
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF9EE),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFF5E6C8),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Icon(
                                  Icons.security,
                                  size: 18,
                                  color: Color(0xFFD4A843),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Vos données sont chiffrées et protégées conformément à la réglementation marocaine.',
                                    style: TextStyle(
                                      color: Color(0xFF8B7333),
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

                          // ========== BOUTON VÉRIFIER & ACCÉDER ==========
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                if (_cinController.text.isNotEmpty &&
                                    _dateController.text.isNotEmpty) {
                                  Navigator.pushNamed(
                                    context,
                                    '/login-verification',
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Veuillez remplir tous les champs',
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.scaffold,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Vérifier & Accéder',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // ========== LIEN S'INSCRIRE ==========
                          Center(
                            child: TextButton(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  SignupStep1Screen.routeName,
                                );
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                              ),
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(fontSize: 13),
                                  children: const [
                                    TextSpan(
                                      text: 'Pas encore de compte ? ',
                                      style: TextStyle(
                                        color: Color(0xFF7A8B7A),
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'S\'inscrire',
                                      style: TextStyle(
                                        color: AppColors.highlight,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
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
          ],
        ),
      ),
    );
  }
}
