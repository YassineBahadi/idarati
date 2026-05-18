import '../analphabete/analphabete_home_screen.dart';
import '../citoyen/citoyen_classique_screen.dart';

class AuthSession {
  static String? token;
  static Map<String, dynamic>? user;
  static String? pendingIdentifier;
  static String? pendingPassword;
  static Map<String, dynamic> pendingRegister = {};

  static bool get isAuthenticated => token != null;

  static String routeForMode(String? mode) {
    return mode == 'analphabete'
        ? AnalphabeteHomeScreen.routeName
        : CitoyenClassiqueScreen.routeName;
  }

  static void saveAuth(Map<String, dynamic> response) {
    token = response['access_token'] as String?;
    user = response['user'] as Map<String, dynamic>?;
  }

  static void logout() {
    token = null;
    user = null;
    pendingIdentifier = null;
    pendingPassword = null;
    pendingRegister = {};
  }
}
