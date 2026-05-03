import 'package:flutter/material.dart';

class IdaratiHomePage extends StatelessWidget {
  const IdaratiHomePage({super.key});

  static const Color _panelGreen = Color(0xFF194F3B);
  static const Color _accentGreen = Color(0xFF2BAA6E);
  static const Color _lightGreen = Color(0xFF138054);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B3A29),
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                children: [
                  _buildTopBar(),
                  const SizedBox(height: 26),
                  _buildHeaderCard(),
                  const SizedBox(height: 28),
                  _buildFeatureCard(
                    icon: Icons.description,
                    title: 'Démarches simplifiées',
                    subtitle: 'CIN, passeport, permis...',
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureCard(
                    icon: Icons.mic,
                    title: 'Assistant vocal en darija',
                    subtitle: 'Parlez, on comprend',
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureCard(
                    icon: Icons.location_on,
                    title: 'Géolocalisation',
                    subtitle: 'Agences les plus proches',
                  ),
                  const SizedBox(height: 28),
                  _buildBottomPanel(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF093923), Color(0xFF0F5C3C)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            left: -60,
            child: _buildCircle(180, Colors.white24),
          ),
          Positioned(
            top: 120,
            right: -40,
            child: _buildCircle(120, Colors.white12),
          ),
          Positioned(
            bottom: -90,
            left: -40,
            child: _buildCircle(170, Colors.white10),
          ),
        ],
      ),
    );
  }

  Widget _buildCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'IDARATI',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: const [
              Icon(Icons.language, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text(
                'FR',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
      decoration: BoxDecoration(
        color: const Color(0xEB194F3B),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: _accentGreen,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.home_work, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 18),
          const Text(
            'IDARATI',
            style: TextStyle(
              fontSize: 32,
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'مساعدك الإداري الذكي',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Votre assistant administratif intelligent',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xE0194F3B),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _accentGreen,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white70),
        ],
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          const Text(
            'Commencer maintenant',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF0D3A28),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Créer un compte'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _lightGreen,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.login, color: Color(0xFF194F3B)),
              label: const Text('Se connecter'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF194F3B), width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: const [
              Expanded(child: Divider(color: Colors.black12)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  'ou continuer avec',
                  style: TextStyle(color: Color(0xFF6B7A85), fontSize: 13),
                ),
              ),
              Expanded(child: Divider(color: Colors.black12)),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildContinueButton(
                  icon: Icons.g_mobiledata,
                  label: 'Google',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildContinueButton(
                  icon: Icons.credit_card,
                  label: 'CIN',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContinueButton({required IconData icon, required String label}) {
    return OutlinedButton.icon(
      onPressed: () {},
      icon: Icon(icon, color: _panelGreen),
      label: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF194F3B),
          fontWeight: FontWeight.w700,
        ),
      ),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: _lightGreen, width: 1.4),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
      ),
    );
  }
}
