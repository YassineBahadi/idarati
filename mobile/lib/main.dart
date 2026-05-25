import 'package:flutter/material.dart';

import 'screens/vocal_screen.dart';
import 'screens/home_screen.dart';
import 'screens/signup_step1_screen.dart';
import 'screens/signup_step2_screen.dart';
import 'screens/signup_step3_screen.dart';
import 'screens/login_screen.dart';
import 'screens/login_cin_screen.dart';
import 'screens/login_verification_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/main_app_screen.dart';
import 'screens/service_detail_screen.dart';

import 'theme/app_theme.dart';

void main() {
  runApp(const IdaratiApp());
}

class IdaratiApp extends StatelessWidget {
  const IdaratiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Idarati',

      theme: AppTheme.theme,

      // PAGE DE DÉMARRAGE
initialRoute: '/',  // remplace home: const VocalScreen()

routes: {
  '/': (_) => const VocalScreen(),           // VocalScreen = page de départ
  '/home': (_) => const HomeScreen(),        // HomeScreen avec sa propre route
  SignupStep1Screen.routeName: (_) => const SignupStep1Screen(),
  SignupStep2Screen.routeName: (_) => const SignupStep2Screen(),
  SignupStep3Screen.routeName: (_) => const SignupStep3Screen(),
  LoginScreen.routeName: (_) => const LoginScreen(),
  LoginCinScreen.routeName: (_) => const LoginCinScreen(),
  LoginVerificationScreen.routeName: (_) => const LoginVerificationScreen(),
  MainAppScreen.routeName: (_) => const MainAppScreen(),
  ServiceDetailScreen.routeName: (_) => const ServiceDetailScreen(),
  DashboardScreen.routeName: (_) => const DashboardScreen(),
},
    );
  }
}