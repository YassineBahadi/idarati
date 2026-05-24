import 'package:flutter/material.dart';

import '../citoyen/api_client.dart';
import '../citoyen/citoyen_models.dart';
import '../theme/app_theme.dart';
import 'guided_flow_args.dart';

class VisualTrackingScreen extends StatefulWidget {
  static const routeName = '/analphabete/tracking';

  const VisualTrackingScreen({super.key});

  @override
  State<VisualTrackingScreen> createState() => _VisualTrackingScreenState();
}

class _VisualTrackingScreenState extends State<VisualTrackingScreen> {
  final _api = CitoyenApiClient();
  bool _loading = true;
  DemandeCitoyen? _demande;
  List<NotificationCitoyen> _notifications = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final args = ModalRoute.of(context)?.settings.arguments as GuidedFlowArgs?;
    setState(() => _loading = true);
    try {
      final demandes = await _api.getDemandes();
      final notifications = await _api.getNotifications();
      DemandeCitoyen? selected;
      if (args?.demandeId != null) {
        for (final demande in demandes) {
          if (demande.id == args!.demandeId) {
            selected = demande;
            break;
          }
        }
      }
      selected ??= demandes.isNotEmpty ? demandes.first : null;
      if (!mounted) return;
      setState(() {
        _demande = selected;
        _notifications = notifications;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  List<_TrackingStep> _steps(DemandeCitoyen? demande) {
    final status = demande?.statut ?? '';
    final docsDone = (demande?.completion['provided'] as num? ?? 0) > 0;
    final appointmentDone =
        demande?.historique.any(
          (item) => '${item['label']}'.toLowerCase().contains('rendez'),
        ) ==
        true;
    final processing = {
      'EN_ATTENTE',
      'EN_COURS',
      'EN_TRAITEMENT',
      'PRETE',
      'TERMINEE',
      'ACCEPTEE',
    }.contains(status);
    final ready = {'PRETE', 'TERMINEE', 'ACCEPTEE'}.contains(status);
    return [
      _TrackingStep('الوثائق', Icons.description, docsDone),
      _TrackingStep('الموعد', Icons.calendar_month, appointmentDone),
      _TrackingStep('المعالجة', Icons.hourglass_top, processing),
      _TrackingStep('جاهز', Icons.check_circle, ready),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'متابعة الملف',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.backgroundTop),
                    SizedBox(height: 16),
                    Text(
                      'تالا بينا شوية...',
                      style: TextStyle(color: Color(0xFF6B7E82), fontSize: 14),
                    ),
                  ],
                ),
              )
            : (_demande == null ? _buildEmptyView() : _buildTrackingContent()),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/folder_icon.png',
              width: 50,
              height: 50,
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.folder_open, size: 50, color: Colors.grey[400]),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'ما كاين حتى ملف',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A2E35),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'ماعندك حتى ملف فهاد اللحظة',
            style: TextStyle(fontSize: 14, color: Color(0xFF6B7E82)),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('رجوع'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A7F64),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingContent() {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        // Icône de suivi
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: const Color(0xFF1A7F64).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            'assets/images/tracking_icon.png',
            width: 50,
            height: 50,
            errorBuilder: (context, error, stackTrace) =>
                Icon(Icons.track_changes, color: AppColors.highlight, size: 50),
          ),
        ),
        const SizedBox(height: 16),

        // Numéro de dossier
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A7F64).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _demande?.numeroDossier.isNotEmpty == true
                ? _demande!.numeroDossier
                : 'ملف رقم ${_demande?.id ?? ''}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF1A7F64),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Étapes de suivi
        for (final step in _steps(_demande)) _StepCard(step: step),
        const SizedBox(height: 24),

        // Section Messages
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.highlight.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.message, color: AppColors.highlight, size: 18),
            ),
            const SizedBox(width: 12),
            const Text(
              'الرسائل',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A2E35),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (_notifications.isEmpty)
          _MessageCard(
            message: 'ما كاين حتى رسالة جديدة',
            icon: Icons.notifications_none,
          )
        else
          ..._notifications
              .take(4)
              .map(
                (item) =>
                    _MessageCard(message: item.message, icon: Icons.volume_up),
              ),

        const SizedBox(height: 24),

        // Bouton Accueil
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            icon: Container(
              width: 22,
              height: 22,
              child: Image.asset(
                'assets/images/home_icon.png',
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.home, size: 20, color: Colors.white),
              ),
            ),
            label: const Text(
              'الصفحة الرئيسية',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A7F64),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

const _titleStyle = TextStyle(
  color: Color(0xFF1A2E35),
  fontSize: 20,
  fontWeight: FontWeight.w900,
);

class _TrackingStep {
  const _TrackingStep(this.label, this.icon, this.done);

  final String label;
  final IconData icon;
  final bool done;

  Color get color => done ? const Color(0xFF4CAF50) : const Color(0xFFE6A017);
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step});

  final _TrackingStep step;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: step.color.withOpacity(0.35), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: step.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(step.icon, color: step.color, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              step.label,
              style: const TextStyle(
                color: Color(0xFF1A2E35),
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: step.done
                  ? Colors.green.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              step.done ? Icons.check_circle : Icons.radio_button_unchecked,
              color: step.done ? const Color(0xFF4CAF50) : Colors.grey,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0EAE3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.highlight.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.highlight, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 14, color: Color(0xFF1A2E35)),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.highlight.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: IconButton(
              icon: Container(
                width: 20,
                height: 20,
                child: Image.asset(
                  'assets/images/play_icon.png',
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.play_arrow,
                    size: 18,
                    color: AppColors.highlight,
                  ),
                ),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('السماع الصوتي...'),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
