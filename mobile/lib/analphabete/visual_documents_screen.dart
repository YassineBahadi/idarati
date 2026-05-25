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
      _showSnack('ما قدرناش نوجدو الطلب');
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
      _showSnack('الوثيقة تزادت');
    } catch (_) {
      _showSnack('ما قدرناش نزيدو الوثيقة ولا راه تزادت من قبل');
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

  String _documentLabelDarija(String name) {
    final value = name.toLowerCase();
    if (value.contains('ancienne cin')) return 'البطاقة الوطنية القديمة';
    if (value.contains('cin') || value.contains('carte')) {
      return 'نسخة من البطاقة الوطنية';
    }
    if (value.contains('photo')) return 'تصاور ديال التعريف';
    if (value.contains('residence') || value.contains('domicile')) {
      return 'شهادة السكنى';
    }
    if (value.contains('naissance')) return 'عقد الازدياد';
    if (value.contains('livret') || value.contains('famille')) {
      return 'نسخة من دفتر الحالة المدنية';
    }
    if (value.contains('recu') ||
        value.contains('paiement') ||
        value.contains('timbre')) {
      return 'وصل الخلاص ولا التنبر';
    }
    if (value.contains('medical')) return 'شهادة طبية';
    if (value.contains('permis expire')) return 'البيرمي القديم';
    if (value.contains('permis')) return 'البيرمي';
    if (value.contains('passeport')) return 'الباسبور القديم';
    if (value.contains('declaration') ||
        value.contains('perte') ||
        value.contains('vol')) {
      return 'تصريح بالضياع ولا السرقة';
    }
    if (value.contains('formulaire')) return 'مطبوع الطلب';
    if (value.contains('commune')) return 'معلومات الجماعة';
    if (value.contains('reference')) return 'مراجع الوثيقة';
    if (value.contains('attestation')) return 'شهادة النجاح ولا ملف الطوموبيل';
    return name;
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
      return const Scaffold(body: Center(child: Text('المسطرة ناقصة')));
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
        title: const Text(
          'الوثائق',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.upload_file,
                            color: AppColors.backgroundTop,
                            size: 34,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'زيد الوراق',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'صور الورقة ولا اختار صورة من التليفون ديالك.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  LinearProgressIndicator(
                    value: (_demande?.completion['progress'] as num? ?? 0)
                        .toDouble(),
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(999),
                    backgroundColor: AppColors.border,
                    color: AppColors.highlight,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_demande?.completion['provided'] ?? 0}/${_demande?.completion['total'] ?? required.length} وثائق تزادو',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: required.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.68,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                    itemBuilder: (context, index) {
                      final document = required[index];
                      final name = document['nom'] as String? ?? '';
                      return _DocumentTile(
                        label: _documentLabelDarija(name),
                        added: document['fourni'] == true,
                        busy: _creating,
                        onCamera: () => _uploadFor(name, ImageSource.camera),
                        onGallery: () => _uploadFor(name, ImageSource.gallery),
                      );
                    },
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
                      label: const Text(
                        'قلب على الإدارة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withOpacity(0.35), width: 2),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CircleAvatar(
              radius: 34,
              backgroundColor: color.withOpacity(0.14),
              child: Icon(
                added ? Icons.check_circle : _icon,
                color: color,
                size: 38,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                height: 1.15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (added)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'تزادت',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          else
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: FilledButton.icon(
                    onPressed: busy ? null : onCamera,
                    icon: const Icon(Icons.camera_alt, size: 19),
                    label: const Text(
                      'الكاميرا',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : onGallery,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.backgroundTop,
                      side: const BorderSide(
                        color: AppColors.highlight,
                        width: 1.4,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    icon: const Icon(Icons.image, size: 19),
                    label: const Text(
                      'اختار من الصور',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
