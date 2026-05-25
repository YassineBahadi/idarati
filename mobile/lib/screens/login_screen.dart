import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/idarati_logo.dart';
import 'signup_step1_screen.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  int _selectedTab = 0;
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _cinController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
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
                  // Ligne retour + "Accueil"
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
                        'Accueil',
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
                  const Center(child: IdaratiLogo(height: 80)),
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

                  // Titre "Bon retour"
                  const Text(
                    'Bon retour',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Sous-titre "Connectez-vous..."
                  const Text(
                    'Connectez-vous à votre compte',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Contenu
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Sélecteur Téléphone / CIN
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildTabButton(
                              label: 'Téléphone',
                              isSelected: _selectedTab == 0,
                              onTap: () => setState(() => _selectedTab = 0),
                            ),
                          ),
                          Expanded(
                            child: _buildTabButton(
                              label: 'CIN',
                              isSelected: _selectedTab == 1,
                              onTap: () => setState(() => _selectedTab = 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Contenu selon l'onglet sélectionné
                    if (_selectedTab == 0) _buildPhoneLogin(),
                    if (_selectedTab == 1) _buildCinLogin(),

                    const SizedBox(height: 16),

                    // Lien "Pas encore de compte ? S'inscrire"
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
                                style: TextStyle(color: Color(0xFF7A8B7A)),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.scaffold : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF999999),
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneLogin() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF5FBF7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE0EFE2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Champ Nom d'utilisateur / Téléphone
          const Text(
            'Téléphone / Nom d\'utilisateur',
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
            child: TextFormField(
              controller: _usernameController,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: 'karim.benali@email.com ou +212 6XX XXX XXX',
                hintStyle: const TextStyle(
                  color: Color(0xFFBDBDBD),
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.person_outline,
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
          const SizedBox(height: 20),

          // Champ Mot de passe
          const Text(
            'Mot de passe',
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
            child: TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: '*********',
                hintStyle: const TextStyle(color: Color(0xFFBDBDBD)),
                prefixIcon: const Icon(
                  Icons.lock_outline,
                  color: Color(0xFF5F795F),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: const Color(0xFF5F795F),
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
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
          const SizedBox(height: 12),

          // Indicateur de force + Mot de passe oublié
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'Min. 8 caractères:',
                    style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 11),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 20,
                    height: 3,
                    color: const Color(0xFFE6A017),
                  ),
                  const SizedBox(width: 2),
                  Container(
                    width: 20,
                    height: 3,
                    color: const Color(0xFFE6A017),
                  ),
                  const SizedBox(width: 2),
                  Container(
                    width: 20,
                    height: 3,
                    color: const Color(0xFFE0E0E0),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: const Text(
                  'Mot de passe oublié ?',
                  style: TextStyle(
                    color: AppColors.highlight,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Section "ou connexion rapide"
          const Row(
            children: [
              Expanded(child: Divider(color: Color(0xFFE0E0E0))),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'ou connexion rapide',
                  style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 13),
                ),
              ),
              Expanded(child: Divider(color: Color(0xFFE0E0E0))),
            ],
          ),
          const SizedBox(height: 20),

          // Boutons connexion rapide
          Row(
            children: [
              _buildQuickLoginButton(icon: Icons.face, label: 'Face ID'),
              const SizedBox(width: 12),
              _buildQuickLoginButton(
                icon: Icons.fingerprint,
                label: 'Empreinte',
              ),
              const SizedBox(width: 12),
              _buildQuickLoginButton(
                icon: Icons.sms_outlined,
                label: 'Code SMS',
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Bouton Se connecter
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/login-verification');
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
                'Se connecter',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickLoginButton({
    required IconData icon,
    required String label,
  }) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: AppColors.scaffold),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.scaffold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== PAGE CIN COMPLÈTE (TOUT AFFICHÉ À LA FOIS) ==========
  Widget _buildCinLogin() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF5FBF7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE0EFE2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Zone de scan CIN
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE5E5E5)),
            ),
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F8EE),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.highlight, width: 2),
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
                  style: TextStyle(color: Color(0xFF7A8B7A), fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Titre "ou saisir manuellement"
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
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: 'Ex: AB123456',
                hintStyle: const TextStyle(color: Color(0xFFBDBDBD)),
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
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: 'JJ/MM/AAAA',
                hintStyle: const TextStyle(color: Color(0xFFBDBDBD)),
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

          // Message de sécurité
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF9EE),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF5E6C8)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(Icons.security, size: 18, color: Color(0xFFD4A843)),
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

          // Bouton Vérifier & Accéder
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_cinController.text.isNotEmpty &&
                    _dateController.text.isNotEmpty) {
                  Navigator.pushNamed(context, '/login-verification');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Veuillez remplir tous les champs'),
                    ),
                  );
                }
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
                'Vérifier & Accéder',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
