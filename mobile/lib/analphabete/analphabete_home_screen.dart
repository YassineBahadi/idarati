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
      _showSnack(' هاد خدمة ماكيناش دابا');
      return;
    }
    final option = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        service.imagePath,
                        width: 56,
                        height: 56,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: service.color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            service.icon,
                            color: service.color,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        service.label,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A2E35),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _OptionTile(
                  icon: Icons.refresh,
                  title: 'تجديد',
                  subtitle: 'جدد الوثيقة ديالك',
                  onTap: () => Navigator.pop(context, 'Renouveler'),
                ),
                _OptionTile(
                  icon: Icons.add_card,
                  title: 'طلب جديد',
                  subtitle: 'خرج وثيقة لأول مرة',
                  onTap: () => Navigator.pop(context, 'Premiere demande'),
                ),
                _OptionTile(
                  icon: Icons.report_outlined,
                  title: 'ضاعة أو سرقة',
                  subtitle: 'صرح بالضياع أو السرقة',
                  onTap: () => Navigator.pop(context, 'Perte ou vol'),
                ),
                const SizedBox(height: 12),
              ],
            ),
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = [
      _GuidedService(
        'البطاقة الوطنية',
        'cin',
        Icons.credit_card,
        const Color(0xFF1A7F64),
        'assets/images/cin_icon.png',
      ),
      _GuidedService(
        'البيرمي ديال السياقة',
        'permis',
        Icons.directions_car,
        const Color(0xFFE29C28),
        'assets/images/permis_icon.png',
      ),
      _GuidedService(
        'الباسبور',
        'passeport',
        Icons.travel_explore,
        const Color(0xFF2D6CDF),
        'assets/images/passeport_icon.png',
      ),
      _GuidedService(
        'الحالة المدنية',
        'naissance',
        Icons.family_restroom,
        const Color(0xFF8B5CF6),
        'assets/images/etat_civil_icon.png',
      ),
    ];

    final user = AuthSession.user ?? {};
    final displayName = (user['prenom'] as String?)?.isNotEmpty == true
        ? user['prenom'] as String
        : 'روقية';

    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.mic, size: 18, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'الوضعية الصوتية',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        centerTitle: true,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: Colors.white,
                ),
                onPressed: () => _showNotificationsDialog(),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              AuthSession.logout();
              Navigator.pushNamedAndRemoveUntil(
                context,
                HomeScreen.routeName,
                (route) => false,
              );
            },
          ),
        ],
      ),
      drawer: _buildDrawer(displayName),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Carte de bienvenue avec micro
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A7F64), Color(0xFF0D5C48)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1A7F64).withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.mic,
                              color: Colors.white,
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'كيفاش نقدر نعاونك؟',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'المس الميكروفون باش تهضر',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Grille des services avec images
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: [
                        for (final service in services)
                          _ServiceButton(
                            service: service,
                            onTap: () => _chooseOption(service),
                          ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Section Suivi
                    _BigAction(
                      icon: Icons.track_changes,
                      title: 'متابعة الملفات',
                      subtitle: '${_demandes.length} ملف(ات) فهاد اللحظة',
                      badge: _demandes.where((d) => d.isActive).length,
                      onTap: () => Navigator.pushNamed(
                        context,
                        VisualTrackingScreen.routeName,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Carte profil
                    _ProfileCard(user: user),

                    const SizedBox(height: 20),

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
                          child: Icon(
                            Icons.message,
                            color: AppColors.highlight,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'الرسائل الجديدة',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A2E35),
                          ),
                        ),
                        const Spacer(),
                        if (_notifications.length > 3)
                          TextButton(
                            onPressed: () => _showNotificationsDialog(),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.highlight,
                            ),
                            child: const Text('كلشي'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (_notifications.isEmpty)
                      _SoftCard(
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.notifications_none,
                                color: Colors.grey[400],
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ما كاين حتى رسالة',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'جديدة فهاد اللحظة',
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._notifications
                          .take(3)
                          .map(
                            (notification) => _NotificationCard(
                              notification: notification,
                              onTap: () =>
                                  _showNotificationDetail(notification),
                              onListen: () => _showSnack('السماع الصوتي...'),
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDrawer(String displayName) {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: const BoxDecoration(
              color: Color(0xFF1A7F64),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mic, size: 14, color: Colors.white70),
                      SizedBox(width: 6),
                      Text(
                        'وضعية صوتية',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildDrawerItem(
                  icon: Icons.home_outlined,
                  title: 'الصفحة الرئيسية',
                  onTap: () => Navigator.pop(context),
                ),
                _buildDrawerItem(
                  icon: Icons.folder_outlined,
                  title: 'الملفات ديالي',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(
                      context,
                      VisualTrackingScreen.routeName,
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.notifications_outlined,
                  title: 'الإشعارات',
                  onTap: () {
                    Navigator.pop(context);
                    _showNotificationsDialog();
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.help_outline,
                  title: 'المساعدة',
                  onTap: () => _showSnack('مساعدة صوتية متاحة'),
                ),
                const Divider(),
                _buildDrawerItem(
                  icon: Icons.logout,
                  title: 'الخروج',
                  onTap: () {
                    Navigator.pop(context);
                    AuthSession.logout();
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      HomeScreen.routeName,
                      (route) => false,
                    );
                  },
                  isDestructive: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : const Color(0xFF1A2E35),
        size: 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : const Color(0xFF1A2E35),
          fontWeight: FontWeight.w500,
          fontSize: 15,
        ),
      ),
      trailing: Icon(Icons.chevron_right, size: 20, color: Colors.grey[400]),
      onTap: onTap,
    );
  }

  void _showNotificationsDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 60,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.highlight.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.notifications,
                        color: AppColors.highlight,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'الإشعارات',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A2E35),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey[600],
                      ),
                      child: const Text('قفل'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _notifications.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.notifications_none,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'ما كاين حتى إشعار',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        itemCount: _notifications.length,
                        separatorBuilder: (_, __) => const Divider(indent: 70),
                        itemBuilder: (context, index) {
                          final notification = _notifications[index];
                          return _NotificationCard(
                            notification: notification,
                            onTap: () => _showNotificationDetail(notification),
                            onListen: () => _showSnack('السماع الصوتي...'),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationDetail(NotificationCitoyen notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(
              Icons.notifications_active,
              color: AppColors.highlight,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                notification.displayTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2E35),
                ),
              ),
            ),
          ],
        ),
        content: Text(
          notification.message,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF4A5B5F),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => _showSnack('السماع الصوتي'),
            style: TextButton.styleFrom(foregroundColor: AppColors.highlight),
            child: const Text('🔊 سماع'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.backgroundTop,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('حسنا'),
          ),
        ],
      ),
    );
  }
}

// Extensions
extension on NotificationCitoyen {
  bool get isRead => false;
}

extension NotificationCitoyenDisplay on NotificationCitoyen {
  String get displayTitle {
    switch (type.toUpperCase()) {
      case 'RENDEZ_VOUS':
      case 'RDV':
        return 'موعد';
      case 'STATUT':
      case 'DEMANDE':
        return 'طلب';
      case 'DOCUMENT':
        return 'وثيقة';
      case 'RAPPEL':
        return 'تذكير';
      default:
        return 'إشعار';
    }
  }
}

extension DemandeCitoyenDisplay on DemandeCitoyen {
  bool get isActive {
    const activeStatuses = {
      'CREEE',
      'DOCUMENTS_EN_ATTENTE',
      'EN_ATTENTE',
      'EN_COURS',
      'EN_TRAITEMENT',
      'PRETE',
      'ACCEPTEE',
    };
    return activeStatuses.contains(statut.toUpperCase());
  }
}

// Widgets
class _GuidedService {
  const _GuidedService(
    this.label,
    this.query,
    this.icon,
    this.color,
    this.imagePath,
  );
  final String label;
  final String query;
  final IconData icon;
  final Color color;
  final String imagePath;
}

class _ServiceButton extends StatelessWidget {
  const _ServiceButton({required this.service, required this.onTap});
  final _GuidedService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey[100]!, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                service.imagePath,
                width: 72,
                height: 72,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: service.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Icon(service.icon, color: service.color, size: 40),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              service.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF1A2E35),
                fontSize: 18,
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
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F8F7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.highlight.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: AppColors.highlight, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(0xFF1A2E35),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: Color(0xFF6B7E82)),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 18,
          color: Colors.grey[400],
        ),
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
    this.badge = 0,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A7F64), Color(0xFF0D5C48)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A7F64).withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (badge > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6A017),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$badge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.8),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});
  final Map<String, dynamic> user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey[100]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.04),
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
              color: AppColors.highlight.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.person, color: AppColors.highlight, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${user['prenom'] ?? ''} ${user['nom'] ?? ''}'.trim(),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A2E35),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${user['telephone'] ?? ''}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7E82),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.highlight.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mic, size: 12, color: AppColors.highlight),
                      SizedBox(width: 4),
                      Text(
                        'وضعية صوتية',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit_outlined, color: Colors.grey[400], size: 20),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onListen,
  });
  final NotificationCitoyen notification;
  final VoidCallback onTap;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[100]!, width: 1),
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
              child: Icon(
                Icons.volume_up,
                color: AppColors.highlight,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.message,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1A2E35),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatDate(DateTime.now()),
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppColors.highlight.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.play_arrow,
                  size: 20,
                  color: AppColors.highlight,
                ),
                onPressed: onListen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return 'اليوم على الساعة ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _SoftCard extends StatelessWidget {
  const _SoftCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[100]!, width: 1),
      ),
      child: child,
    );
  }
}
