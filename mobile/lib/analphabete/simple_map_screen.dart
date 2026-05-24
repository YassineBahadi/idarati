import 'package:flutter/material.dart';

import '../citoyen/api_client.dart';
import '../citoyen/citoyen_models.dart';
import '../theme/app_theme.dart';
import 'guided_flow_args.dart';
import 'visual_tracking_screen.dart';

class SimpleMapScreen extends StatefulWidget {
  static const routeName = '/analphabete/map';

  const SimpleMapScreen({super.key});

  @override
  State<SimpleMapScreen> createState() => _SimpleMapScreenState();
}

class _SimpleMapScreenState extends State<SimpleMapScreen> {
  final _api = CitoyenApiClient();
  GuidedFlowArgs? _args;
  bool _loading = true;
  CentreAdministratif? _center;
  CreneauRdv? _slot;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _args ??= ModalRoute.of(context)?.settings.arguments as GuidedFlowArgs?;
    if (_center == null) _load();
  }

  Future<void> _load() async {
    final args = _args;
    if (args == null) return;
    setState(() => _loading = true);
    try {
      final centers = await _api.getCentres(
        typeDemarche: args.demarche.categorie,
      );
      final center = centers.isNotEmpty ? centers.first : null;
      CreneauRdv? slot;
      if (center != null) {
        final slots = await _api.getCreneaux(
          center.id,
          DateTime.now().add(const Duration(days: 1)),
        );
        slot = slots.where((item) => item.disponible).isNotEmpty
            ? slots.firstWhere((item) => item.disponible)
            : (slots.isNotEmpty ? slots.first : null);
      }
      if (!mounted) return;
      setState(() {
        _center = center;
        _slot = slot;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _reserve() async {
    final args = _args;
    final center = _center;
    final slot = _slot;
    if (args == null || center == null || slot == null) return;
    try {
      final appointment = await _api.reserverRdv(
        demandeId: args.demandeId,
        demarcheId: args.demarche.id,
        centreId: center.id,
        date: DateTime.parse(slot.date),
        heure: slot.heure,
      );
      if (!mounted) return;
      Navigator.pushNamed(
        context,
        VisualTrackingScreen.routeName,
        arguments: args.copyWith(
          demandeId: appointment['demande_id'] as int?,
          centreId: center.id,
        ),
      );
    } catch (_) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Rendez-vous impossible')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        title: const Text('Agence proche'),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1F1EA),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: const Color(0xFFC6DFD1)),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: 60,
                              left: 28,
                              right: 28,
                              child: Container(height: 12, color: Colors.white),
                            ),
                            Positioned(
                              top: 170,
                              left: 40,
                              right: 20,
                              child: Container(height: 12, color: Colors.white),
                            ),
                            Positioned(
                              bottom: 120,
                              left: 20,
                              right: 50,
                              child: Container(height: 12, color: Colors.white),
                            ),
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 94,
                                    height: 94,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFE64A4A),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.location_on,
                                      color: Colors.white,
                                      size: 56,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _InfoCard(center: _center, slot: _slot),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 64,
                      child: ElevatedButton.icon(
                        onPressed: _center == null ? null : _reserve,
                        icon: const Icon(Icons.check_circle, size: 28),
                        label: const Text('Accepter RDV'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: OutlinedButton.icon(
                        onPressed: _load,
                        icon: const Icon(Icons.schedule, size: 24),
                        label: const Text('Autre creneau'),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.center, required this.slot});

  final CentreAdministratif? center;
  final CreneauRdv? slot;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 22),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            center?.nom ?? 'Aucune agence',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.scaffold,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(center?.adresse ?? '', textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text('${center?.distanceKm.toStringAsFixed(1) ?? '-'} km'),
          if (slot != null) ...[
            const SizedBox(height: 10),
            Text(
              '${slot!.date} - ${slot!.heure}',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ],
      ),
    );
  }
}
