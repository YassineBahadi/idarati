import 'package:flutter/material.dart';

import '../citoyen/api_client.dart';
import '../citoyen/citoyen_models.dart';
import '../location/gps_location.dart';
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
  List<CentreAdministratif> _centers = [];
  String _city = 'Casablanca';
  GpsPosition? _gpsPosition;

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
        ville: _gpsPosition == null ? _city : null,
        lat: _gpsPosition?.lat,
        lng: _gpsPosition?.lng,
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
        _centers = centers;
        _slot = slot;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _locateMe() async {
    setState(() => _loading = true);
    try {
      final position = await GpsLocation.current();
      if (!mounted) return;
      if (position == null) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('GPS ما خدمش، اختار المدينة')),
        );
        return;
      }
      _gpsPosition = position;
      await _load();
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('سمح للتطبيق يعرف البلاصة ديالك')),
      );
    }
  }

  Future<void> _chooseCity(String city) async {
    _city = city;
    _gpsPosition = null;
    await _load();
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
      ).showSnackBar(const SnackBar(content: Text('الموعد ما قدرش يتدار')));
    }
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
          'أقرب مركز',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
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
            : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Carte de la localisation stylisée
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFE8F5F0),
                              const Color(0xFFD5E8E0),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: const Color(0xFFC6DFD1),
                            width: 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            // Lignes décoratives (routes simplifiées)
                            Positioned(
                              top: 60,
                              left: 28,
                              right: 28,
                              child: Container(
                                height: 3,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                            Positioned(
                              top: 130,
                              left: 40,
                              right: 60,
                              child: Container(
                                height: 3,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                            Positioned(
                              top: 200,
                              left: 20,
                              right: 80,
                              child: Container(
                                height: 3,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                            Positioned(
                              bottom: 140,
                              left: 50,
                              right: 30,
                              child: Container(
                                height: 3,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                            // Point central (position de l'utilisateur)
                            Positioned(
                              top: 120,
                              left: 60,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A7F64),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                            // Icône marqueur de localisation
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Icône marqueur avec image
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(40),
                                      child: Image.asset(
                                        'assets/images/location_marker.png',
                                        width: 50,
                                        height: 50,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Icon(
                                                  Icons.location_on,
                                                  color: const Color(
                                                    0xFFE64A4A,
                                                  ),
                                                  size: 50,
                                                ),
                                      ),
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
                    const SizedBox(height: 20),

                    // Bouton Accepter RDV
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _center == null || _slot == null
                            ? null
                            : _reserve,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A7F64),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          disabledBackgroundColor: Colors.grey[300],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              child: Image.asset(
                                'assets/images/check_icon.png',
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.check_circle,
                                      size: 22,
                                      color: Colors.white,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'نعم هاد الموعد',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Bouton Autre créneau
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton(
                        onPressed: _load,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFF1A7F64),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              child: Image.asset(
                                'assets/images/calendar_icon.png',
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.calendar_today,
                                      size: 18,
                                      color: Color(0xFF1A7F64),
                                    ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'موعد آخر',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A7F64),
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
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Nom du centre avec icône
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 24,
                height: 24,
                child: Image.asset(
                  'assets/images/building_icon.png',
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.location_city,
                    size: 20,
                    color: Color(0xFF1A7F64),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  center?.nom ?? 'ماكاين حتى مركز',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF1A2E35),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Adresse avec icône
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                child: Image.asset(
                  'assets/images/address_icon.png',
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.location_on,
                    size: 16,
                    color: Color(0xFF6B7E82),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  center?.adresse ?? 'عنوان المركز',
                  style: const TextStyle(
                    color: Color(0xFF4A5B5F),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Distance avec icône
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                child: Image.asset(
                  'assets/images/distance_icon.png',
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.straighten,
                    size: 16,
                    color: Color(0xFF6B7E82),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${center?.distanceKm.toStringAsFixed(1) ?? '-'} كيلومتر',
                style: const TextStyle(color: Color(0xFF4A5B5F), fontSize: 13),
              ),
            ],
          ),

          if (slot != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A7F64).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    child: Image.asset(
                      'assets/images/clock_icon.png',
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.access_time,
                        size: 16,
                        color: Color(0xFF1A7F64),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${slot!.date} - ${slot!.heure}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Color(0xFF1A7F64),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
