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
      _TrackingStep('Documents', Icons.description, docsDone),
      _TrackingStep('Rendez-vous', Icons.calendar_month, appointmentDone),
      _TrackingStep('Traitement', Icons.hourglass_top, processing),
      _TrackingStep('Pret', Icons.check_circle, ready),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        title: const Text('Suivi'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  const Icon(
                    Icons.track_changes,
                    color: AppColors.highlight,
                    size: 90,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _demande?.numeroDossier.isNotEmpty == true
                        ? _demande!.numeroDossier
                        : 'Votre dossier',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.scaffold,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 24),
                  for (final step in _steps(_demande)) _StepCard(step: step),
                  const SizedBox(height: 20),
                  const Text('Messages', style: _titleStyle),
                  const SizedBox(height: 8),
                  if (_notifications.isEmpty)
                    const _MessageCard(message: 'Aucun message')
                  else
                    ..._notifications
                        .take(4)
                        .map((item) => _MessageCard(message: item.message)),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 62,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.popUntil(context, (route) => route.isFirst),
                      icon: const Icon(Icons.home, size: 26),
                      label: const Text('Accueil'),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

const _titleStyle = TextStyle(
  color: AppColors.scaffold,
  fontSize: 20,
  fontWeight: FontWeight.w900,
);

class _TrackingStep {
  const _TrackingStep(this.label, this.icon, this.done);

  final String label;
  final IconData icon;
  final bool done;

  Color get color => done ? Colors.green : Colors.orange;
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
        border: Border.all(color: step.color.withValues(alpha: 0.35), width: 2),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: step.color.withValues(alpha: 0.15),
            child: Icon(step.icon, color: step.color, size: 34),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              step.label,
              style: const TextStyle(
                color: AppColors.scaffold,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Icon(
            step.done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: step.done ? Colors.green : Colors.grey,
            size: 34,
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0EAE3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.volume_up, color: AppColors.highlight, size: 34),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Lecture vocale simulee')),
              );
            },
            child: const Text('Ecouter'),
          ),
        ],
      ),
    );
  }
}
