// frontend/lib/services/api_service.dart
// Ce fichier gère toute la communication avec le backend

import 'dart:io';
import 'package:dio/dio.dart';

class ApiService {
  // ⚠️ Change cette URL selon ton environnement
  // Sur émulateur Android  → 10.0.2.2:8000
  // Sur vrai téléphone     → l'IP de ton PC (ex: 192.168.1.5:8000)
  static const String baseUrl = 'http://10.0.2.2:8000';

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
   receiveTimeout: const Duration(minutes: 2),
   connectTimeout: const Duration(minutes: 2),
  ));

  /// Envoie le fichier audio et reçoit texte + audio réponse
Future<Map<String, String?>> transcribeAudio(String audioPath) async {
  try {
    final formData = FormData.fromMap({
      'audio': await MultipartFile.fromFile(
        audioPath,
        filename: 'recording.m4a',
      ),
    });

    final response = await _dio.post(
      '/ia/voice',
      data: formData,
      options: Options(
        headers: {'Content-Type': 'multipart/form-data'},
        receiveTimeout: const Duration(minutes: 2),
        connectTimeout: const Duration(minutes: 2),
      ),
    );

    if (response.statusCode == 200) {
      return {
        'reponse'          : response.data['reponse'],
        'texte_utilisateur': response.data['texte_utilisateur'],
        'audio_base64'     : response.data['audio_base64'],
      };
    }
    return {'reponse': 'Erreur serveur'};
  } catch (e) {
    return {'reponse': 'Erreur: $e'};
  }
}

  /// Envoie un message texte au backend
  Future<String> sendTextMessage(String message) async {
    try {
      final response = await _dio.post(
        '/ia/chat',
        data: {'question': message},
      );

      if (response.statusCode == 200) {
        return response.data['reponse'] ?? 'Pas de réponse';
      } else {
        return 'Erreur serveur: ${response.statusCode}';
      }
    } catch (e) {
      return 'Erreur connexion: $e';
    }
  }
}