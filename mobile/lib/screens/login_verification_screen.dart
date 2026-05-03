import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/otp_code_input.dart';
import '../widgets/progress_header.dart';

class LoginVerificationScreen extends StatelessWidget {
  static const routeName = '/login-verification';

  const LoginVerificationScreen({super.key});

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
                title: 'Vérification',
                subtitle: 'Confirmez votre identité',
                backLabel: 'Connexion',
                step: 2,
                total: 2,
                onBack: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FAF7),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFDDEFE0)),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.mail_outline,
                            size: 42,
                            color: AppColors.scaffold,
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Code envoyé par SMS',
                            style: TextStyle(
                              color: AppColors.scaffold,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'Un code à 4 chiffres a été envoyé au +212 06 61 23 45 67',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF5D6F5F),
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: OtpCodeInput(values: ['3', '7', '0', '1']),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Renvoyer dans 42s',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF6E6),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFFE3B6)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Icon(Icons.info_outline, color: Color(0xFFB7791F)),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Code incorrect ? Il vous reste 2 tentatives.',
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
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Connecté avec succès'),
                              content: const Text(
                                'Bienvenue! Vous êtes connecté à votre compte.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    Navigator.pushReplacementNamed(
                                      context,
                                      '/dashboard',
                                    );
                                  },
                                  child: const Text('Continuer'),
                                ),
                              ],
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.scaffold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Confirmer le code',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: TextButton(
                        onPressed: () {},
                        child: const Text(
                          'Mauvais numéro ? Modifier',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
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
}
