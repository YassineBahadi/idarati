import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/signup_step1_screen.dart';
import 'screens/signup_step2_screen.dart';
import 'screens/login_screen.dart';
import 'screens/login_cin_screen.dart';
import 'screens/dashboard_screen.dart';
import 'theme/app_theme.dart';
import 'analphabete/analphabete_home_screen.dart';
import 'analphabete/simple_map_screen.dart';
import 'analphabete/visual_documents_screen.dart';
import 'analphabete/visual_tracking_screen.dart';
import 'analphabete/voice_guidance_screen.dart';
import 'citoyen/citoyen_classique_screen.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const IdaratiApp());

  Future<void> requestPermissions() async {
  await Permission.microphone.request();
  }
}

class IdaratiApp extends StatelessWidget {
  const IdaratiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Idarati',
      theme: AppTheme.theme,
      initialRoute: HomeScreen.routeName,
      routes: {
        HomeScreen.routeName: (_) => const HomeScreen(),
        SignupStep1Screen.routeName: (_) => const SignupStep1Screen(),
        SignupStep2Screen.routeName: (_) => const SignupStep2Screen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        LoginCinScreen.routeName: (_) => const LoginCinScreen(),
        DashboardScreen.routeName: (_) => const DashboardScreen(),

        AnalphabeteHomeScreen.routeName: (_) => const AnalphabeteHomeScreen(),
        VoiceGuidanceScreen.routeName: (_) => const VoiceGuidanceScreen(),
        VisualDocumentsScreen.routeName: (_) => const VisualDocumentsScreen(),
        SimpleMapScreen.routeName: (_) => const SimpleMapScreen(),
        VisualTrackingScreen.routeName: (_) => const VisualTrackingScreen(),
        CitoyenClassiqueScreen.routeName: (_) => const CitoyenClassiqueScreen(),
      },
    );
  }
}
