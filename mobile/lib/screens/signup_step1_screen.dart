import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import '../theme/app_theme.dart';
import 'signup_step2_screen.dart';

class SignupStep1Screen extends StatefulWidget {
  static const routeName = '/signup-step-1';

  const SignupStep1Screen({super.key});

  @override
  State<SignupStep1Screen> createState() => _SignupStep1ScreenState();
}

class _SignupStep1ScreenState extends State<SignupStep1Screen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController(text: 'Benali');
  final _prenomController = TextEditingController(text: 'Karim');
  final _emailController = TextEditingController(
    text: 'karim.benali@email.com',
  );
  final _phoneController = TextEditingController(text: '0661234567');
  final _cinController = TextEditingController(text: 'AB123456');
  final _passwordController = TextEditingController(text: 'password');
  final _confirmPasswordController = TextEditingController(text: 'password');

  String _city = 'Casablanca';
  bool _accepted = true;

  static const Color _darkGreen = Color(0xFF006B3F);
  static const Color _lightBackground = Color(0xFFF3FAF6);
  static const Color _fieldBorder = Color(0xFFD7E8DE);
  static const Color _mutedText = Color(0xFF7C9085);
  static const Color _gold = Color(0xFFD6A84F);

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cinController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _next() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    AuthSession.pendingRegister = {
      'nom': _nomController.text.trim(),
      'prenom': _prenomController.text.trim(),
      'email': _emailController.text.trim(),
      'telephone': _phoneController.text.trim(),
      'cin': _cinController.text.trim().toUpperCase(),
      'mot_de_passe': _passwordController.text,
      'ville': _city,
    };

    Navigator.pushNamed(context, SignupStep2Screen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _field(
                        label: 'Nom',
                        requiredField: true,
                        controller: _nomController,
                        hint: 'Benali',
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 16),

                      _field(
                        label: 'Prénom',
                        requiredField: true,
                        controller: _prenomController,
                        hint: 'Karim',
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 16),

                      _field(
                        label: 'Email',
                        requiredField: true,
                        controller: _emailController,
                        hint: 'karim.benali@email.com',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Champ obligatoire';
                          }
                          if (!value.contains('@')) {
                            return 'Email invalide';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      _phoneField(),
                      const SizedBox(height: 16),

                      _field(
                        label: 'N° CIN',
                        requiredField: true,
                        controller: _cinController,
                        hint: 'Ex: AB123456',
                        icon: Icons.credit_card_outlined,
                        keyboardType: TextInputType.text,
                      ),
                      const SizedBox(height: 16),

                      _field(
                        label: 'Mot de passe',
                        requiredField: true,
                        controller: _passwordController,
                        hint: '••••••••••',
                        obscureText: true,
                        icon: Icons.lock_outline,
                        validator: (value) {
                          if (value == null || value.trim().length < 6) {
                            return 'Minimum 6 caractères';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      _passwordStrength(),
                      const SizedBox(height: 16),

                      _field(
                        label: 'Confirmation du mot de passe',
                        requiredField: true,
                        controller: _confirmPasswordController,
                        hint: '••••••••••',
                        obscureText: true,
                        icon: Icons.lock_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Champ obligatoire';
                          }
                          if (value != _passwordController.text) {
                            return 'Les mots de passe ne correspondent pas';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      _cityField(),
                      const SizedBox(height: 18),

                      _termsCheckbox(),
                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _accepted ? _next : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _darkGreen,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey.shade300,
                            elevation: 0,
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
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward, size: 20),
                            ],
                          ),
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
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
      decoration: const BoxDecoration(
        color: _darkGreen,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.maybePop(context),
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.arrow_back, color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Accueil',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Étape 1 sur 2',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _progressBar(),
          const SizedBox(height: 24),
          const Text(
            'Créer un compte',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Renseignez vos informations',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: _gold,
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ),
      ],
    );
  }

  Widget _phoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Téléphone', requiredField: true),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _fieldBorder),
              ),
              child: const Row(
                children: [
                  Text('🇲🇦', style: TextStyle(fontSize: 17)),
                  SizedBox(width: 6),
                  Text(
                    '+212',
                    style: TextStyle(
                      color: Color(0xFF3A4A42),
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: _decoration(
                  '06 61 23 45 67',
                  icon: Icons.phone_android_outlined,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Champ obligatoire';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _cityField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Ville', requiredField: true),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _city,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          dropdownColor: Colors.white,
          items: const [
            DropdownMenuItem(value: 'Casablanca', child: Text('Casablanca')),
            DropdownMenuItem(value: 'Rabat', child: Text('Rabat')),
            DropdownMenuItem(value: 'Tanger', child: Text('Tanger')),
            DropdownMenuItem(value: 'Marrakech', child: Text('Marrakech')),
            DropdownMenuItem(value: 'Fes', child: Text('Fes')),
          ],
          onChanged: (value) => setState(() => _city = value ?? _city),
          decoration: _decoration('Choisir une ville'),
        ),
      ],
    );
  }

  Widget _termsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          height: 28,
          child: Checkbox(
            value: _accepted,
            onChanged: (value) => setState(() => _accepted = value ?? false),
            activeColor: _darkGreen,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            side: const BorderSide(color: _darkGreen, width: 1.4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: const TextSpan(
              style: TextStyle(
                color: _mutedText,
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
              children: [
                TextSpan(text: 'J’accepte les '),
                TextSpan(
                  text: 'Conditions d’utilisation',
                  style: TextStyle(
                    color: _darkGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextSpan(text: ' et la '),
                TextSpan(
                  text: 'Politique de confidentialité',
                  style: TextStyle(
                    color: _darkGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _passwordStrength() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: _darkGreen,
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 2,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: _gold,
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: _fieldBorder,
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Force : ',
                style: TextStyle(
                  color: _mutedText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: 'Moyenne',
                style: TextStyle(
                  color: _gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String hint,
    bool requiredField = false,
    bool obscureText = false,
    IconData? icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, requiredField: requiredField),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          style: const TextStyle(
            color: Color(0xFF263B31),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          decoration: _decoration(hint, icon: icon),
          validator:
              validator ??
              (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Champ obligatoire';
                }
                return null;
              },
        ),
      ],
    );
  }

  Widget _label(String text, {bool requiredField = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xFF6F8177),
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
        children: [
          if (requiredField)
            const TextSpan(
              text: '  *',
              style: TextStyle(color: _gold, fontWeight: FontWeight.w900),
            ),
        ],
      ),
    );
  }

  InputDecoration _decoration(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFA7B6AE),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: icon == null
          ? null
          : Icon(icon, color: _darkGreen.withOpacity(0.75), size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _fieldBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _darkGreen, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }
}
