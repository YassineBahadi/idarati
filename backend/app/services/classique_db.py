from sqlalchemy import text
from sqlalchemy.orm import Session

from app.database import Base, engine
from app.models.administrative_center import AdministrativeCenter
from app.models.demarche import Demarche
from app.models.etape import Etape
from app.models.required_document import RequiredDocument
from app.models.request_document import RequestDocument
from app.models.service import Service


def init_classique_schema() -> None:
    Base.metadata.create_all(bind=engine)
    statements = [
        "ALTER TABLE users ADD COLUMN IF NOT EXISTS adresse TEXT",
        "ALTER TABLE users ADD COLUMN IF NOT EXISTS ville VARCHAR(100)",
        "UPDATE users SET telephone = CONCAT('UNKNOWN-', id) WHERE telephone IS NULL OR BTRIM(telephone) = ''",
        "ALTER TABLE users ALTER COLUMN telephone SET NOT NULL",
        "ALTER TABLE demarches ADD COLUMN IF NOT EXISTS frais VARCHAR(100)",
        "ALTER TABLE demarches ADD COLUMN IF NOT EXISTS administration VARCHAR(150)",
        "ALTER TABLE demandes ADD COLUMN IF NOT EXISTS numero_dossier VARCHAR(30)",
        "ALTER TABLE demandes ADD COLUMN IF NOT EXISTS centre_id INTEGER",
        "ALTER TABLE rendez_vous ADD COLUMN IF NOT EXISTS demande_id INTEGER",
        "ALTER TABLE rendez_vous ADD COLUMN IF NOT EXISTS demarche_id INTEGER",
        "ALTER TABLE rendez_vous ADD COLUMN IF NOT EXISTS centre_id INTEGER",
        "ALTER TABLE notifications ADD COLUMN IF NOT EXISTS lu BOOLEAN DEFAULT FALSE NOT NULL",
        "ALTER TABLE notifications ADD COLUMN IF NOT EXISTS sms_sent BOOLEAN DEFAULT FALSE NOT NULL",
        "ALTER TABLE notifications ADD COLUMN IF NOT EXISTS email_sent BOOLEAN DEFAULT FALSE NOT NULL",
        "ALTER TABLE coffre_fort_documents ADD COLUMN IF NOT EXISTS taille INTEGER",
        "ALTER TABLE coffre_fort_documents ADD COLUMN IF NOT EXISTS categorie VARCHAR(80)",
        "ALTER TABLE request_documents ADD COLUMN IF NOT EXISTS required_document_id INTEGER",
        "ALTER TABLE demandes ADD COLUMN IF NOT EXISTS retrait_mode VARCHAR(30)",
        "ALTER TABLE demandes ADD COLUMN IF NOT EXISTS adresse_livraison TEXT",
        "ALTER TABLE demandes ADD COLUMN IF NOT EXISTS statut_livraison VARCHAR(50)",
    ]
    with engine.begin() as connection:
        for status in ["CREEE", "DOCUMENTS_EN_ATTENTE", "RDV_CONFIRME", "EN_TRAITEMENT", "PRETE", "TERMINEE"]:
            connection.execute(
                text(f"ALTER TYPE statutdemande ADD VALUE IF NOT EXISTS '{status}'")
            )
        for statement in statements:
            connection.execute(text(statement))
        connection.execute(
            text(
                """
                DO $$
                BEGIN
                    IF NOT EXISTS (
                        SELECT 1 FROM pg_constraint
                        WHERE conname = 'fk_request_documents_required_document'
                    ) THEN
                        ALTER TABLE request_documents
                        ADD CONSTRAINT fk_request_documents_required_document
                        FOREIGN KEY (required_document_id)
                        REFERENCES required_documents(id) ON DELETE SET NULL;
                    END IF;
                END $$;
                """
            )
        )


def seed_classique_data(db: Session) -> None:
    service_by_name: dict[str, Service] = {}
    for name, ville, adresse in [
        ("DGSN", "Casablanca", "Prefecture Casa-Centre"),
        ("NARSA", "Casablanca", "Centre NARSA Ain Sebaa"),
        ("Province", "Casablanca", "Annexe administrative Maarif"),
        ("Etat civil", "Casablanca", "Bureau d'etat civil Casa"),
    ]:
        service = db.query(Service).filter(Service.nom == name).first()
        if service is None:
            service = Service(nom=name, ville=ville, adresse=adresse)
            db.add(service)
            db.flush()
        service_by_name[name] = service

    procedure_definitions = [
    {
        "nom": "Carte Nationale d'Identite Electronique - Premiere demande",
        "type": "CIN",
        "description": (
            "Premiere demande de Carte Nationale d'Identite Electronique pour "
            "obtenir une piece d'identite officielle."
        ),
        "frais": "75 DH environ",
        "administration": "Direction Generale de la Surete Nationale",
        "delai": 14,
        "service": "DGSN",
        "documents": [
            "Extrait d'acte de naissance ou copie du livret de famille",
            "Certificat de residence",
            "Deux photos d'identite recentes",
            "Recu de paiement des droits de timbre",
        ],
        "steps": [
            (
                "Preparer les justificatifs",
                "Rassemblez l'acte de naissance, le certificat de residence, les photos et le recu.",
            ),
            (
                "Choisir le centre",
                "Selectionnez un centre CIN compatible dans votre ville.",
            ),
            (
                "Deposer le dossier",
                "Presentez-vous au rendez-vous avec les documents originaux.",
            ),
        ],
    }
    ,
    {
        "nom": "Carte Nationale d'Identite Electronique - Renouvellement",
        "type": "CIN",
        "description": "Renouvellement de la CIN expiree, abimee ou avec changement d'informations.",
        "frais": "75 DH environ",
        "administration": "Direction Generale de la Surete Nationale",
        "delai": 14,
        "service": "DGSN",
        "documents": [
            "Ancienne CIN",
            "Deux photos d'identite recentes",
            "Justificatif de domicile si l'adresse a change",
            "Recu de paiement des droits de timbre",
        ],
        "steps": [
            ("Verifier l'ancienne CIN", "Controlez la validite et les informations a mettre a jour."),
            ("Preparer les documents", "Rassemblez les photos, justificatifs et le recu de paiement."),
            ("Prendre rendez-vous", "Choisissez un centre DGSN et un creneau disponible."),
            ("Suivre la demande", "Consultez l'avancement depuis l'application."),
        ],
    },
    {
        "nom": "Carte Nationale d'Identite Electronique - Duplicata",
        "type": "CIN",
        "description": "Remplacement de la CIN en cas de perte, vol ou deterioration.",
        "frais": "75 DH environ",
        "administration": "Direction Generale de la Surete Nationale",
        "delai": 14,
        "service": "DGSN",
        "documents": [
            "Declaration de perte ou de vol",
            "Deux photos d'identite recentes",
            "Certificat de residence",
            "Recu de paiement des droits de timbre",
        ],
        "steps": [
            ("Declarer la perte ou le vol", "Obtenez la declaration necessaire avant le depot."),
            ("Preparer le dossier", "Joignez photos, residence et paiement."),
            ("Deposer la demande", "Presentez-vous au centre choisi."),
        ],
    },
    {
        "nom": "Permis de conduire - Premiere demande",
        "type": "Permis",
        "description": "Depot d'une premiere demande de permis de conduire apres formation et examens.",
        "frais": "Variable selon la categorie",
        "administration": "Agence Nationale de la Securite Routiere",
        "delai": 30,
        "service": "NARSA",
        "documents": [
            "CNIE valide",
            "Certificat medical",
            "Photos d'identite conformes",
            "Attestation de reussite ou dossier auto-ecole",
        ],
        "steps": [
            ("Verifier les conditions", "Confirmez la categorie et les pieces exigees."),
            ("Preparer le dossier", "Rassemblez les documents et justificatifs."),
            ("Prendre rendez-vous", "Choisissez un centre NARSA compatible."),
            ("Deposer le dossier", "Deposez les originaux au rendez-vous."),
        ],
    },
    {
        "nom": "Permis de conduire - Renouvellement",
        "type": "Permis",
        "description": (
            "Renouvelez votre permis de conduire expire avec un rendez-vous "
            "dans un centre NARSA et un suivi de dossier."
        ),
        "frais": "Timbre fiscal de 200 DH",
        "administration": "Agence Nationale de la Securite Routiere",
        "delai": 21,
        "service": "NARSA",
        "documents": [
            "Permis expire",
            "Photos d'identite conformes",
            "Certificat medical de moins de trois mois",
            "Residence fiscale ou justificatif demande",
            "Timbre fiscal de 200 DH",
        ],
        "steps": [
            ("Choisir Renouvellement", "Selectionnez le service Permis de conduire puis l'option Renouvellement."),
            ("Preparer les documents", "Controlez les photos, le certificat medical et le timbre fiscal."),
            ("Choisir un centre NARSA", "Filtrez les centres compatibles a Casablanca et choisissez le plus proche."),
            ("Prendre rendez-vous", "Selectionnez un creneau disponible et confirmez la demande."),
            ("Suivre la demande", "Recevez les notifications jusqu'a la disponibilite du permis."),
            ("Retrait ou livraison", "Choisissez le retrait en agence ou la livraison a domicile."),
        ],
    },
    {
        "nom": "Permis de conduire - Duplicata",
        "type": "Permis",
        "description": "Demande d'un duplicata de permis en cas de perte, vol ou deterioration.",
        "frais": "Timbre fiscal selon la procedure NARSA",
        "administration": "Agence Nationale de la Securite Routiere",
        "delai": 21,
        "service": "NARSA",
        "documents": [
            "CNIE valide",
            "Declaration de perte ou de vol",
            "Photos d'identite conformes",
            "Justificatif de paiement",
        ],
        "steps": [
            ("Declarer l'incident", "Obtenez la declaration de perte ou de vol."),
            ("Preparer le dossier", "Ajoutez les photos, la CNIE et le paiement."),
            ("Reserver un rendez-vous", "Choisissez un centre NARSA."),
        ],
    },
    {
        "nom": "Passeport biometrique - Premiere demande",
        "type": "Passeport",
        "description": "Nouvelle demande de passeport biometrique.",
        "frais": "500 DH environ",
        "administration": "Province ou prefecture",
        "delai": 15,
        "service": "Province",
        "documents": ["CNIE valide", "Photos d'identite", "Recu de paiement", "Formulaire de demande"],
        "steps": [
            ("Remplir la demande", "Preparez le formulaire et les justificatifs."),
            ("Prendre rendez-vous", "Choisissez la province ou prefecture."),
            ("Depot et biometrie", "Presentez-vous pour le depot."),
            ("Retrait", "Suivez la disponibilite du passeport."),
        ],
    },
    {
        "nom": "Passeport biometrique - Renouvellement",
        "type": "Passeport",
        "description": "Renouvellement d'un passeport expire ou proche de l'expiration.",
        "frais": "500 DH environ",
        "administration": "Province ou prefecture",
        "delai": 15,
        "service": "Province",
        "documents": ["CNIE valide", "Ancien passeport", "Photos d'identite", "Recu de paiement"],
        "steps": [
            ("Verifier l'ancien passeport", "Controlez la date d'expiration."),
            ("Preparer les justificatifs", "Rassemblez CNIE, photos et paiement."),
            ("Prendre rendez-vous", "Choisissez un centre compatible."),
        ],
    },
    {
        "nom": "Passeport biometrique - Duplicata",
        "type": "Passeport",
        "description": "Duplicata du passeport en cas de perte, vol ou deterioration.",
        "frais": "500 DH environ",
        "administration": "Province ou prefecture",
        "delai": 15,
        "service": "Province",
        "documents": ["Declaration de perte ou de vol", "CNIE valide", "Photos d'identite", "Recu de paiement"],
        "steps": [
            ("Declarer la perte ou le vol", "Obtenez la declaration officielle."),
            ("Preparer le dossier", "Joignez CNIE, photos et paiement."),
            ("Deposer la demande", "Presentez-vous au centre choisi."),
        ],
    },
    {
        "nom": "Etat civil - Acte de naissance",
        "type": "Etat civil",
        "description": "Obtenir un extrait ou une copie integrale d'acte de naissance.",
        "frais": "Gratuit en ligne ou 10 DH en agence",
        "administration": "Bureau d'etat civil",
        "delai": 2,
        "service": "Etat civil",
        "documents": ["CNIE du demandeur", "Informations de l'acte", "Commune de naissance"],
        "steps": [
            ("Identifier la commune", "Precisez la commune de naissance."),
            ("Saisir les informations", "Renseignez les donnees de l'acte."),
            ("Valider la demande", "Suivez le retrait ou le telechargement."),
        ],
    },
    {
        "nom": "Etat civil - Copie integrale",
        "type": "Etat civil",
        "description": "Demander une copie integrale d'acte d'etat civil.",
        "frais": "10 DH environ",
        "administration": "Bureau d'etat civil",
        "delai": 2,
        "service": "Etat civil",
        "documents": ["CNIE du demandeur", "Reference de l'acte", "Commune concernee"],
        "steps": [
            ("Preparer les references", "Rassemblez les informations de l'acte."),
            ("Choisir le bureau", "Selectionnez le bureau d'etat civil."),
            ("Recuperer le document", "Retirez la copie au guichet ou en ligne."),
        ],
    },
    ]

    for procedure_data in procedure_definitions:
        procedure = db.query(Demarche).filter(Demarche.nom == procedure_data["nom"]).first()
        if procedure is None:
            procedure = Demarche(nom=procedure_data["nom"])
            db.add(procedure)
            db.flush()
        procedure.type = procedure_data["type"]
        procedure.description = procedure_data["description"]
        procedure.frais = procedure_data["frais"]
        procedure.administration = procedure_data["administration"]
        procedure.delai_traitement = procedure_data["delai"]
        procedure.service_id = service_by_name[procedure_data["service"]].id
        db.query(RequiredDocument).filter(RequiredDocument.demarche_id == procedure.id).delete()
        db.query(Etape).filter(Etape.demarche_id == procedure.id).delete()
        for index, document in enumerate(procedure_data["documents"], start=1):
            db.add(RequiredDocument(demarche_id=procedure.id, nom=document, ordre=index))
        for index, step in enumerate(procedure_data["steps"], start=1):
            title, description = step
            db.add(Etape(demarche_id=procedure.id, ordre=index, titre=title, description=description))

    cin_centers = [
        (
            "Prefecture Casa-Centre",
            "Casablanca",
            "CIN",
            "Bd Zerktouni, Casablanca",
            33.5899,
            -7.6039,
            1.2,
        ),
        (
            "Annexe administrative Maarif CIN",
            "Casablanca",
            "CIN",
            "Rue Socrate, Maarif, Casablanca",
            33.5851,
            -7.6324,
            2.4,
        ),
        (
            "Centre administratif Ain Sebaa CIN",
            "Casablanca",
            "CIN",
            "Ain Sebaa, Casablanca",
            33.6084,
            -7.5266,
            5.8,
        ),
    ]
    for nom, ville, type_demarche, adresse, lat, lng, distance in cin_centers:
        exists = db.query(AdministrativeCenter).filter(AdministrativeCenter.nom == nom).first()
        if exists is None:
            db.add(
                AdministrativeCenter(
                    nom=nom,
                    ville=ville,
                    type_demarche=type_demarche,
                    adresse=adresse,
                    latitude=lat,
                    longitude=lng,
                    distance_km=distance,
                )
            )

    centers = [
        ("Centre NARSA Ain Sebaa", "Casablanca", "Permis", "Ain Sebaa, Casablanca", 33.6084, -7.5266, 5.8),
        ("Centre NARSA Casa-Anfa", "Casablanca", "Permis", "Boulevard Ghandi, Casablanca", 33.5747, -7.6402, 3.1),
        ("Annexe administrative Maarif", "Casablanca", "Passeport", "Maarif, Casablanca", 33.5851, -7.6324, 2.4),
        ("Bureau Etat Civil Casa", "Casablanca", "Etat civil", "Casa Centre, Casablanca", 33.5731, -7.5898, 1.8),
    ]
    for nom, ville, type_demarche, adresse, lat, lng, distance in centers:
        exists = db.query(AdministrativeCenter).filter(AdministrativeCenter.nom == nom).first()
        if exists is None:
            db.add(
                AdministrativeCenter(
                    nom=nom,
                    ville=ville,
                    type_demarche=type_demarche,
                    adresse=adresse,
                    latitude=lat,
                    longitude=lng,
                    distance_km=distance,
                )
            )
    db.commit()
