// lib/screens/services_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ServicesScreen extends StatefulWidget {
  static const routeName = '/services';

  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  int _selectedServiceIndex = 0;
  int _selectedNavIndex = 1; // Services est l'index 1

  final List<Service> _services = [
    Service(
      id: 1,
      title: 'Renouvellement CIN',
      subtitle: 'Carte d\'identité nationale',
      icon: Icons.credit_card,
      iconColor: const Color(0xFF0D4A2F),
      bgColor: const Color(0xFFE8F8EE),
      description:
          'Le renouvellement de la Carte d\'Identité Nationale (CIN) est une démarche administrative essentielle pour tous les citoyens marocains.',
      steps: [
        StepGuide(
          number: 1,
          title: 'Préparer les documents',
          description:
              'Rassemblez votre ancienne CIN, une photo d\'identité récente, et le reçu de paiement des timbres fiscaux.',
          duration: '5 min',
        ),
        StepGuide(
          number: 2,
          title: 'Prendre rendez-vous',
          description:
              'Prenez rendez-vous en ligne ou rendez-vous directement dans une agence locale.',
          duration: '10 min',
        ),
        StepGuide(
          number: 3,
          title: 'Se rendre à l\'agence',
          description:
              'Présentez-vous à l\'agence avec tous les documents. Un agent vérifiera votre dossier.',
          duration: '30 min',
        ),
        StepGuide(
          number: 4,
          title: 'Réception de la CIN',
          description:
              'Votre nouvelle CIN sera prête sous 7 à 14 jours ouvrables.',
          duration: '7-14 jours',
        ),
      ],
      requiredDocs: [
        'Ancienne CIN',
        'Photo d\'identité récente (2 exemplaires)',
        'Reçu de paiement des timbres fiscaux (20 DH)',
        'Certificat de résidence (si changement d\'adresse)',
      ],
      estimatedTime: '30 min + 7-14 jours d\'attente',
      price: '20 DH (timbres fiscaux)',
      isOnline: true,
    ),
    Service(
      id: 2,
      title: 'Permis de conduire',
      subtitle: 'Obtention ou renouvellement',
      icon: Icons.car_rental,
      iconColor: const Color(0xFF4A6FB5),
      bgColor: const Color(0xFFE8F0FF),
      description:
          'Le permis de conduire est obligatoire pour conduire un véhicule au Maroc. Voici comment l\'obtenir ou le renouveler.',
      steps: [
        StepGuide(
          number: 1,
          title: 'Inscription dans une auto-école',
          description:
              'Choisissez une auto-école agréée près de chez vous et inscrivez-vous.',
          duration: '30 min',
        ),
        StepGuide(
          number: 2,
          title: 'Passer le code',
          description: 'Étudiez et passez l\'examen du code de la route.',
          duration: '1-3 mois',
        ),
        StepGuide(
          number: 3,
          title: 'Formation pratique',
          description:
              'Suivez les heures de conduite obligatoires avec votre moniteur.',
          duration: '20-30 heures',
        ),
        StepGuide(
          number: 4,
          title: 'Examen pratique',
          description: 'Passez l\'examen de conduite devant un inspecteur.',
          duration: '30 min',
        ),
        StepGuide(
          number: 5,
          title: 'Réception du permis',
          description: 'Si réussi, votre permis sera délivré sous 2 semaines.',
          duration: '2 semaines',
        ),
      ],
      requiredDocs: [
        'CIN valide',
        'Certificat médical',
        'Photos d\'identité (4 exemplaires)',
        'Justificatif de domicile',
      ],
      estimatedTime: '2-4 mois',
      price: 'Variable selon auto-école (1500-3000 DH)',
      isOnline: false,
    ),
    Service(
      id: 3,
      title: 'Passeport biométrique',
      subtitle: 'Nouveau ou renouvellement',
      icon: Icons.airplane_ticket,
      iconColor: const Color(0xFFD4A843),
      bgColor: const Color(0xFFFFF0E8),
      description:
          'Le passeport biométrique vous permet de voyager à l\'international. Il est valable 5 ou 10 ans.',
      steps: [
        StepGuide(
          number: 1,
          title: 'Prendre rendez-vous en ligne',
          description:
              'Connectez-vous sur le site officiel pour prendre rendez-vous.',
          duration: '10 min',
        ),
        StepGuide(
          number: 2,
          title: 'Préparer les documents',
          description:
              'Rassemblez tous les documents nécessaires avant votre rendez-vous.',
          duration: '15 min',
        ),
        StepGuide(
          number: 3,
          title: 'Se rendre à l\'agence',
          description:
              'Présentez-vous à l\'agence avec vos documents et passez à la biométrie.',
          duration: '45 min',
        ),
        StepGuide(
          number: 4,
          title: 'Paiement et validation',
          description: 'Payez les timbres fiscaux et validez votre demande.',
          duration: '10 min',
        ),
        StepGuide(
          number: 5,
          title: 'Réception du passeport',
          description:
              'Votre passeport sera prêt sous 10 à 15 jours ouvrables.',
          duration: '10-15 jours',
        ),
      ],
      requiredDocs: [
        'CIN valide (original + copie)',
        'Photos d\'identité (2 exemplaires)',
        'Ancien passeport (si renouvellement)',
        'Reçu de paiement des timbres fiscaux',
      ],
      estimatedTime: '2 semaines',
      price: '300 DH (5 ans) / 600 DH (10 ans)',
      isOnline: true,
    ),
    Service(
      id: 4,
      title: 'Acte de naissance',
      subtitle: 'Copie intégrale ou extrait',
      icon: Icons.family_restroom,
      iconColor: const Color(0xFF8B5CF6),
      bgColor: const Color(0xFFF0E8FF),
      description:
          'L\'acte de naissance est un document officiel nécessaire pour de nombreuses démarches administratives.',
      steps: [
        StepGuide(
          number: 1,
          title: 'Identifier la commune',
          description: 'Localisez la commune où la naissance a été déclarée.',
          duration: '5 min',
        ),
        StepGuide(
          number: 2,
          title: 'Faire la demande en ligne',
          description: 'Utilisez le portail officiel pour faire votre demande.',
          duration: '15 min',
        ),
        StepGuide(
          number: 3,
          title: 'Remplir le formulaire',
          description: 'Fournissez les informations de la personne concernée.',
          duration: '10 min',
        ),
        StepGuide(
          number: 4,
          title: 'Télécharger le document',
          description:
              'Recevez et téléchargez votre acte de naissance numérique.',
          duration: '5 min',
        ),
      ],
      requiredDocs: [
        'CIN du demandeur',
        'Informations sur l\'acte (année, commune)',
        'Numéro d\'acte (si connu)',
      ],
      estimatedTime: '24-48 heures',
      price: 'Gratuit en ligne / 10 DH en agence',
      isOnline: true,
    ),
  ];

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
    final selectedService = _services[_selectedServiceIndex];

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
          'Services',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Barre de recherche
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            color: AppColors.backgroundTop,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const TextField(
                style: TextStyle(fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Rechercher un service...',
                  hintStyle: TextStyle(color: Color(0xFFBDBDBD), fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: Color(0xFF9E9E9E)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
            ),
          ),

          // Liste des services horizontale
          Container(
            height: 100,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _services.length,
              itemBuilder: (context, index) {
                final service = _services[index];
                final isSelected = _selectedServiceIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedServiceIndex = index;
                    });
                  },
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.highlight : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.highlight
                            : const Color(0xFFE5E5E5),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          service.icon,
                          size: 28,
                          color: isSelected ? Colors.white : service.iconColor,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          service.title.split(' ')[0],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.scaffold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Fiche explicative détaillée
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Carte principale du service
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // En-tête du service
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: selectedService.bgColor,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Icon(
                                selectedService.icon,
                                size: 32,
                                color: selectedService.iconColor,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedService.title,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.scaffold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    selectedService.subtitle,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF7A8B7A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Description
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.scaffold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          selectedService.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF5D6F5F),
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Badges info
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildInfoBadge(
                              icon: Icons.access_time,
                              label: selectedService.estimatedTime,
                            ),
                            _buildInfoBadge(
                              icon: Icons.attach_money,
                              label: selectedService.price,
                            ),
                            _buildInfoBadge(
                              icon: selectedService.isOnline
                                  ? Icons.wifi
                                  : Icons.store,
                              label: selectedService.isOnline
                                  ? 'En ligne'
                                  : 'En agence',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Guide étape par étape
                  const Text(
                    'Guide étape par étape',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.scaffold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Liste des étapes
                  ...selectedService.steps.map((step) => _buildStepCard(step)),

                  const SizedBox(height: 24),

                  // Documents requis
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF9EE),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFF5E6C8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.description,
                              color: Color(0xFFD4A843),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Documents requis',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.scaffold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...selectedService.requiredDocs.map(
                          (doc) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  size: 16,
                                  color: Color(0xFFD4A843),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    doc,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6B5A3A),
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

                  const SizedBox(height: 24),

                  // Bouton Commencer la démarche
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _showConfirmationDialog(context, selectedService.title);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.backgroundTop,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 0,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Commencer la démarche',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 18),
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
                    _navigateToPage(index, context);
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

  Widget _buildInfoBadge({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7F2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF5F795F)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF4A6B4A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard(StepGuide step) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.highlight.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '${step.number}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.highlight,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.scaffold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF7A8B7A),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 12,
                      color: Color(0xFF9E9E9E),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '≈ ${step.duration}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToPage(int index, BuildContext context) {
    switch (index) {
      case 0: // Accueil
        Navigator.pushReplacementNamed(context, '/main-app');
        break;
      case 1: // Services
        // Déjà sur Services
        break;
      case 2: // RDV
        Navigator.pushReplacementNamed(context, '/rdv');
        break;
      case 3: // Coffre
        // TODO: Page Coffre
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Page Coffre en développement')),
        );
        break;
      case 4: // Profil
        // TODO: Page Profil
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Page Profil en développement')),
        );
        break;
    }
  }

  void _showConfirmationDialog(BuildContext context, String serviceTitle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text('Démarche lancée'),
          ],
        ),
        content: Text(
          'Vous allez entamer la démarche "$serviceTitle". Voulez-vous continuer ?',
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Ferme le dialogue
              // Redirige vers la page de prise de rendez-vous
              Navigator.pushNamed(context, '/rdv');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.backgroundTop,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Continuer'),
          ),
        ],
      ),
    );
  }
}

// ========== MODÈLES DE DONNÉES ==========
class Service {
  final int id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String description;
  final List<StepGuide> steps;
  final List<String> requiredDocs;
  final String estimatedTime;
  final String price;
  final bool isOnline;

  Service({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.description,
    required this.steps,
    required this.requiredDocs,
    required this.estimatedTime,
    required this.price,
    required this.isOnline,
  });
}

class StepGuide {
  final int number;
  final String title;
  final String description;
  final String duration;

  StepGuide({
    required this.number,
    required this.title,
    required this.description,
    required this.duration,
  });
}
