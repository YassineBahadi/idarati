import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_header.dart';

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
                title: 'Connexion',
                subtitle: 'Vérifiez votre CIN',
                backLabel: 'Retour',
                step: 1,
                total: 2,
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
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3FBF6),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFDDEFDE)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFE5E5E5),
                              ),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 60,
                                  color: Color(0xFFCCCCCC),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Photo du CIN',
                                  style: TextStyle(
                                    color: Color(0xFF999999),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () {},
                                  child: const Text(
                                    'Appuyez pour scanner',
                                    style: TextStyle(
                                      color: AppColors.highlight,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Numéro CIN',
                            style: TextStyle(
                              color: AppColors.scaffold,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _cinController,
                            style: const TextStyle(color: AppColors.scaffold),
                            decoration: InputDecoration(
                              hintText: 'Ex: AB123456',
                              hintStyle: const TextStyle(
                                color: Color(0xFF7A8B7A),
                              ),
                              prefixIcon: const Icon(
                                Icons.credit_card,
                                color: Color(0xFF5F795F),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 18,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Date de naissance',
                            style: TextStyle(
                              color: AppColors.scaffold,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _dateController,
                            style: const TextStyle(color: AppColors.scaffold),
                            decoration: InputDecoration(
                              hintText: 'JJ / MM / AAAA',
                              hintStyle: const TextStyle(
                                color: Color(0xFF7A8B7A),
                              ),
                              prefixIcon: const Icon(
                                Icons.calendar_today,
                                color: Color(0xFF5F795F),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 18,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF6E6),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFFFE3B6),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Icon(
                                  Icons.info_outline,
                                  color: Color(0xFFB7791F),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Vos données sont chiffrées et protégées conformément à la réglementation marocaine.',
                                    style: TextStyle(
                                      color: Color(0xFF7D6428),
                                      fontSize: 13,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  '/login-verification',
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.scaffold,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.lock, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    'Vérifier & Accéder',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: Text(
                              'Pas encore de compte? S\'inscrire',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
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
