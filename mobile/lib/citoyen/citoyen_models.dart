class Demarche {
  final int id;
  final String nom;
  final String categorie;
  final String description;
  final List<String> documentsRequis;
  final List<DemarcheStep> etapes;
  final String frais;
  final String administration;
  final String delai;

  const Demarche({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.description,
    required this.documentsRequis,
    required this.etapes,
    required this.frais,
    required this.administration,
    required this.delai,
  });

  factory Demarche.fromJson(Map<String, dynamic> json) {
    return Demarche(
      id: json['id'] as int,
      nom: json['nom'] as String,
      categorie: json['categorie'] as String? ?? '',
      description: json['description'] as String? ?? '',
      documentsRequis: List<String>.from(json['documents_requis'] ?? []),
      etapes: (json['etapes'] as List? ?? [])
          .map((item) => DemarcheStep.fromJson(item))
          .toList(),
      frais: json['frais'] as String? ?? '',
      administration: json['administration'] as String? ?? '',
      delai: json['delai'] as String? ?? '',
    );
  }
}

class DemarcheStep {
  final int ordre;
  final String titre;
  final String description;

  const DemarcheStep({
    required this.ordre,
    required this.titre,
    required this.description,
  });

  factory DemarcheStep.fromJson(dynamic json) {
    if (json is String) {
      return DemarcheStep(ordre: 0, titre: json, description: json);
    }
    final data = Map<String, dynamic>.from(json as Map);
    return DemarcheStep(
      ordre: data['ordre'] as int? ?? 0,
      titre: data['titre'] as String? ?? '',
      description: data['description'] as String? ?? '',
    );
  }
}

class CentreAdministratif {
  final int id;
  final String nom;
  final String ville;
  final String typeDemarche;
  final String adresse;
  final double distanceKm;
  final double? latitude;
  final double? longitude;
  final String horaires;
  final List<String> demarchesSupportees;
  final String? telephone;

  const CentreAdministratif({
    required this.id,
    required this.nom,
    required this.ville,
    required this.typeDemarche,
    required this.adresse,
    required this.distanceKm,
    this.latitude,
    this.longitude,
    this.horaires = '',
    this.demarchesSupportees = const [],
    this.telephone,
  });

  factory CentreAdministratif.fromJson(Map<String, dynamic> json) {
    return CentreAdministratif(
      id: json['id'] as int,
      nom: json['nom'] as String,
      ville: json['ville'] as String? ?? '',
      typeDemarche: json['type_demarche'] as String? ?? '',
      adresse: json['adresse'] as String? ?? '',
      distanceKm: (json['distance_km'] as num? ?? 0).toDouble(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      horaires: (json['horaires'] ?? json['opening_hours']) as String? ?? '',
      demarchesSupportees: List<String>.from(
        json['demarches_supportees'] ?? json['supported_procedures'] ?? [],
      ),
      telephone: (json['telephone'] ?? json['phone']) as String?,
    );
  }
}

class CreneauRdv {
  final String date;
  final String heure;
  final bool disponible;

  const CreneauRdv({
    required this.date,
    required this.heure,
    required this.disponible,
  });

  factory CreneauRdv.fromJson(Map<String, dynamic> json) {
    return CreneauRdv(
      date: json['date'] as String? ?? '',
      heure: json['heure'] as String? ?? '',
      disponible: json['disponible'] as bool? ?? false,
    );
  }
}

class RendezVousCitoyen {
  final int id;
  final int? demandeId;
  final int? demarcheId;
  final String? numeroDossier;
  final String procedure;
  final String date;
  final String heure;
  final String statut;
  final CentreAdministratif? centre;
  final List<String> documents;

  const RendezVousCitoyen({
    required this.id,
    this.demandeId,
    this.demarcheId,
    this.numeroDossier,
    required this.procedure,
    required this.date,
    required this.heure,
    required this.statut,
    this.centre,
    this.documents = const [],
  });

  factory RendezVousCitoyen.fromJson(Map<String, dynamic> json) {
    final centerData = json['centre'];
    return RendezVousCitoyen(
      id: json['id'] as int,
      demandeId: json['demande_id'] as int?,
      demarcheId: json['demarche_id'] as int?,
      numeroDossier: json['numero_dossier'] as String?,
      procedure: json['procedure'] as String? ?? '',
      date: json['date'] as String? ?? '',
      heure: json['heure'] as String? ?? '',
      statut: json['statut'] as String? ?? '',
      centre: centerData is Map<String, dynamic>
          ? CentreAdministratif.fromJson(centerData)
          : null,
      documents: List<String>.from(json['documents_a_apporter'] ?? []),
    );
  }
}

class CoffreDocument {
  final int id;
  final String nom;
  final String type;
  final String? url;
  final int? taille;
  final String? categorie;

  const CoffreDocument({
    required this.id,
    required this.nom,
    required this.type,
    this.url,
    this.taille,
    this.categorie,
  });

  factory CoffreDocument.fromJson(Map<String, dynamic> json) {
    return CoffreDocument(
      id: json['id'] as int,
      nom: json['nom'] as String,
      type: json['type'] as String? ?? 'PDF',
      url: json['url'] as String?,
      taille: json['taille'] as int?,
      categorie: json['categorie'] as String?,
    );
  }
}

class DemandeCitoyen {
  final int id;
  final String numeroDossier;
  final int demarcheId;
  final String statut;
  final List<Map<String, dynamic>> historique;
  final List<Map<String, dynamic>> checklist;
  final List<Map<String, dynamic>> documents;
  final Map<String, dynamic> completion;
  final String? retraitMode;
  final String? adresseLivraison;
  final String? statutLivraison;

  const DemandeCitoyen({
    required this.id,
    required this.numeroDossier,
    required this.demarcheId,
    required this.statut,
    required this.historique,
    this.checklist = const [],
    this.documents = const [],
    this.completion = const {},
    this.retraitMode,
    this.adresseLivraison,
    this.statutLivraison,
  });

  factory DemandeCitoyen.fromJson(Map<String, dynamic> json) {
    return DemandeCitoyen(
      id: json['id'] as int,
      numeroDossier: json['numero_dossier'] as String? ?? '',
      demarcheId: json['demarche_id'] as int? ?? 0,
      statut: json['statut'] as String? ?? '',
      historique: List<Map<String, dynamic>>.from(json['historique'] ?? []),
      checklist: List<Map<String, dynamic>>.from(json['checklist'] ?? []),
      documents: List<Map<String, dynamic>>.from(json['documents'] ?? []),
      completion: Map<String, dynamic>.from(json['completion'] ?? {}),
      retraitMode: json['retrait_mode'] as String?,
      adresseLivraison: json['adresse_livraison'] as String?,
      statutLivraison: json['statut_livraison'] as String?,
    );
  }
}

class SuggestionCitoyen {
  final int id;
  final int? demarcheId;
  final String title;
  final String description;
  final String reason;
  final int priority;
  final String type;
  final bool isRead;
  final String icon;

  const SuggestionCitoyen({
    required this.id,
    this.demarcheId,
    required this.title,
    required this.description,
    required this.reason,
    required this.priority,
    required this.type,
    required this.isRead,
    required this.icon,
  });

  factory SuggestionCitoyen.fromJson(Map<String, dynamic> json) {
    return SuggestionCitoyen(
      id: json['id'] as int? ?? 0,
      demarcheId: (json['demarche_id'] ?? json['procedure_id']) as int?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      priority: json['priority'] as int? ?? 0,
      type: json['type'] as String? ?? 'procedure',
      isRead: json['is_read'] as bool? ?? false,
      icon: json['icon'] as String? ?? 'procedure',
    );
  }
}

class NotificationCitoyen {
  final int id;
  final String title;
  final String message;
  final String type;
  final String channel;
  final bool lu;
  final bool smsSent;
  final bool emailSent;
  final bool pushSent;
  final String? dateCreation;

  const NotificationCitoyen({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.channel,
    required this.lu,
    this.smsSent = false,
    this.emailSent = false,
    this.pushSent = false,
    this.dateCreation,
  });

  factory NotificationCitoyen.fromJson(Map<String, dynamic> json) {
    return NotificationCitoyen(
      id: json['id'] as int,
      title:
          (json['titre'] ?? json['title'] ?? json['type'] ?? 'Notification')
              as String,
      message: json['message'] as String,
      type: json['type'] as String? ?? 'INFO',
      channel: (json['canal'] ?? json['channel'] ?? 'in_app') as String,
      lu: (json['lu'] ?? json['is_read']) as bool? ?? false,
      smsSent: json['sms_sent'] as bool? ?? false,
      emailSent: json['email_sent'] as bool? ?? false,
      pushSent: json['push_sent'] as bool? ?? false,
      dateCreation: (json['date_creation'] ?? json['created_at']) as String?,
    );
  }
}
