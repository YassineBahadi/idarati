import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../citoyen/api_client.dart';
import '../citoyen/citoyen_models.dart';
import '../theme/app_theme.dart';
import 'guided_flow_args.dart';
import 'simple_map_screen.dart';

class VisualDocumentsScreen extends StatefulWidget {
  static const routeName = '/analphabete/documents';

  const VisualDocumentsScreen({super.key});

  @override
  State<VisualDocumentsScreen> createState() => _VisualDocumentsScreenState();
}

class _VisualDocumentsScreenState extends State<VisualDocumentsScreen> {
  final _api = CitoyenApiClient();
  final _picker = ImagePicker();
  GuidedFlowArgs? _args;
  DemandeCitoyen? _demande;
  bool _loading = false;
  bool _creating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _args ??= ModalRoute.of(context)?.settings.arguments as GuidedFlowArgs?;
    if (_args != null && _demande == null && !_loading) {
      _ensureRequest();
    }
  }

  Future<void> _ensureRequest() async {
    final args = _args;
    if (args == null) return;
    setState(() => _loading = true);
    try {
      final demandes = await _api.getDemandes();
      DemandeCitoyen? existing;
      for (final demande in demandes) {
        if (demande.demarcheId == args.demarche.id &&
            (demande.statut == 'CREEE' ||
                demande.statut == 'DOCUMENTS_EN_ATTENTE' ||
                demande.statut == 'EN_ATTENTE')) {
          existing = demande;
          break;
        }
      }
      if (existing == null) {
        final created = await _api.creerDemande(demarcheId: args.demarche.id);
        existing = DemandeCitoyen.fromJson(created);
      }
      if (!mounted) return;
      setState(() {
        _demande = existing;
        _args = args.copyWith(demandeId: existing!.id);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showSnack('Impossible de preparer la demande');
    }
  }

  Future<void> _uploadFor(String requiredName, ImageSource source) async {
    final args = _args;
    final demande = _demande;
    if (args == null || demande == null) return;
    final image = await _picker.pickImage(
      source: source,
      imageQuality: 82,
      maxWidth: 1600,
    );
    if (image == null) return;
    setState(() => _creating = true);
    try {
      final category = _categoryFor(requiredName);
      final document = await _api.uploaderDocument(
        path: image.path,
        fileName: image.name.isEmpty ? 'document.jpg' : image.name,
        categorie: category,
      );
      await _api.associerDocument(
        demandeId: demande.id,
        documentId: document.id,
      );
      final refreshed = await _api.getDemandes();
      final updated = refreshed.firstWhere((item) => item.id == demande.id);
      if (!mounted) return;
      setState(() => _demande = updated);
      _showSnack('Document ajoute');
    } catch (_) {
      _showSnack('Upload impossible ou document deja ajoute');
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  String _categoryFor(String name) {
    final value = name.toLowerCase();
    if (value.contains('cin') || value.contains('carte')) return 'cin';
    if (value.contains('photo')) return 'photo_identite';
    if (value.contains('residence') || value.contains('domicile')) {
      return 'certificat_residence';
    }
    if (value.contains('naissance')) return 'acte_naissance';
    if (value.contains('medical')) return 'certificat_medical';
    if (value.contains('timbre')) return 'timbre_fiscal';
    if (value.contains('permis')) return 'permis';
    if (value.contains('passeport')) return 'passeport';
    return 'autre';
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final args = _args;
    if (args == null) {
      return const Scaffold(body: Center(child: Text('Demarche manquante')));
    }
    final completionDocs = List<Map<String, dynamic>>.from(
      _demande?.completion['documents'] ?? const [],
    );
    final required = completionDocs.isNotEmpty
        ? completionDocs
        : args.demarche.documentsRequis
              .map((name) => {'nom': name, 'fourni': false})
              .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        title: const Text('Documents'),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Ajoute les papiers',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.scaffold,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: (_demande?.completion['progress'] as num? ?? 0)
                        .toDouble(),
                    minHeight: 10,
                  ),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 0.82,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    children: [
                      for (final document in required)
                        _DocumentTile(
                          label: document['nom'] as String? ?? '',
                          added: document['fourni'] == true,
                          busy: _creating,
                          onCamera: () => _uploadFor(
                            document['nom'] as String? ?? '',
                            ImageSource.camera,
                          ),
                          onGallery: () => _uploadFor(
                            document['nom'] as String? ?? '',
                            ImageSource.gallery,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 64,
                    child: ElevatedButton.icon(
                      onPressed: _demande == null
                          ? null
                          : () => Navigator.pushNamed(
                              context,
                              SimpleMapScreen.routeName,
                              arguments: _args,
                            ),
                      icon: const Icon(Icons.location_on, size: 28),
                      label: const Text('Trouver agence'),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({
    required this.label,
    required this.added,
    required this.busy,
    required this.onCamera,
    required this.onGallery,
  });

  final String label;
  final bool added;
  final bool busy;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  IconData get _icon {
    final lower = label.toLowerCase();
    if (lower.contains('photo')) return Icons.photo_camera;
    if (lower.contains('residence') || lower.contains('domicile')) {
      return Icons.home_work;
    }
    if (lower.contains('naissance') || lower.contains('famille')) {
      return Icons.family_restroom;
    }
    return Icons.description;
  }

  @override
  Widget build(BuildContext context) {
    final color = added ? Colors.green : AppColors.highlight;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(
              added ? Icons.check_circle : _icon,
              color: color,
              size: 42,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.scaffold,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (added)
            const Text('Ajoute', style: TextStyle(color: Colors.green))
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  onPressed: busy ? null : onCamera,
                  icon: const Icon(Icons.camera_alt),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  onPressed: busy ? null : onGallery,
                  icon: const Icon(Icons.image),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
