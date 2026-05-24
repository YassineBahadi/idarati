import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'guided_flow_args.dart';
import 'visual_documents_screen.dart';

class VoiceGuidanceScreen extends StatefulWidget {
  static const routeName = '/analphabete/voice';

  const VoiceGuidanceScreen({super.key});

  @override
  State<VoiceGuidanceScreen> createState() => _VoiceGuidanceScreenState();
}

class _VoiceGuidanceScreenState extends State<VoiceGuidanceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _step = 0;

  final _messages = const [
    'اشنو بغيت تدير؟',
    'سمح ليا. غادي نوريك الوثائق',
    'تزيد تصوير الوثائق',
  ];

  final _subtitles = const [
    'تكلّم معايا باش نعاونك',
    'تحتاج هاد الوثائق باش تكمل',
    'تقدر تزيد تصوّر من هنا',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      lowerBound: 0.88,
      upperBound: 1.08,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as GuidedFlowArgs?;
    if (args == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAF9),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 40,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'الخدمة مفقودة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A2E35),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'عذراً، هاد الخدمة ما كاينةش دابا',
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
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          args.demarche.categorie.isEmpty
              ? 'مرشد صوتي'
              : args.demarche.categorie,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // Animation du micro avec image
              ScaleTransition(
                scale: _controller,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF1A7F64),
                        const Color(0xFF0D5C48),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1A7F64).withOpacity(0.4),
                        blurRadius: 35,
                        spreadRadius: 12,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/mic_icon.png',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.mic, color: Colors.white, size: 70),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),

              // Message principal
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      _messages[_step],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF1A2E35),
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _subtitles[_step],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF6B7E82),
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Nom de la démarche
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A7F64).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  args.demarche.nom,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF1A7F64),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const Spacer(),

              // Bouton principal (Simuler voix / Voir papiers)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (_step < _messages.length - 1) {
                      setState(() => _step++);
                    } else {
                      Navigator.pushNamed(
                        context,
                        VisualDocumentsScreen.routeName,
                        arguments: args,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A7F64),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        child: Image.asset(
                          'assets/images/voice_icon.png',
                          errorBuilder: (context, error, stackTrace) => Icon(
                            _step < _messages.length - 1
                                ? Icons.play_arrow
                                : Icons.visibility,
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _step < _messages.length - 1
                            ? 'سماع الصوت'
                            : 'شوف الوثائق',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Bouton secondaire (Choisir avec la main)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    VisualDocumentsScreen.routeName,
                    arguments: args,
                  ),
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
                        width: 22,
                        height: 22,
                        child: Image.asset(
                          'assets/images/hand_icon.png',
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.touch_app,
                                size: 20,
                                color: Color(0xFF1A7F64),
                              ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'ختار بالإيد',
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
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
