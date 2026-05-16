// lib/screens/profil_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class ProfilScreen extends StatefulWidget {
  static const routeName = '/profil';

  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  int _selectedNavIndex = 4; // Profil est l'index 4

  final List<String> _navTitles = [
    'Accueil',
    'Services',
    'RDV',
    'Coffre',
    'Profil',
  ];
  final List<IconData> _navIcons = [
    Icons.home_outlined,
    Icons.grid_view_outlined,
    Icons.calendar_today_outlined,
    Icons.folder_outlined,
    Icons.person_outline,
  ];
  final List<IconData> _navIconsSelected = [
    Icons.home,
    Icons.grid_view,
    Icons.calendar_today,
    Icons.folder,
    Icons.person,
  ];

  // Données utilisateur
  final String _userName = 'Karim Benali';
  final String _userPhone = '+212 06 61 23 45 67';
  final String _userMode = 'Classique';
  final String _userCity = 'Casablanca';
  final int _dossiersCount = 3;
  final int _encoursCount = 1;
  final int _documentsCount = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Profil',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête avec photo et infos
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                    ),
                    child: Row(
                      children: [
                        // Avatar
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: AppColors.backgroundTop,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: const Center(
                            child: Text(
                              'K',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _userName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.scaffold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.phone,
                                    size: 14,
                                    color: Color(0xFF7A8B7A),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _userPhone,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF7A8B7A),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    size: 14,
                                    color: Color(0xFF7A8B7A),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _userCity,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF7A8B7A),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.highlight.withOpacity(
                                        0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Mode $_userMode',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.highlight,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Statistiques
                  Row(
                    children: [
                      _buildStatCard(
                        title: 'Dossiers',
                        value: '$_dossiersCount',
                        color: const Color(0xFFE8F8EE),
                        iconColor: AppColors.backgroundTop,
                        icon: Icons.folder_outlined,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        title: 'En cours',
                        value: '$_encoursCount',
                        color: const Color(0xFFFFF0E8),
                        iconColor: const Color(0xFFE6A017),
                        icon: Icons.hourglass_empty,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        title: 'Documents',
                        value: '$_documentsCount',
                        color: const Color(0xFFE8F0FF),
                        iconColor: const Color(0xFF4A6FB5),
                        icon: Icons.description_outlined,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Section Paramètres
                  const Text(
                    'Paramètres',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.scaffold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Liste des options
                  _buildSettingsOption(
                    icon: Icons.person_outline,
                    title: 'Informations personnelles',
                    onTap: () {},
                  ),
                  _buildSettingsOption(
                    icon: Icons.lock_outline,
                    title: 'Sécurité & Mot de passe',
                    onTap: () {},
                  ),
                  _buildSettingsOption(
                    icon: Icons.swap_horiz,
                    title: 'Changer de mode',
                    subtitle: 'Classique',
                    onTap: () {},
                  ),
                  _buildSettingsOption(
                    icon: Icons.notifications_none,
                    title: 'Notifications',
                    onTap: () {},
                  ),

                  const SizedBox(height: 24),

                  // Bouton Déconnexion
                  GestureDetector(
                    onTap: () => _showLogoutDialog(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5E5E5)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.logout,
                              size: 22,
                              color: Color(0xFFE57373),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Se déconnecter',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFE57373),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            size: 20,
                            color: Color(0xFFCCCCCC),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Version
                  Center(
                    child: Text(
                      'Version 1.0.0',
                      style: TextStyle(fontSize: 12, color: Color(0xFFBDBDBD)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Navbar en bas
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(5, (index) {
                final isSelected = _selectedNavIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedNavIndex = index;
                    });
                    _navigateToPage(index);
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected
                            ? _navIconsSelected[index]
                            : _navIcons[index],
                        size: 24,
                        color: isSelected
                            ? AppColors.highlight
                            : const Color(0xFF9E9E9E),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _navTitles[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.highlight
                              : const Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required Color color,
    required Color iconColor,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E5E5)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: iconColor),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.scaffold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Color(0xFF7A8B7A)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsOption({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E5E5)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: AppColors.scaffold),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.scaffold,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF7A8B7A),
                      ),
                    ),
                ],
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.scaffold,
                ),
              ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, size: 20, color: Color(0xFFCCCCCC)),
          ],
        ),
      ),
    );
  }

  void _navigateToPage(int index) {
    switch (index) {
      case 0: // Accueil
        Navigator.pushReplacementNamed(context, '/main-app');
        break;
      case 1: // Services
        Navigator.pushReplacementNamed(context, '/services');
        break;
      case 2: // RDV
        Navigator.pushReplacementNamed(context, '/rdv');
        break;
      case 3: // Coffre
        Navigator.pushReplacementNamed(context, '/coffre');
        break;
      case 4: // Profil
        // Déjà sur Profil
        break;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}
