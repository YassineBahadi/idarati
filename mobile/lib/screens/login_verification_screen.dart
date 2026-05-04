import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/idarati_logo.dart';
import 'signup_step1_screen.dart';

class LoginVerificationScreen extends StatefulWidget {
  static const routeName = '/login-verification';

  const LoginVerificationScreen({super.key});

  @override
  State<LoginVerificationScreen> createState() =>
      _LoginVerificationScreenState();
}

class _LoginVerificationScreenState extends State<LoginVerificationScreen> {
  final List<String> _otpValues = ['3', '7', '0', ''];
  int _resendSeconds = 38;
  bool _canResend = false;
  int _attemptsLeft = 2;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (_resendSeconds > 0 && mounted) {
        setState(() {
          _resendSeconds--;
          _canResend = false;
        });
        _startTimer();
      } else if (_resendSeconds == 0 && mounted) {
        setState(() {
          _canResend = true;
        });
      }
    });
  }

  void _resendCode() {
    if (_canResend) {
      setState(() {
        _resendSeconds = 38;
        _canResend = false;
      });
      _startTimer();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Code renvoyé avec succès')));
    }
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
                  // Ligne retour + "Connexion"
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
                        'Connexion',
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
                  const SizedBox(height: 16),

                  // Titre "IDARATI"
                  const Center(
                    child: Text(
                      'IDARATI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Sous-titre arabe
                  const Center(
                    child: Text(
                      'مساعدك الإداري الذكي',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Titre "Vérification"
                  const Text(
                    'Vérification',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Sous-titre "Confirmez votre identité"
                  const Text(
                    'Confirmez votre identité',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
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
                    // Carte principale Code SMS
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5FBF7),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFE0EFE2)),
                      ),
                      child: Column(
                        children: [
                          // Icône SMS
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F3E8),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.sms_outlined,
                              size: 32,
                              color: AppColors.backgroundTop,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Titre "Code envoyé par SMS"
                          const Text(
                            'Code envoyé par SMS',
                            style: TextStyle(
                              color: AppColors.scaffold,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Description
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              'Entrez le code à 4 chiffres\nenvoyé au +212 06 61 •••• 67',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF6B806D),
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Code OTP
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _buildOtpInput(),
                          ),
                          const SizedBox(height: 24),

                          // Timer
                          GestureDetector(
                            onTap: _canResend ? _resendCode : null,
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(fontSize: 13),
                                children: [
                                  const TextSpan(
                                    text: 'Renvoyer le code dans ',
                                    style: TextStyle(color: Color(0xFF8B9A8B)),
                                  ),
                                  TextSpan(
                                    text: _canResend
                                        ? 'Cliquez ici'
                                        : '${_resendSeconds}s',
                                    style: TextStyle(
                                      color: _canResend
                                          ? AppColors.highlight
                                          : const Color(0xFFE6A017),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Message d'erreur (tentatives restantes)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F0),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFFD4D4)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 18,
                            color: Color(0xFFE57373),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Code incorrect. Il vous reste $_attemptsLeft tentatives.',
                              style: const TextStyle(
                                color: Color(0xFFC62828),
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Section biométrique
                    const Text(
                      'ou',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 13),
                    ),
                    const SizedBox(height: 20),

                    // Bouton Empreinte digitale
                    _buildBiometricButton(
                      icon: Icons.fingerprint,
                      title: 'Empreinte digitale',
                      subtitle: 'Connexion instantanée',
                    ),
                    const SizedBox(height: 12),

                    // Bouton Face ID
                    _buildBiometricButton(
                      icon: Icons.face,
                      title: 'Face ID',
                      subtitle: 'Reconnaissance faciale',
                    ),
                    const SizedBox(height: 28),

                    // Bouton Confirmer
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _confirmCode();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.scaffold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Confirmer',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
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

  Widget _buildOtpInput() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(4, (index) {
        return SizedBox(
          width: 65,
          height: 70,
          child: TextFormField(
            initialValue: _otpValues[index],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.scaffold,
            ),
            keyboardType: TextInputType.number,
            maxLength: 1,
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.highlight, width: 2),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _otpValues[index] = value;
              });
              if (value.isNotEmpty && index < 3) {
                FocusScope.of(context).nextFocus();
              }
              if (index == 3 && value.isNotEmpty) {
                FocusScope.of(context).unfocus();
              }
            },
          ),
        );
      }),
    );
  }

  Widget _buildBiometricButton({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return OutlinedButton(
      onPressed: () {
        // Action pour empreinte digitale ou Face ID
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$title activé')));
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 32, color: AppColors.scaffold),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.scaffold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Color(0xFFCCCCCC),
          ),
        ],
      ),
    );
  }

  void _confirmCode() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text('Connecté avec succès'),
          ],
        ),
        content: const Text(
          'Bienvenue! Vous êtes connecté à votre compte.',
          style: TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/main-app');
            },
            style: TextButton.styleFrom(
              backgroundColor: AppColors.backgroundTop,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text(
              'Continuer',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
