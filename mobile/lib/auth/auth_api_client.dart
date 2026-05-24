import 'dart:convert';
import 'dart:io';

import 'auth_session.dart';

class ApiErrorMessages {
  static String from(Object error, {String fallback = 'Erreur inattendue'}) {
    if (error is SocketException) {
      return 'Backend indisponible. Verifiez que le serveur est lance.';
    }
    if (error is HttpException) {
      return _fromBody(error.message, fallback: fallback);
    }
    if (error is FormatException) {
      return 'Reponse backend invalide.';
    }
    return fallback;
  }

  static String _fromBody(String body, {required String fallback}) {
    if (body.trim().isEmpty) return fallback;

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        return _detailToMessage(detail, fallback: fallback);
      }
    } catch (_) {
      return _friendlyMessage(body, fallback: fallback);
    }

    return _friendlyMessage(body, fallback: fallback);
  }

  static String _detailToMessage(Object? detail, {required String fallback}) {
    if (detail is String) {
      return _friendlyMessage(detail, fallback: fallback);
    }
    if (detail is List && detail.isNotEmpty) {
      final first = detail.first;
      if (first is Map<String, dynamic>) {
        final msg = first['msg'];
        if (msg is String && msg.isNotEmpty) {
          return _friendlyMessage(msg, fallback: fallback);
        }
      }
    }
    if (detail is Map<String, dynamic>) {
      final message = detail['message'] ?? detail['error'] ?? detail['detail'];
      if (message is String) {
        return _friendlyMessage(message, fallback: fallback);
      }
    }
    return fallback;
  }

  static String _friendlyMessage(String message, {required String fallback}) {
    final clean = message.trim();
    final lower = clean.toLowerCase();

    if (lower.contains('compte deja existant') ||
        lower.contains('already exists') ||
        lower.contains('duplicate')) {
      return 'Un compte existe deja avec cet email, telephone ou CIN.';
    }
    if (lower.contains('identifiants invalides')) {
      return 'Identifiant ou mot de passe incorrect.';
    }
    if (lower.contains('cin invalide')) {
      return 'CIN introuvable. Verifiez le numero saisi.';
    }
    if (lower.contains('date de naissance invalide') &&
        lower.contains('format attendu')) {
      return 'Date de naissance invalide. Format attendu : JJ/MM/AAAA.';
    }
    if (lower.contains('date de naissance invalide')) {
      return 'La date de naissance ne correspond pas au compte.';
    }
    if (lower.contains('telephone') && lower.contains('cin')) {
      return 'Le telephone et la CIN sont obligatoires.';
    }
    if (lower.contains('mode utilisateur invalide')) {
      return 'Mode utilisateur invalide. Choisissez classique ou guide vocal.';
    }
    if (lower.contains('document cin obligatoire')) {
      return 'Ajoutez une photo ou un fichier de votre CIN.';
    }
    if (lower.contains('cin obligatoire')) {
      return 'La CIN est obligatoire.';
    }
    if (lower.contains('format de document non supporte')) {
      return 'Format non supporte. Utilisez JPG, PNG, WEBP, HEIC ou PDF.';
    }
    if (lower.contains('document cin vide')) {
      return 'Le document CIN est vide. Choisissez un autre fichier.';
    }
    if (lower.contains('document cin trop volumineux')) {
      return 'Document CIN trop volumineux. Taille maximale : 8 Mo.';
    }
    if (lower.contains('connection refused') ||
        lower.contains('connection failed') ||
        lower.contains('network is unreachable')) {
      return 'Backend indisponible. Verifiez le port et relancez le serveur.';
    }
    if (clean.startsWith('Erreur ')) return clean;
    return clean.isEmpty ? fallback : clean;
  }
}

class AuthApiClient {
  AuthApiClient({this.baseUrl = 'http://10.0.2.2:8015'});

  final String baseUrl;
  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 4);

  Future<Map<String, dynamic>> register(Map<String, dynamic> payload) {
    return _post(Uri.parse('$baseUrl/auth/register'), payload);
  }

  Future<Map<String, dynamic>> login(String identifiant, String motDePasse) {
    return _post(Uri.parse('$baseUrl/auth/login'), {
      'identifiant': identifiant,
      'mot_de_passe': motDePasse,
    });
  }

  Future<Map<String, dynamic>> loginWithCin({
    required String cin,
    required String dateNaissance,
    required String documentPath,
  }) async {
    final uri = Uri.parse('$baseUrl/auth/login-cin');
    final boundary = '----idarati-${DateTime.now().microsecondsSinceEpoch}';
    final file = File(documentPath);
    final fileName = file.uri.pathSegments.last;
    final request = await _client.postUrl(uri);
    request.headers.contentType = ContentType(
      'multipart',
      'form-data',
      parameters: {'boundary': boundary},
    );

    void addField(String name, String value) {
      request.write('--$boundary\r\n');
      request.write('Content-Disposition: form-data; name="$name"\r\n\r\n');
      request.write('$value\r\n');
    }

    addField('cin', cin);
    addField('date_naissance', dateNaissance);
    request.write('--$boundary\r\n');
    request.write(
      'Content-Disposition: form-data; name="document"; filename="$fileName"\r\n',
    );
    request.write('Content-Type: application/octet-stream\r\n\r\n');
    await request.addStream(file.openRead());
    request.write('\r\n--$boundary--\r\n');

    final response = await request.close();
    return _decodeObject(response);
  }

  Future<Map<String, dynamic>> me() async {
    final request = await _client.getUrl(Uri.parse('$baseUrl/auth/me'));
    _addAuth(request);
    final response = await request.close();
    return _decodeObject(response);
  }

  Future<Map<String, dynamic>> updateMe(Map<String, dynamic> payload) {
    return _put(Uri.parse('$baseUrl/users/me'), payload);
  }

  Future<Map<String, dynamic>> _post(
    Uri uri,
    Map<String, dynamic> payload,
  ) async {
    final request = await _client.postUrl(uri);
    request.headers.contentType = ContentType.json;
    _addAuth(request);
    request.write(jsonEncode(payload));
    final response = await request.close();
    return _decodeObject(response);
  }

  Future<Map<String, dynamic>> _put(
    Uri uri,
    Map<String, dynamic> payload,
  ) async {
    final request = await _client.putUrl(uri);
    request.headers.contentType = ContentType.json;
    _addAuth(request);
    request.write(jsonEncode(payload));
    final response = await request.close();
    return _decodeObject(response);
  }

  void _addAuth(HttpClientRequest request) {
    final token = AuthSession.token;
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
  }

  Future<Map<String, dynamic>> _decodeObject(
    HttpClientResponse response,
  ) async {
    final body = await utf8.decoder.bind(response).join();
    if (response.statusCode >= 400) {
      throw HttpException(
        body.isEmpty ? 'Erreur ${response.statusCode}' : body,
      );
    }
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Reponse API inattendue');
    }
    return decoded;
  }
}
