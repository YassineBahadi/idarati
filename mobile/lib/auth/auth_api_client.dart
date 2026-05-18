import 'dart:convert';
import 'dart:io';

import 'auth_session.dart';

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
