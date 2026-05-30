import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../auth/auth_session.dart';
import 'citoyen_models.dart';

class CitoyenApiClient {
  CitoyenApiClient({this.baseUrl = 'http://10.0.2.2:8015'});

  final String baseUrl;
  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 3);

  Future<List<Demarche>> getDemarches({String? query}) async {
    final uri =
        Uri.parse(
          query == null || query.isEmpty
              ? '$baseUrl/procedures'
              : '$baseUrl/procedures/search',
        ).replace(
          queryParameters: query == null || query.isEmpty ? null : {'q': query},
        );
    final data = await _getList(uri);
    return data.map((item) => Demarche.fromJson(item)).toList();
  }

  Future<List<CentreAdministratif>> getCentres({
    String? typeDemarche,
    String? ville,
    double? lat,
    double? lng,
  }) async {
    final uri = Uri.parse('$baseUrl/centers/nearby').replace(
      queryParameters: {
        if (ville != null && ville.isNotEmpty) 'city': ville,
        if (typeDemarche != null) 'procedure_type': typeDemarche,
        if (lat != null) 'lat': '$lat',
        if (lng != null) 'lng': '$lng',
      },
    );
    final data = await _getList(uri);
    return data.map((item) => CentreAdministratif.fromJson(item)).toList();
  }

  Future<CentreAdministratif> getCentre(int centerId) async {
    final data = await _getObject(Uri.parse('$baseUrl/centers/$centerId'));
    return CentreAdministratif.fromJson(data);
  }

  Future<List<CreneauRdv>> getCreneaux(int centreId, DateTime day) async {
    final date = day.toIso8601String().split('T').first;
    final uri = Uri.parse(
      '$baseUrl/appointments/slots',
    ).replace(queryParameters: {'center_id': '$centreId', 'day': date});
    final data = await _getList(uri);
    return data.map((item) => CreneauRdv.fromJson(item)).toList();
  }

  Future<Map<String, dynamic>> reserverRdv({
    int? demandeId,
    required int demarcheId,
    required int centreId,
    required DateTime date,
    required String heure,
  }) {
    return _post(Uri.parse('$baseUrl/appointments'), {
      'demande_id': demandeId,
      'demarche_id': demarcheId,
      'centre_id': centreId,
      'date': date.toIso8601String().split('T').first,
      'heure': heure,
    });
  }

  Future<List<RendezVousCitoyen>> getRendezVous() async {
    final data = await _getList(Uri.parse('$baseUrl/appointments'));
    return data.map((item) => RendezVousCitoyen.fromJson(item)).toList();
  }

  Future<Map<String, dynamic>> modifierRdv({
    required int rendezVousId,
    int? demandeId,
    required int demarcheId,
    required int centreId,
    required DateTime date,
    required String heure,
  }) {
    return _put(Uri.parse('$baseUrl/appointments/$rendezVousId'), {
      'demande_id': demandeId,
      'demarche_id': demarcheId,
      'centre_id': centreId,
      'date': date.toIso8601String().split('T').first,
      'heure': heure,
    });
  }

  Future<Map<String, dynamic>> annulerRdv(int appointmentId) async {
    final request = await _client.deleteUrl(
      Uri.parse('$baseUrl/appointments/$appointmentId'),
    );
    _addAuth(request);
    final response = await request.close();
    return _decodeObject(response);
  }

  Future<Map<String, dynamic>> creerDemande({
    required int demarcheId,
    int? centreId,
    List<int> documents = const [],
  }) {
    return _post(Uri.parse('$baseUrl/requests'), {
      'demarche_id': demarcheId,
      'centre_id': centreId,
      'documents': documents,
    });
  }

  Future<List<DemandeCitoyen>> getDemandes() async {
    final data = await _getList(Uri.parse('$baseUrl/requests'));
    return data.map((item) => DemandeCitoyen.fromJson(item)).toList();
  }

  Future<List<CoffreDocument>> getDocuments() async {
    final data = await _getList(Uri.parse('$baseUrl/documents'));
    return data.map((item) => CoffreDocument.fromJson(item)).toList();
  }

  Future<CoffreDocument> uploaderDocument({
    required String path,
    required String fileName,
    required String categorie,
  }) async {
    final file = File(path);
    final length = await file.length();
    final extension = fileName.toLowerCase().split('.').last;
    const allowed = {'pdf', 'jpg', 'jpeg', 'png'};
    if (!allowed.contains(extension)) {
      throw const FormatException('Format non accepte');
    }
    const maxBytes = 10 * 1024 * 1024;
    if (length > maxBytes) {
      throw const FormatException('Fichier trop grand');
    }

    final boundary = '----idarati-${DateTime.now().millisecondsSinceEpoch}';
    final uri = Uri.parse(
      '$baseUrl/documents/upload',
    ).replace(queryParameters: {'categorie': categorie});
    final request = await _client.postUrl(uri);
    _addAuth(request);
    request.headers.set(
      HttpHeaders.contentTypeHeader,
      'multipart/form-data; boundary=$boundary',
    );
    final contentType = _contentTypeFor(extension);
    request.write('--$boundary\r\n');
    request.write(
      'Content-Disposition: form-data; name="file"; filename="$fileName"\r\n',
    );
    request.write('Content-Type: $contentType\r\n\r\n');
    await request.addStream(file.openRead());
    request.write('\r\n--$boundary--\r\n');
    final response = await request.close();
    final data = await _decodeObject(response);
    return CoffreDocument.fromJson(data);
  }

  Future<Uint8List> telechargerDocument(int documentId) async {
    final request = await _client.getUrl(
      Uri.parse('$baseUrl/documents/$documentId/download'),
    );
    _addAuth(request);
    final response = await request.close();
    if (response.statusCode >= 400) {
      throw HttpException('Erreur ${response.statusCode}');
    }
    final chunks = <int>[];
    await for (final chunk in response) {
      chunks.addAll(chunk);
    }
    return Uint8List.fromList(chunks);
  }

  Future<void> associerDocument({
    required int demandeId,
    required int documentId,
  }) async {
    await _post(
      Uri.parse(
        '$baseUrl/requests/$demandeId/documents',
      ).replace(queryParameters: {'document_id': '$documentId'}),
      {},
    );
  }

  Future<Map<String, dynamic>> getCompletion(int demandeId) {
    return _getObject(Uri.parse('$baseUrl/requests/$demandeId/completion'));
  }

  Future<Map<String, dynamic>> soumettreDemande(int demandeId) {
    return _post(Uri.parse('$baseUrl/requests/$demandeId/submit'), {});
  }

  Future<Map<String, dynamic>> choisirRetraitLivraison({
    required int demandeId,
    required String mode,
    String? adresseLivraison,
  }) {
    return _put(Uri.parse('$baseUrl/requests/$demandeId/delivery'), {
      'mode': mode,
      if (adresseLivraison != null) 'adresse_livraison': adresseLivraison,
    });
  }

  Future<Uint8List> telechargerRecepisse(int demandeId) async {
    final request = await _client.getUrl(
      Uri.parse('$baseUrl/requests/$demandeId/pdf'),
    );
    _addAuth(request);
    final response = await request.close();
    if (response.statusCode >= 400) {
      throw HttpException('Erreur ${response.statusCode}');
    }
    final chunks = <int>[];
    await for (final chunk in response) {
      chunks.addAll(chunk);
    }
    return Uint8List.fromList(chunks);
  }

  Future<void> supprimerDocument(int documentId) async {
    final request = await _client.deleteUrl(
      Uri.parse('$baseUrl/documents/$documentId'),
    );
    _addAuth(request);
    final response = await request.close();
    if (response.statusCode >= 400) {
      throw HttpException('Erreur ${response.statusCode}');
    }
  }

  Future<List<NotificationCitoyen>> getNotifications() async {
    final data = await _getList(Uri.parse('$baseUrl/notifications'));
    return data.map((item) => NotificationCitoyen.fromJson(item)).toList();
  }

  Future<List<SuggestionCitoyen>> getSuggestions() async {
    final data = await _getList(Uri.parse('$baseUrl/suggestions'));
    return data.map((item) => SuggestionCitoyen.fromJson(item)).toList();
  }

  Future<List<SuggestionCitoyen>> getFrequentSuggestions() async {
    final data = await _getList(Uri.parse('$baseUrl/suggestions/frequent'));
    return data.map((item) => SuggestionCitoyen.fromJson(item)).toList();
  }

  Future<List<SuggestionCitoyen>> getCitySuggestions() async {
    final data = await _getList(Uri.parse('$baseUrl/suggestions/by-city'));
    return data.map((item) => SuggestionCitoyen.fromJson(item)).toList();
  }

  Future<List<SuggestionCitoyen>> refreshSuggestions() async {
    final data = await _post(Uri.parse('$baseUrl/suggestions/refresh'), {});
    final items = data['suggestions'] is List ? data['suggestions'] : data['items'];
    if (items is List) {
      return List<Map<String, dynamic>>.from(
        items,
      ).map((item) => SuggestionCitoyen.fromJson(item)).toList();
    }
    final refreshed = await getSuggestions();
    return refreshed;
  }

  Future<void> marquerNotificationLue(int notificationId) async {
    await _put(Uri.parse('$baseUrl/notifications/$notificationId/read'), {});
  }

  Future<void> marquerToutesNotificationsLues() async {
    await _put(Uri.parse('$baseUrl/notifications/read-all'), {});
  }

  Future<NotificationCitoyen> creerNotificationTest({
    String titre = 'Notification de test',
    String message = 'Votre systeme de notifications IDARATI fonctionne.',
  }) async {
    final data = await _post(Uri.parse('$baseUrl/notifications/test'), {
      'titre': titre,
      'message': message,
    });
    return NotificationCitoyen.fromJson(data);
  }

  Future<void> enregistrerDeviceToken({
    required String token,
    String platform = 'android',
  }) async {
    await _post(Uri.parse('$baseUrl/notifications/device-token'), {
      'token': token,
      'platform': platform,
    });
  }

  Future<void> mettreAJourChecklist(
    int demandeId,
    int itemId,
    bool checked,
  ) async {
    await _put(Uri.parse('$baseUrl/requests/$demandeId/checklist/$itemId'), {
      'checked': checked,
    });
  }

  Future<List<Map<String, dynamic>>> _getList(Uri uri) async {
    final request = await _client.getUrl(uri);
    _addAuth(request);
    final response = await request.close();
    final decoded = await _decode(response);
    if (decoded is! List) {
      throw const FormatException('Reponse API inattendue');
    }
    return List<Map<String, dynamic>>.from(decoded);
  }

  Future<Map<String, dynamic>> _post(Uri uri, Map<String, dynamic> body) async {
    final request = await _client.postUrl(uri);
    request.headers.contentType = ContentType.json;
    _addAuth(request);
    request.write(jsonEncode(body));
    final response = await request.close();
    return _decodeObject(response);
  }

  Future<Map<String, dynamic>> _getObject(Uri uri) async {
    final request = await _client.getUrl(uri);
    _addAuth(request);
    final response = await request.close();
    return _decodeObject(response);
  }

  Future<Map<String, dynamic>> _put(Uri uri, Map<String, dynamic> body) async {
    final request = await _client.putUrl(uri);
    request.headers.contentType = ContentType.json;
    _addAuth(request);
    request.write(jsonEncode(body));
    final response = await request.close();
    return _decodeObject(response);
  }

  Future<Map<String, dynamic>> _decodeObject(
    HttpClientResponse response,
  ) async {
    final decoded = await _decode(response);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Reponse API inattendue');
    }
    return decoded;
  }

  Future<dynamic> _decode(HttpClientResponse response) async {
    final body = await utf8.decoder.bind(response).join();
    if (response.statusCode >= 400) {
      throw HttpException(
        body.isEmpty ? 'Erreur ${response.statusCode}' : body,
      );
    }
    return body.isEmpty ? null : jsonDecode(body);
  }

  void _addAuth(HttpClientRequest request) {
    final token = AuthSession.token;
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
  }

  String _contentTypeFor(String extension) {
    switch (extension) {
      case 'pdf':
        return 'application/pdf';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return 'application/octet-stream';
    }
  }
}
