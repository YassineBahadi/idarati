import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import '../citoyen/api_client.dart';
import '../citoyen/citoyen_models.dart';
import '../screens/home_screen.dart';
import '../theme/app_theme.dart';
import 'guided_flow_args.dart';
import 'voice_guidance_screen.dart';
import 'visual_tracking_screen.dart';

class AnalphabeteHomeScreen extends StatefulWidget {
  static const routeName = '/analphabete';

  const AnalphabeteHomeScreen({super.key});

  @override
  State<AnalphabeteHomeScreen> createState() => _AnalphabeteHomeScreenState();
}

class _AnalphabeteHomeScreenState extends State<AnalphabeteHomeScreen> {
  final _api = CitoyenApiClient();
  bool _loading = true;
  List<Demarche> _demarches = [];
  List<NotificationCitoyen> _notifications = [];
  List<DemandeCitoyen> _demandes = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.getDemarches(),
        _api.getNotifications(),
        _api.getDemandes(),
      ]);
      if (!mounted) return;
      setState(() {
        _demarches = results[0] as List<Demarche>;
        _notifications = results[1] as List<NotificationCitoyen>;
        _demandes = results[2] as List<DemandeCitoyen>;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Demarche? _findDemarche(String needle) {
    final lower = needle.toLowerCase();
    for (final demarche in _demarches) {
      final haystack = '${demarche.nom} ${demarche.categorie}'.toLowerCase();
      if (haystack.contains(lower)) return demarche;
    }
    return _demarches.isNotEmpty ? _demarches.first : null;
  }

  Future<void> _chooseOption(_GuidedService service) async {
    final demarche = _findDemarche(service.query);
    if (demarche == null) {
      _showSnack('Service indisponible');
      return;
    }
    final option = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(service.label, style: _titleStyle),
              const SizedBox(height: 14),
              _OptionTile(
                icon: Icons.refresh,
                title: 'Renouveler',
                onTap: () => Navigator.pop(context, 'Renouveler'),
              ),
              _OptionTile(
                icon: Icons.add_card,
                title: 'Premiere demande',
                onTap: () => Navigator.pop(context, 'Premiere demande'),
              ),
              _OptionTile(
                icon: Icons.report_outlined,
                title: 'Perte ou vol',
                onTap: () => Navigator.pop(context, 'Perte ou vol'),
              ),
            ],
          ),
        ),
      ),
    );
    if (option == null || !mounted) return;
    Navigator.pushNamed(
      context,
      VoiceGuidanceScreen.routeName,
      arguments: GuidedFlowArgs(demarche: demarche),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final services = [
      _GuidedService('CIN', 'cin', Icons.credit_card, const Color(0xFF1A7F64)),
      _GuidedService(
        'Permis',
        'permis',
        Icons.directions_car,
        const Color(0xFFE29C28),
      ),
      _GuidedService(
        'Passeport',
        'passeport',
        Icons.travel_explore,
        const Color(0xFF2D6CDF),
      ),
      _GuidedService(
        'Etat civil',
        'naissance',
        Icons.family_restroom,
        const Color(0xFF8B5CF6),
      ),
    ];
    final user = AuthSession.user ?? {};
    final displayName = (user['prenom'] as String?)?.isNotEmpty == true
        ? user['prenom'] as String
        : 'Rokaya';

    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        title: const Text('Mode guide'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          IconButton(
            onPressed: () {
              AuthSession.logout();
              Navigator.pushNamedAndRemoveUntil(
                context,
                HomeScreen.routeName,
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Deconnexion',
          ),
        ],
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
                      color: AppColors.backgroundTop,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.record_voice_over,
                          color: Colors.white,
                          size: 72,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          displayName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Touche une image',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 0.92,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    children: [
                      for (final service in services)
                        _ServiceButton(
                          service: service,
                          onTap: () => _chooseOption(service),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _BigAction(
                    icon: Icons.track_changes,
                    title: 'Suivi',
                    subtitle: '${_demandes.length} dossier(s)',
                    onTap: () => Navigator.pushNamed(
                      context,
                      VisualTrackingScreen.routeName,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ProfileCard(user: user),
                  const SizedBox(height: 12),
                  const Text('Messages', style: _titleStyle),
                  const SizedBox(height: 8),
                  if (_notifications.isEmpty)
                    const _SoftCard(child: Text('Aucun message'))
                  else
                    ..._notifications
                        .take(3)
                        .map(
                          (notification) => _SoftCard(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.volume_up,
                                  color: AppColors.highlight,
                                  size: 34,
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(notification.message)),
                                TextButton(
                                  onPressed: () =>
                                      _showSnack('Lecture vocale simulee'),
                                  child: const Text('Ecouter'),
                                ),
                              ],
                            ),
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

class _GuidedService {
  const _GuidedService(this.label, this.query, this.icon, this.color);

  final String label;
  final String query;
  final IconData icon;
  final Color color;
}

class _ServiceButton extends StatelessWidget {
  const _ServiceButton({required this.service, required this.onTap});

  final _GuidedService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: service.color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: service.color.withValues(alpha: 0.24),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(service.icon, color: Colors.white, size: 64),
            const SizedBox(height: 16),
            Text(
              service.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        minVerticalPadding: 18,
        leading: Icon(icon, color: AppColors.highlight, size: 40),
        title: Text(title, style: _titleStyle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}

class _BigAction extends StatelessWidget {
  const _BigAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: ListTile(
        leading: Icon(icon, color: AppColors.highlight, size: 46),
        title: Text(title, style: _titleStyle),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});

  final Map<String, dynamic> user;

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.highlight,
            child: Icon(Icons.person, color: Colors.white, size: 34),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${user['prenom'] ?? ''} ${user['nom'] ?? ''}'.trim(),
                  style: _titleStyle,
                ),
                Text('${user['telephone'] ?? ''}'),
                Text('${user['ville'] ?? ''} - guide vocal'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftCard extends StatelessWidget {
  const _SoftCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE0EAE3)),
      ),
      child: child,
    );
  }
}
