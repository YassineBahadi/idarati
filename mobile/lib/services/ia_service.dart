import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'dart:typed_data';
class IAService {
  static const String baseUrl = 'http://10.0.2.2:8015'; // Change selon ton IP


static Future<AudioResponse> sendAudioWithAudioReturn(
    File audioFile,
) async {

  final uri = Uri.parse(
    '$baseUrl/ia/voice?return_audio=true',
  );

  final request = http.MultipartRequest(
    'POST',
    uri,
  );

  request.files.add(
    await http.MultipartFile.fromPath(
      'audio',
      audioFile.path,
    ),
  );

  final streamedResponse = await request.send();

  final response = await http.Response.fromStream(
    streamedResponse,
  );

  if (response.statusCode == 200) {

    final contentType =
        response.headers['content-type'];

    if (contentType != null &&
        contentType.contains('audio/mpeg')) {

      return AudioResponse(
        audioBytes: response.bodyBytes,
        transcription: '',
        reponseTexte: '',
        confiance: 1,
      );
    }

    final data = jsonDecode(response.body);

    return AudioResponse(
      audioBytes: null,
      transcription: data['transcription'] ?? '',
      reponseTexte: data['reponse'] ?? '',
      confiance:
          (data['confiance'] ?? 0).toDouble(),
    );
  }

  throw Exception(
    'Erreur backend ${response.statusCode}',
  );
}

  
  /// Envoie une question texte au backend
  static Future<IAResponse> sendText(String question, {int? userId}) async {
    final uri = Uri.parse('$baseUrl/ia/chat');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'question': question,
        'user_id': userId,
      }),
    );
    
    if (response.statusCode == 200) {
      return IAResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erreur: ${response.statusCode}');
    }
  }
}

class AudioResponse {
  final Uint8List? audioBytes;
  final String transcription;
  final String reponseTexte;
  final double confiance;
  
  AudioResponse({
    this.audioBytes,
    required this.transcription,
    required this.reponseTexte,
    required this.confiance,
  });
}



class IAResponse {
  final String reponse;
  final List<String> documents;
  final List<String> etapes;
  final List<ChecklistItem> checklist;
  final List<EtapeDetail> etapesDetail;
  final int? demarcheId;
  final String? contexte;
  final double confiance;
  final String? transcription;
  
  IAResponse({
    required this.reponse,
    required this.documents,
    required this.etapes,
    required this.checklist,
    required this.etapesDetail,
    this.demarcheId,
    this.contexte,
    required this.confiance,
    this.transcription,
  });
  
  factory IAResponse.fromJson(Map<String, dynamic> json) {
    return IAResponse(
      reponse: json['reponse'] ?? '',
      documents: List<String>.from(json['documents'] ?? []),
      etapes: List<String>.from(json['etapes'] ?? []),
      checklist: (json['checklist'] as List?)
          ?.map((e) => ChecklistItem.fromJson(e))
          .toList() ?? [],
      etapesDetail: (json['etapes_detail'] as List?)
          ?.map((e) => EtapeDetail.fromJson(e))
          .toList() ?? [],
      demarcheId: json['demarche_id'],
      contexte: json['contexte'],
      confiance: (json['confiance'] ?? 0.0).toDouble(),
      transcription: json['transcription'],
    );
  }
}

class ChecklistItem {
  final int id;
  final String nom;
  final bool checked;
  final bool obligatoire;
  
  ChecklistItem({
    required this.id,
    required this.nom,
    required this.checked,
    required this.obligatoire,
  });
  
  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] ?? 0,
      nom: json['nom'] ?? '',
      checked: json['checked'] ?? false,
      obligatoire: json['obligatoire'] ?? true,
    );
  }
}

class EtapeDetail {
  final int ordre;
  final String titre;
  final String? description;
  
  EtapeDetail({
    required this.ordre,
    required this.titre,
    this.description,
  });
  
  factory EtapeDetail.fromJson(Map<String, dynamic> json) {
    return EtapeDetail(
      ordre: json['ordre'] ?? 0,
      titre: json['titre'] ?? '',
      description: json['description'],
    );
  }
}