import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_header.dart';
import 'signup_step2_screen.dart';

class SignupStep1Screen extends StatefulWidget {
  static const routeName = '/signup-step-1';

  const SignupStep1Screen({super.key});

  @override
  State<SignupStep1Screen> createState() => _SignupStep1ScreenState();
}

class _SignupStep1ScreenState extends State<SignupStep1Screen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Karim Benali');
  final _phoneController = TextEditingController(text: '+212 06 61 23 45 67');
  final _cinController = TextEditingController(text: 'AB123456');
  final _passwordController = TextEditingController(text: 'password');
  String _city = 'Casablanca';
  bool _accepted = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cinController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _next() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.pushNamed(context, SignupStep2Screen.routeName);
    }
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
                title: 'Créer un compte',
                subtitle: 'Renseignez vos informations',
                backLabel: 'Accueil',
                step: 1,
                total: 3,
                onBack: () => Navigator.maybePop(context),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF7EF),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFD5E8D7)),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildField(
                              label: 'Nom complet *',
                              controller: _nameController,
                              hint: 'Karim Benali',
                              icon: Icons.person,
                            ),
                            const SizedBox(height: 14),
                            _buildField(
                              label: 'Téléphone *',
                              controller: _phoneController,
                              hint: '+212 06 61 23 45 67',
                              icon: Icons.phone,
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 14),
                            _buildField(
                              label: 'N° CIN (optionnel)',
                              controller: _cinController,
                              hint: 'Ex: AB123456',
                              icon: Icons.credit_card,
                              isOptional: true,
                            ),
                            const SizedBox(height: 14),
                            _buildField(
                              label: 'Mot de passe *',
                              controller: _passwordController,
                              hint: '••••••••',
                              icon: Icons.lock,
                              obscureText: true,
                            ),
                            const SizedBox(height: 8),
                            _buildPasswordStrength(),
                            const SizedBox(height: 14),
                            _buildDropdown(),
                            const SizedBox(height: 18),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Transform.scale(
                                  scale: 1.05,
                                  child: Checkbox(
                                    value: _accepted,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    activeColor: AppColors.highlight,
                                    checkColor: Colors.white,
                                    onChanged: (value) {
                                      setState(() {
                                        _accepted = value ?? false;
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      text: 'J’accepte les ',
                                      style: const TextStyle(
                                        color: AppColors.scaffold,
                                        fontSize: 13,
                                      ),
                                      children: const [
                                        TextSpan(
                                          text: 'Conditions d’utilisation',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        TextSpan(text: ' et la '),
                                        TextSpan(
                                          text: 'Politique de confidentialité',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _accepted ? _next : null,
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    bool isOptional = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.scaffold,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          style: const TextStyle(
            color: AppColors.scaffold,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF5F795F)),
            suffixIcon: isOptional
                ? const Icon(Icons.info_outline, color: Color(0xFF5F795F))
                : null,
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF7A8B7A)),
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
          validator: (value) {
            if (!isOptional && (value == null || value.trim().isEmpty)) {
              return 'Champ obligatoire';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPasswordStrength() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Force : Moyenne',
          style: TextStyle(
            color: Color(0xFF356B3E),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: const Color(0xFFE7F2E9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.highlight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Expanded(child: Container(color: Colors.transparent)),
              Expanded(child: Container(color: Colors.transparent)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ville *',
          style: TextStyle(
            color: AppColors.scaffold,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: DropdownButtonFormField<String>(
            initialValue: _city,
            decoration: const InputDecoration(border: InputBorder.none),
            items: const [
              DropdownMenuItem(value: 'Casablanca', child: Text('Casablanca')),
              DropdownMenuItem(value: 'Rabat', child: Text('Rabat')),
              DropdownMenuItem(value: 'Tanger', child: Text('Tanger')),
            ],
            onChanged: (value) {
              setState(() {
                _city = value ?? _city;
              });
            },
          ),
        ),
      ],
    );
  }
}
