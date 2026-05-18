# Avancement du projet IDARATI

Date de mise a jour : 18 mai 2026

Ce fichier resume l'etat actuel du projet apres la consolidation du parcours citoyen lettre, c'est-a-dire le mode classique correspondant au scenario Karim.

## Objectif traite

Le travail recent a cible uniquement le parcours citoyen classique :

- backend FastAPI reel ;
- base de donnees SQLAlchemy ;
- parcours mobile `CitoyenClassiqueScreen` ;
- scenario Karim : renouvellement du permis de conduire ;
- suppression du routeur de demonstration du parcours final ;
- reduction de l'utilisation des anciens ecrans statiques dans la navigation principale.

Les parties IA et mode analphabete n'ont pas ete modifiees fonctionnellement.

## Fonctionnalites achevees

### Authentification

- Inscription utilisateur.
- Connexion avec email, telephone ou CIN.
- JWT Bearer token.
- Recuperation du profil connecte.
- Modification du profil.
- Logout cote mobile.
- Redirection selon le mode utilisateur :
  - `classique` vers `CitoyenClassiqueScreen` ;
  - `analphabete` vers le mode guide existant.

### Parcours citoyen classique

Le parcours principal utilise maintenant `CitoyenClassiqueScreen`.

Fonctionnalites disponibles :

- accueil personnalise ;
- recherche de demarches ;
- liste des services administratifs ;
- fiche detaillee d'une demarche ;
- documents requis ;
- etapes numerotees ;
- frais ;
- administration responsable ;
- creation de demande ;
- checklist documentaire ;
- suivi des demandes ;
- centres administratifs compatibles ;
- tri/filtre des centres par type de demarche ;
- choix d'un centre ;
- consultation des creneaux ;
- reservation de rendez-vous ;
- modification de rendez-vous ;
- annulation de rendez-vous ;
- recapitulatif de rendez-vous ;
- notifications ;
- coffre-fort numerique ;
- association d'un document du coffre a une demande ;
- generation d'un PDF de recepisse ;
- choix retrait en agence ou livraison a domicile.

### Demarches backend et donnees reelles

L'API principale `/procedures` n'est plus limitee a la CIN.

Les demarches seed ajoutees couvrent :

- CIN - premiere demande ;
- CIN - renouvellement ;
- CIN - duplicata ;
- Permis de conduire - premiere demande ;
- Permis de conduire - renouvellement ;
- Permis de conduire - duplicata ;
- Passeport biometrique - premiere demande ;
- Passeport biometrique - renouvellement ;
- Passeport biometrique - duplicata ;
- Etat civil - acte de naissance ;
- Etat civil - copie integrale.

Chaque demarche contient :

- nom ;
- categorie/type ;
- description ;
- documents requis ;
- etapes numerotees ;
- frais ;
- administration concernee ;
- delai de traitement ;
- centres compatibles via le type de demarche.

### Scenario Karim : renouvellement permis

Le scenario "Renouvellement permis de conduire" est implemente cote backend et visible dans le parcours classique.

La demarche contient :

- service : `Permis de conduire - Renouvellement` ;
- administration : Agence Nationale de la Securite Routiere ;
- frais : timbre fiscal de 200 DH ;
- delai : 21 jours ;
- documents requis :
  - permis expire ;
  - photos d'identite conformes ;
  - certificat medical de moins de trois mois ;
  - residence fiscale ou justificatif demande ;
  - timbre fiscal de 200 DH ;
- etapes :
  - choisir Renouvellement ;
  - preparer les documents ;
  - choisir un centre NARSA ;
  - prendre rendez-vous ;
  - suivre la demande ;
  - choisir retrait ou livraison.

### Centres administratifs

Les centres sont persistés en base.

Fonctionnalites disponibles :

- liste des centres ;
- centres proches ;
- filtre par ville ;
- filtre par type de demarche ;
- tri par distance approximative ;
- centres compatibles avec la demarche choisie.

Centres ajoutés/maintenus :

- centres CIN ;
- centres NARSA pour permis ;
- centre passeport ;
- bureau d'etat civil.

### Rendez-vous

Endpoints reels disponibles :

- consultation des creneaux ;
- creation de rendez-vous ;
- modification ;
- annulation ;
- verification des conflits de creneaux ;
- creation automatique d'une demande si necessaire ;
- creation de notifications.

Notifications liees :

- confirmation de rendez-vous ;
- modification ;
- annulation ;
- rappel de preparation des documents ;
- simulation de confirmation SMS/email dans le message backend.

### Demandes et suivi

Fonctionnalites disponibles :

- creation de demande ;
- generation automatique du numero de dossier ;
- historique de statut ;
- checklist documentaire creee depuis les documents requis ;
- mise a jour de checklist ;
- changement de statut ;
- statut `DOCUMENT_DISPONIBLE` mappe cote backend ;
- suivi dans l'ecran classique ;
- choix retrait/livraison.

### Retrait ou livraison

Ajoute pour le scenario Karim :

- choix `retrait` ou `livraison` ;
- formulaire adresse de livraison cote mobile ;
- sauvegarde en base ;
- statut de livraison ;
- notification de confirmation.

Champs ajoutes sur `demandes` :

- `retrait_mode` ;
- `adresse_livraison` ;
- `statut_livraison`.

### Coffre-fort numerique

Fonctionnalites disponibles :

- creation automatique du coffre si absent ;
- ajout de document metadata ;
- upload de fichier reel cote backend ;
- stockage du chemin fichier ;
- metadata persistées :
  - nom ;
  - type ;
  - taille ;
  - categorie ;
  - date d'ajout ;
  - utilisateur via coffre ;
- liste des documents ;
- telechargement/consultation via endpoint ;
- suppression backend ;
- association d'un document a une demande.

Table d'association ajoutee :

- `request_documents`.

### Generation PDF

Ajout d'un endpoint PDF :

- `GET /requests/{request_id}/pdf`

Le PDF contient :

- nom/prenom ;
- CIN ;
- numero de dossier ;
- service administratif ;
- demarche ;
- centre ;
- adresse du centre ;
- date/heure du rendez-vous si disponible ;
- documents a apporter.

### Navigation Flutter

Le parcours final classique est recentré sur `CitoyenClassiqueScreen`.

Les anciennes routes statiques suivantes ont ete retirees de `main.dart` :

- `MainAppScreen` ;
- `DashboardScreen` ;
- `ServiceDetailScreen`.

Les fichiers existent encore dans le projet, mais ils ne sont plus branches dans la navigation principale du parcours final.

## Endpoints principaux disponibles

### Auth

- `POST /auth/register`
- `POST /auth/login`
- `POST /auth/logout`
- `GET /auth/me`
- `PUT /users/me`

### Procedures

- `GET /procedures`
- `GET /procedures/search`
- `GET /procedures/{procedure_id}`
- `GET /procedures/{procedure_id}/documents`
- `GET /procedures/{procedure_id}/steps`

### Demandes

- `POST /requests`
- `GET /requests`
- `GET /requests/{request_id}`
- `GET /requests/{request_id}/history`
- `PUT /requests/{request_id}/status`
- `PUT /requests/{request_id}/checklist/{item_id}`
- `POST /requests/{request_id}/documents`
- `GET /requests/{request_id}/pdf`
- `PUT /requests/{request_id}/delivery`

### Rendez-vous

- `GET /appointments/slots`
- `GET /appointments`
- `POST /appointments`
- `PUT /appointments/{appointment_id}`
- `DELETE /appointments/{appointment_id}`

### Centres

- `GET /centers`
- `GET /centers/nearby`
- `GET /centers/by-city`

### Documents

- `POST /documents`
- `POST /documents/upload`
- `GET /documents`
- `GET /documents/{document_id}/download`
- `DELETE /documents/{document_id}`

### Notifications

- `GET /notifications`
- `PUT /notifications/{notification_id}/read`

## Fichiers crees

- `AVANCEMENT.md`
- `backend/app/models/request_document.py`
- `backend/migrations/versions/20260518_classique_karim_features.py`

## Fichiers modifies importants

Backend :

- `backend/app/main.py`
- `backend/app/routers/classique_api.py`
- `backend/app/services/classique_db.py`
- `backend/app/models/__init__.py`
- `backend/app/models/demande.py`
- `backend/app/models/coffre_fort.py`
- `backend/requirements.txt`

Mobile :

- `mobile/lib/main.dart`
- `mobile/lib/citoyen/api_client.dart`
- `mobile/lib/citoyen/citoyen_models.dart`
- `mobile/lib/citoyen/citoyen_classique_screen.dart`
- `mobile/lib/auth/auth_api_client.dart`
- `mobile/lib/theme/app_theme.dart`
- `mobile/lib/screens/home_screen.dart`
- `mobile/lib/screens/service_detail_screen.dart`

## Routeur de demonstration

Le routeur `backend/app/routers/citoyen_classique.py` existe encore dans les fichiers, mais il n'est plus inclus dans `backend/app/main.py`.

Donc le parcours final mobile ne doit plus l'utiliser.

## Verification effectuee

Tests backend effectues avec succes sur le port `8015` :

- `/health` retourne `ok` ;
- `/procedures` retourne 15 demarches ;
- `Permis de conduire - Renouvellement` est present ;
- les centres `Permis` a Casablanca sont retournes ;
- creation d'une demande permis ;
- checklist generee ;
- generation PDF ;
- sauvegarde livraison a domicile.

## Limites connues

- `flutter analyze` et `dart format` ont expire dans l'environnement local pendant les tests.
- Les anciens fichiers statiques existent encore dans `mobile/lib/screens`, mais ne sont plus relies au parcours final depuis `main.dart`.
- L'upload mobile utilise encore l'ajout metadata simple dans l'ecran courant ; l'endpoint backend accepte deja le vrai fichier binaire.
- L'envoi SMS/email est simule par notification backend, pas encore branche a un fournisseur externe.
- Les textes d'anciens ecrans non utilises peuvent encore contenir des problemes d'encodage.

## Commandes pour lancer le backend

```powershell
cd "C:\Users\fatima zahra\OneDrive\Desktop\idarati\backend"
..\venv\Scripts\python.exe -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8015
```

Verifier :

```powershell
Invoke-RestMethod http://127.0.0.1:8015/health
```

Documentation API :

```text
http://127.0.0.1:8015/docs
```

## Commandes pour lancer le mobile

```powershell
cd "C:\Users\fatima zahra\OneDrive\Desktop\idarati\mobile"
flutter pub get
flutter run
```

Le mobile pointe vers :

```text
http://10.0.2.2:8015
```

## Scenario de test manuel Karim

1. Lancer le backend sur le port `8015`.
2. Lancer l'application Flutter.
3. Creer un compte en mode classique ou se connecter avec un utilisateur classique.
4. Verifier la redirection vers `Mode classique`.
5. Voir les services principaux : CIN, Permis, Passeport, Etat civil.
6. Rechercher `Permis`.
7. Selectionner `Permis de conduire - Renouvellement`.
8. Verifier la fiche :
   - description ;
   - frais 200 DH ;
   - documents requis ;
   - etapes numerotees.
9. Cliquer sur creer une demande.
10. Aller dans Suivi.
11. Verifier le numero de dossier.
12. Cocher les documents de la checklist.
13. Aller dans RDV.
14. Choisir un centre NARSA a Casablanca.
15. Choisir un creneau disponible.
16. Reserver le rendez-vous.
17. Verifier la notification de confirmation.
18. Retourner dans Suivi.
19. Generer le PDF.
20. Aller dans Coffre.
21. Ajouter un document.
22. Associer le document a la demande.
23. Dans Suivi, passer le statut a document disponible.
24. Choisir retrait en agence ou livraison a domicile.
25. Verifier la notification de confirmation.

## Etat global

Le parcours citoyen lettre est maintenant beaucoup plus complet et connecte au backend reel :

- les demarches ne sont plus limitees a la CIN ;
- le scenario Karim est couvert ;
- les demandes, rendez-vous, notifications, PDF et livraison sont persistés ;
- le routeur demo n'est plus utilise ;
- le parcours final est centre sur l'ecran classique connecte.
