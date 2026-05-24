// lib/screens/rdv_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RdvScreen extends StatefulWidget {
  static const routeName = '/rdv';

  const RdvScreen({super.key});

  @override
  State<RdvScreen> createState() => _RdvScreenState();
}

class _RdvScreenState extends State<RdvScreen> {
  int _selectedNavIndex = 2; // RDV est l'index 2

  final String _selectedService = 'Renouvellement permis';
  final String _selectedCenter = 'Préfecture Casa-Centre';
  final String _selectedDate = '15 Mai 2026';
  final String _selectedTime = '14:00';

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
          'Renouvellement permis',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rendez-vous',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.scaffold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Casablanca - 4 centres disponibles',
                    style: TextStyle(fontSize: 14, color: Color(0xFF7A8B7A)),
                  ),
                  const SizedBox(height: 20),

                  // Carte du centre sélectionné
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F0FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.location_city,
                            color: Color(0xFF4A6FB5),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Préfecture Casa-Centre',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.scaffold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Bd Zerkounti, Casablanca',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF7A8B7A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    size: 12,
                                    color: Color(0xFF9E9E9E),
                                  ),
                                  const SizedBox(width: 4),
                                  const Text(
                                    '1.2 km',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF9E9E9E),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(
                                    Icons.star,
                                    size: 12,
                                    color: Color(0xFFE6A017),
                                  ),
                                  const SizedBox(width: 4),
                                  const Text(
                                    '4.5',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF9E9E9E),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.highlight,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Mois
                  const Text(
                    'Mai 2026',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.scaffold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Dates
                  Row(
                    children: [
                      _buildDateCard('Lun', '12', false),
                      const SizedBox(width: 10),
                      _buildDateCard('Mar', '13', false),
                      const SizedBox(width: 10),
                      _buildDateCard('Mer', '14', false),
                      const SizedBox(width: 10),
                      _buildDateCard('Jeu', '15', true),
                      const SizedBox(width: 10),
                      _buildDateCard('Ven', '16', false),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Horaires
                  const Text(
                    'Horaires disponibles',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.scaffold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Créneaux matin
                  Row(
                    children: [
                      _buildTimeSlot('09:00', false),
                      const SizedBox(width: 10),
                      _buildTimeSlot('10:00', false),
                      const SizedBox(width: 10),
                      _buildTimeSlot('11:00', false),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Créneaux après-midi
                  Row(
                    children: [
                      _buildTimeSlot('14:00', true),
                      const SizedBox(width: 10),
                      _buildTimeSlot('15:00', false),
                      const SizedBox(width: 10),
                      _buildTimeSlot('16:00', false),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Récapitulatif
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F8EE),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFD0E8D4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Récapitulatif',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.scaffold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: Color(0xFF5F795F),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Jeudi 15 Mai - 14:00',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.scaffold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: Color(0xFF5F795F),
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Préfecture Casa-Centre, Bd Zerkounti',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.scaffold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Bouton Confirmer
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _showConfirmationDialog();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.backgroundTop,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_active, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Confirmer le rendez-vous',
                            style: TextStyle(
                              fontSize: 16,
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

  Widget _buildDateCard(String day, String date, bool isSelected) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.highlight : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.highlight : const Color(0xFFE5E5E5),
          ),
        ),
        child: Column(
          children: [
            Text(
              day,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.white : const Color(0xFF9E9E9E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              date,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.scaffold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlot(String time, bool isSelected) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.highlight : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.highlight : const Color(0xFFE5E5E5),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected)
              const Icon(Icons.check, size: 14, color: Colors.white),
            if (isSelected) const SizedBox(width: 4),
            Text(
              time,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.scaffold,
              ),
            ),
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
        // Déjà sur RDV
        break;
      case 3: // Coffre
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Page Coffre en développement')),
        );
        break;
      case 4: // Profil
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Page Profil en développement')),
        );
        break;
    }
  }

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text('Rendez-vous confirmé'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Votre rendez-vous a été enregistré avec succès.',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 12),
            Text('📅 Jeudi 15 Mai 2026 à 14:00'),
            SizedBox(height: 6),
            Text('📍 Préfecture Casa-Centre, Bd Zerkounti'),
            SizedBox(height: 6),
            Text('📝 Service: Renouvellement permis'),
            SizedBox(height: 8),
            Text(
              'Un rappel vous sera envoyé par SMS 24h avant.',
              style: TextStyle(fontSize: 12, color: Color(0xFF7A8B7A)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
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
              'OK',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
