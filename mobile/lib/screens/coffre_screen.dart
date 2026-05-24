// lib/screens/coffre_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CoffreScreen extends StatefulWidget {
  static const routeName = '/coffre';

  const CoffreScreen({super.key});

  @override
  State<CoffreScreen> createState() => _CoffreScreenState();
}

class _CoffreScreenState extends State<CoffreScreen> {
  int _selectedNavIndex = 3; // Coffre est l'index 3

  final List<Document> _documents = [
    Document(
      id: '1',
      title: 'Carte Nationale (CIN)',
      type: DocumentType.cin,
      expiryDate: DateTime(2030, 12, 31),
      addedDate: DateTime(2024, 1, 15),
      size: 2.5,
      isVerified: true,
      imageUrl: null,
    ),
    Document(
      id: '2',
      title: 'Permis de conduire',
      type: DocumentType.permis,
      expiryDate: DateTime(2026, 3, 15),
      addedDate: DateTime(2024, 2, 20),
      size: 1.8,
      isVerified: false,
      imageUrl: null,
    ),
    Document(
      id: '3',
      title: 'Passeport',
      type: DocumentType.passeport,
      expiryDate: DateTime(2028, 6, 30),
      addedDate: DateTime(2024, 3, 10),
      size: 2.1,
      isVerified: true,
      imageUrl: null,
    ),
    Document(
      id: '4',
      title: 'Acte de naissance',
      type: DocumentType.acteNaissance,
      expiryDate: null,
      addedDate: DateTime(2026, 4, 5),
      size: 1.2,
      isVerified: true,
      imageUrl: null,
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

  double get _totalUsedSpace =>
      _documents.fold(0, (sum, doc) => sum + doc.size);
  double get _maxSpace => 50.0;
  double get _spacePercentage => _totalUsedSpace / _maxSpace;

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
          'Coffre numérique',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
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
                  // En-tête avec statut
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_documents.length} documents stockés',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF7A8B7A),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showAddDocumentDialog(),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Ajouter'),
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.highlight,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Barre d'espace utilisé
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Espace utilisé',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF7A8B7A),
                              ),
                            ),
                            Text(
                              '${_totalUsedSpace.toStringAsFixed(0)} Mo / ${_maxSpace.toStringAsFixed(0)} Mo',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.scaffold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _spacePercentage,
                            backgroundColor: const Color(0xFFE5E5E5),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.highlight,
                            ),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Section Mes documents
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Mes documents',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.scaffold,
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.sort, color: Color(0xFF7A8B7A)),
                        onSelected: (value) {
                          setState(() {
                            if (value == 'date') {
                              _documents.sort(
                                (a, b) => b.addedDate.compareTo(a.addedDate),
                              );
                            } else if (value == 'name') {
                              _documents.sort(
                                (a, b) => a.title.compareTo(b.title),
                              );
                            } else if (value == 'expiry') {
                              _documents.sort((a, b) {
                                if (a.expiryDate == null) return 1;
                                if (b.expiryDate == null) return -1;
                                return a.expiryDate!.compareTo(b.expiryDate!);
                              });
                            }
                          });
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'date',
                            child: Text('Tri par date'),
                          ),
                          const PopupMenuItem(
                            value: 'name',
                            child: Text('Tri par nom'),
                          ),
                          const PopupMenuItem(
                            value: 'expiry',
                            child: Text('Tri par expiration'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Liste des documents
                  ..._documents.map((doc) => _buildDocumentCard(doc)),

                  const SizedBox(height: 16),

                  // Bouton Ajouter un document
                  GestureDetector(
                    onTap: () => _showAddDocumentDialog(),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFE5E5E5),
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F8EE),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.add,
                              color: AppColors.highlight,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Ajouter un document',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.scaffold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'CIN, permis, passeport...',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF9E9E9E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: Color(0xFFCCCCCC),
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

  Widget _buildDocumentCard(Document doc) {
    final isExpired =
        doc.expiryDate != null && doc.expiryDate!.isBefore(DateTime.now());
    final isExpiringSoon =
        doc.expiryDate != null &&
        doc.expiryDate!.difference(DateTime.now()).inDays < 90 &&
        !isExpired;

    return GestureDetector(
      onTap: () => _showDocumentOptions(doc),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isExpired
                ? const Color(0xFFE57373)
                : const Color(0xFFE5E5E5),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getDocumentColor(doc.type).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getDocumentIcon(doc.type),
                size: 24,
                color: _getDocumentColor(doc.type),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.scaffold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (doc.expiryDate != null) ...[
                        Text(
                          'Exp. ${_formatDate(doc.expiryDate!)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isExpired
                                ? const Color(0xFFE57373)
                                : const Color(0xFF7A8B7A),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: doc.isVerified
                              ? const Color(0xFF4CAF50).withOpacity(0.1)
                              : (isExpired
                                    ? const Color(0xFFE57373).withOpacity(0.1)
                                    : const Color(0xFFE6A017).withOpacity(0.1)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          doc.isVerified
                              ? 'Valide'
                              : (isExpired ? 'Expiré' : 'Expire bientôt'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: doc.isVerified
                                ? const Color(0xFF4CAF50)
                                : (isExpired
                                      ? const Color(0xFFE57373)
                                      : const Color(0xFFE6A017)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, color: Color(0xFFCCCCCC)),
              onPressed: () => _showDocumentOptions(doc),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDocumentDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ajouter un document',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.scaffold,
                ),
              ),
              const SizedBox(height: 20),
              _buildAddOption(
                icon: Icons.credit_card,
                title: 'Carte Nationale (CIN)',
                subtitle: 'Ajouter votre CIN',
                color: const Color(0xFF0D4A2F),
                onTap: () {
                  Navigator.pop(context);
                  _addDocument(DocumentType.cin);
                },
              ),
              _buildAddOption(
                icon: Icons.car_rental,
                title: 'Permis de conduire',
                subtitle: 'Ajouter votre permis',
                color: const Color(0xFF4A6FB5),
                onTap: () {
                  Navigator.pop(context);
                  _addDocument(DocumentType.permis);
                },
              ),
              _buildAddOption(
                icon: Icons.airplane_ticket,
                title: 'Passeport',
                subtitle: 'Ajouter votre passeport',
                color: const Color(0xFFD4A843),
                onTap: () {
                  Navigator.pop(context);
                  _addDocument(DocumentType.passeport);
                },
              ),
              _buildAddOption(
                icon: Icons.family_restroom,
                title: 'Acte de naissance',
                subtitle: 'Ajouter votre acte de naissance',
                color: const Color(0xFF8B5CF6),
                onTap: () {
                  Navigator.pop(context);
                  _addDocument(DocumentType.acteNaissance);
                },
              ),
              _buildAddOption(
                icon: Icons.camera_alt,
                title: 'Scanner un document',
                subtitle: 'Utiliser l\'appareil photo',
                color: const Color(0xFFE6A017),
                onTap: () {
                  Navigator.pop(context);
                  _showScanner();
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAddOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.scaffold,
                    ),
                  ),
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
            const Icon(Icons.chevron_right, color: Color(0xFFCCCCCC)),
          ],
        ),
      ),
    );
  }

  void _showDocumentOptions(Document doc) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                doc.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.scaffold,
                ),
              ),
              const SizedBox(height: 16),
              _buildOption(
                icon: Icons.visibility,
                title: 'Voir le document',
                color: AppColors.scaffold,
                onTap: () {
                  Navigator.pop(context);
                  _showDocumentPreview(doc);
                },
              ),
              _buildOption(
                icon: Icons.share,
                title: 'Partager pour une démarche',
                subtitle:
                    'Utiliser ce document dans une démarche administrative',
                color: AppColors.highlight,
                onTap: () {
                  Navigator.pop(context);
                  _reuseDocumentInProcedure(doc);
                },
              ),
              _buildOption(
                icon: Icons.delete_outline,
                title: 'Supprimer',
                color: const Color(0xFFE57373),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(doc);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.scaffold,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF7A8B7A),
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFCCCCCC)),
          ],
        ),
      ),
    );
  }

  void _addDocument(DocumentType type) {
    // Simuler l'ajout d'un document
    final newDoc = Document(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _getDocumentTitle(type),
      type: type,
      expiryDate: type == DocumentType.acteNaissance
          ? null
          : DateTime.now().add(const Duration(days: 365 * 5)),
      addedDate: DateTime.now(),
      size: 1.5,
      isVerified: true,
      imageUrl: null,
    );

    setState(() {
      _documents.add(newDoc);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${newDoc.title} ajouté avec succès'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _reuseDocumentInProcedure(Document doc) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Utiliser le document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vous allez utiliser "${doc.title}" pour une démarche.'),
            const SizedBox(height: 12),
            const Text(
              'Choisissez la démarche :',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _buildProcedureOption('Renouvellement CIN', doc),
            _buildProcedureOption('Permis de conduire', doc),
            _buildProcedureOption('Passeport', doc),
            _buildProcedureOption('Acte de naissance', doc),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  Widget _buildProcedureOption(String procedure, Document doc) {
    return ListTile(
      leading: const Icon(Icons.description, color: AppColors.highlight),
      title: Text(procedure),
      trailing: const Icon(Icons.arrow_forward, size: 18),
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Document "${doc.title}" utilisé pour $procedure'),
            backgroundColor: Colors.green,
          ),
        );
      },
    );
  }

  void _showDocumentPreview(Document doc) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              _getDocumentIcon(doc.type),
              color: _getDocumentColor(doc.type),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(doc.title)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Type', doc.title),
            if (doc.expiryDate != null)
              _buildInfoRow('Date d\'expiration', _formatDate(doc.expiryDate!)),
            _buildInfoRow('Ajouté le', _formatDate(doc.addedDate)),
            _buildInfoRow('Taille', '${doc.size} Mo'),
            _buildInfoRow('Statut', doc.isVerified ? 'Validé' : 'En attente'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _reuseDocumentInProcedure(doc);
            },
            icon: const Icon(Icons.share, size: 16),
            label: const Text('Utiliser'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.backgroundTop,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF7A8B7A)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.scaffold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Document doc) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Supprimer le document'),
        content: Text('Voulez-vous vraiment supprimer "${doc.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _documents.remove(doc);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Document supprimé'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _showScanner() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Scanner un document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.camera_alt, size: 60, color: AppColors.highlight),
            const SizedBox(height: 16),
            const Text(
              'Placez votre document face à la caméra',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Assurez-vous que le document est bien éclairé',
              style: TextStyle(fontSize: 12, color: Color(0xFF7A8B7A)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showAddDocumentDialog();
            },
            child: const Text('Prendre la photo'),
          ),
        ],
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
        // Déjà sur Coffre
        break;
      case 4: // Profil
        // TODO: Page Profil
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Page Profil en développement')),
        );
        break;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_getMonth(date.month)} ${date.year}';
  }

  String _getMonth(int month) {
    const months = [
      'Jan',
      'Fév',
      'Mar',
      'Avr',
      'Mai',
      'Juin',
      'Juil',
      'Aoû',
      'Sep',
      'Oct',
      'Nov',
      'Déc',
    ];
    return months[month - 1];
  }

  IconData _getDocumentIcon(DocumentType type) {
    switch (type) {
      case DocumentType.cin:
        return Icons.credit_card;
      case DocumentType.permis:
        return Icons.car_rental;
      case DocumentType.passeport:
        return Icons.airplane_ticket;
      case DocumentType.acteNaissance:
        return Icons.family_restroom;
    }
  }

  Color _getDocumentColor(DocumentType type) {
    switch (type) {
      case DocumentType.cin:
        return const Color(0xFF0D4A2F);
      case DocumentType.permis:
        return const Color(0xFF4A6FB5);
      case DocumentType.passeport:
        return const Color(0xFFD4A843);
      case DocumentType.acteNaissance:
        return const Color(0xFF8B5CF6);
    }
  }

  String _getDocumentTitle(DocumentType type) {
    switch (type) {
      case DocumentType.cin:
        return 'Carte Nationale (CIN)';
      case DocumentType.permis:
        return 'Permis de conduire';
      case DocumentType.passeport:
        return 'Passeport';
      case DocumentType.acteNaissance:
        return 'Acte de naissance';
    }
  }
}

enum DocumentType { cin, permis, passeport, acteNaissance }

class Document {
  final String id;
  final String title;
  final DocumentType type;
  final DateTime? expiryDate;
  final DateTime addedDate;
  final double size;
  final bool isVerified;
  final String? imageUrl;

  Document({
    required this.id,
    required this.title,
    required this.type,
    this.expiryDate,
    required this.addedDate,
    required this.size,
    required this.isVerified,
    this.imageUrl,
  });
}
