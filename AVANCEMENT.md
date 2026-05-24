# Document d'avancement - Projet IDARATI

Date de mise a jour : 19 mai 2026

## 1. Resume executif

IDARATI est une application mobile de simplification des demarches administratives marocaines. Le projet contient actuellement :

- un mode citoyen classique pour les utilisateurs lettres ;
- un mode citoyen analphabete / guide vocal, avec interface visuelle simplifiee ;
- une authentification JWT ;
- un coffre numerique avec upload reel de documents ;
- un systeme de demandes administratives avec documents requis, completude et soumission ;
- un dashboard admin connecte au backend ;
- un systeme de notifications citoyen ;
- une logique de redirection apres connexion selon le mode d'interface utilisateur.

Les fonctionnalites IA reelles ne sont pas integrees pour le moment. Les parties vocales, reconnaissance automatique et assistant intelligent sont volontairement simulees afin de ne pas empieter sur la partie IA de l'equipe.

## 2. Etat global du projet

### Realise

- Authentification fonctionnelle avec JWT.
- Inscription multi-etapes simplifiee en 2 etapes.
- Telephone et CIN obligatoires a l'inscription.
- Confirmation du mot de passe cote mobile.
- Redirection dynamique apres login selon `mode_interface` / `niveau_alphabetisation`.
- Login par CIN avec formulaire, photo camera ou galerie, upload vers backend.
- Upload reel de documents vers le backend.
- Creation et suivi de demandes administratives.
- Association document utilisateur -> document requis.
- Calcul automatique de completude.
- Soumission uniquement si le dossier est complet.
- Dashboard admin reel pour consulter les demandes et changer leur statut.
- Creation automatique de notifications lors des changements de statut admin.
- Mode analphabete avec parcours visuel, documents, rendez-vous, suivi et notifications.

### En cours / a renforcer

- OCR CIN et reconnaissance automatique de document : simules pour l'instant.
- Synthese vocale / assistant IA Darija : interface simulee, integration IA a venir.
- Carte geographique avancee : version simplifiee basee sur les centres disponibles.
- Nettoyage potentiel des fichiers temporaires d'upload de test.

## 3. Frontend mobile

### 3.1 Authentification et redirection

Le frontend stocke la session JWT et les informations utilisateur dans `AuthSession`.

La redirection apres connexion est maintenant dynamique :

- utilisateur classique / lettre -> interface citoyen classique ;
- utilisateur analphabete -> mode guide vocal ;
- admin -> dashboard admin.

La logique ne force pas une page statique : elle lit le mode renvoye par le backend, notamment :

- `mode_interface`
- `niveau_alphabetisation`
- `redirect_to`

Fichiers principaux :

- `mobile/lib/auth/auth_session.dart`
- `mobile/lib/screens/login_screen.dart`
- `mobile/lib/main.dart`

### 3.2 Inscription

La page d'inscription a ete modifiee :

- le telephone est obligatoire ;
- le CIN est obligatoire ;
- les deux champs sont envoyes au backend ;
- un champ de confirmation du mot de passe a ete ajoute ;
- la validation bloque la soumission si les deux mots de passe ne correspondent pas ;
- la section langue preferee a ete supprimee ;
- l'ancienne etape 3 d'inscription a ete supprimee ;
- le flux passe directement de l'etape 2 vers la page de connexion apres creation du compte.

Fichiers principaux :

- `mobile/lib/screens/signup_step1_screen.dart`
- `mobile/lib/screens/signup_step2_screen.dart`
- `mobile/lib/main.dart`

### 3.3 Connexion par CIN

La page `login_cin_screen.dart` est devenue fonctionnelle :

- saisie CIN ;
- saisie date de naissance ;
- prise de photo avec camera ;
- import d'image depuis la galerie ;
- apercu de l'image choisie ;
- envoi multipart vers le backend ;
- reception du JWT si la verification reussit ;
- redirection selon le mode utilisateur.

La photo est reellement envoyee au backend. La reconnaissance OCR n'est pas encore integree et reste hors perimetre IA.

Fichiers principaux :

- `mobile/lib/screens/login_cin_screen.dart`
- `mobile/lib/auth/auth_api_client.dart`
- `mobile/pubspec.yaml`
- `mobile/android/app/src/main/AndroidManifest.xml`

### 3.4 Mode citoyen classique

Le mode classique a ete complete autour du coffre numerique et des demandes :

- upload reel d'un document ;
- choix entre lier a une demande existante ou creer une nouvelle demande ;
- recuperation des demandes modifiables ;
- liaison du document a une demande ;
- creation de demande depuis un document uploade ;
- affichage des documents requis ;
- affichage de la progression de completude ;
- bouton de soumission actif uniquement si le dossier est complet ;
- erreurs affichees si le document ne correspond pas au type requis ou si la demande n'est plus modifiable.

Fichiers principaux :

- `mobile/lib/citoyen/citoyen_classique_screen.dart`
- `mobile/lib/citoyen/api_client.dart`
- `mobile/lib/citoyen/citoyen_models.dart`

### 3.5 Mode citoyen analphabete / guide vocal

Une nouvelle partie mobile a ete developpee pour le mode guide vocal inspire du scenario Rokaya.

Fonctionnalites realisees :

- accueil avec grandes cartes visuelles :
  - CIN ;
  - permis de conduire ;
  - passeport ;
  - etat civil ;
- choix de demarche avec grandes options ;
- interface microphone simulee ;
- navigation etape par etape ;
- affichage dynamique des documents requis ;
- upload reel depuis camera ou galerie ;
- creation automatique d'une demande si necessaire ;
- liaison du document a la demande ;
- suivi visuel de la progression ;
- choix d'un centre administratif ;
- reservation de rendez-vous avec stockage backend ;
- notifications citoyen chargees depuis le backend ;
- bouton "ecouter" simule pour les notifications vocales ;
- profil simplifie avec nom, telephone, ville et mode.

Les fonctions liees a l'IA sont volontairement simulees :

- reconnaissance vocale ;
- assistant intelligent ;
- synthese vocale ;
- detection automatique du type de document par IA.

Fichiers principaux :

- `mobile/lib/analphabete/analphabete_home_screen.dart`
- `mobile/lib/analphabete/guided_flow_args.dart`
- `mobile/lib/analphabete/voice_guidance_screen.dart`
- `mobile/lib/analphabete/visual_documents_screen.dart`
- `mobile/lib/analphabete/simple_map_screen.dart`
- `mobile/lib/analphabete/visual_tracking_screen.dart`

### 3.6 Dashboard admin

Le dashboard admin est connecte au backend :

- recuperation des demandes soumises ;
- affichage du citoyen ;
- affichage du type de demarche ;
- affichage du statut ;
- affichage des documents fournis ;
- affichage de la completude ;
- modification du statut de la demande ;
- creation automatique de notification citoyen apres changement de statut.

Statuts admin disponibles dans l'interface :

- `EN_TRAITEMENT`
- `PRETE`
- `TERMINEE`
- `REFUSEE`

Fichier principal :

- `mobile/lib/screens/dashboard_screen.dart`

## 4. Backend

### 4.1 Authentification

Le backend gere :

- inscription ;
- connexion classique ;
- connexion par CIN ;
- generation de JWT ;
- endpoint utilisateur courant ;
- retour du mode utilisateur pour la redirection frontend.

Modifications importantes :

- `telephone` obligatoire ;
- `cin` obligatoire ;
- retour de `mode_interface` ;
- retour de `niveau_alphabetisation` ;
- retour de `redirect_to` ;
- endpoint login CIN avec upload de photo.

Endpoints principaux :

- `POST /auth/register`
- `POST /auth/login`
- `POST /auth/login-cin`
- `GET /auth/me`

### 4.2 Documents / coffre numerique

Le backend permet maintenant :

- upload reel de fichier ;
- stockage du fichier dans le dossier `uploads` ;
- sauvegarde des metadonnees en base ;
- controle de taille maximale ;
- controle de format ;
- detection de doublon selon la logique disponible ;
- liste des documents du citoyen ;
- detail d'un document ;
- telechargement / consultation ;
- suppression si autorisee.

Endpoints principaux :

- `POST /documents/upload`
- `GET /documents`
- `GET /documents/{document_id}`
- `GET /documents/{document_id}/download`
- `DELETE /documents/{document_id}`

### 4.3 Demandes administratives

Le backend gere les demandes de bout en bout :

- creation d'une demande ;
- recuperation des demandes citoyen ;
- detail d'une demande ;
- recuperation des documents requis ;
- association document utilisateur -> demande ;
- retrait d'un document lie ;
- calcul de completude ;
- soumission si tous les documents requis sont fournis.

La completude est calculee automatiquement :

- chaque type de demarche possede des documents requis ;
- chaque document requis doit avoir un document utilisateur associe ;
- si un document manque, la demande reste non complete ;
- si tous les documents sont fournis, la demande peut etre soumise ;
- apres soumission, elle devient visible cote admin.

Endpoints principaux :

- `POST /requests`
- `GET /requests`
- `GET /requests/{request_id}`
- `GET /requests/{request_id}/required-documents`
- `POST /requests/{request_id}/documents`
- `DELETE /requests/{request_id}/documents/{document_id}`
- `GET /requests/{request_id}/completion`
- `POST /requests/{request_id}/submit`

### 4.4 Admin

Un router admin a ete ajoute.

Fonctionnalites :

- liste des demandes soumises ;
- detail d'une demande ;
- liste des documents lies a une demande ;
- changement du statut ;
- creation de notification automatique au citoyen.

Endpoints principaux :

- `GET /admin/requests`
- `GET /admin/requests/{request_id}`
- `GET /admin/requests/{request_id}/documents`
- `PUT /admin/requests/{request_id}/status`

L'acces admin est limite aux roles :

- `ADMIN_METIER`
- `ADMIN_GLOBAL`

### 4.5 Notifications

Le backend expose les notifications citoyen :

- liste des notifications ;
- marquage comme lue ;
- creation automatique lors d'un changement de statut admin.

Endpoints principaux :

- `GET /notifications`
- `PUT /notifications/{notification_id}/read`

### 4.6 Centres et rendez-vous

Les ecrans du mode analphabete utilisent les donnees backend pour :

- afficher des centres administratifs ;
- recuperer des creneaux ;
- creer un rendez-vous ;
- relier le rendez-vous a une demande.

Endpoints utilises :

- endpoints centres existants du backend classique ;
- endpoints rendez-vous existants ;
- endpoints demandes existants.

## 5. Base de donnees

### 5.1 Utilisateurs

La table utilisateurs contient maintenant les donnees necessaires au flux actuel :

- nom ;
- email ;
- telephone ;
- CIN ;
- role ;
- mode d'interface ;
- niveau d'alphabetisation ;
- dates de creation / mise a jour.

Le telephone et le CIN sont traites comme champs obligatoires a l'inscription.

### 5.2 Documents

Les documents uploades sont stockes avec :

- identifiant ;
- utilisateur proprietaire ;
- nom ;
- type / categorie ;
- chemin fichier ;
- taille ;
- type MIME ;
- date d'upload.

### 5.3 Demandes et documents requis

Les demandes administratives sont reliees aux documents utilisateur via une table d'association.

La relation contient maintenant aussi l'identifiant du document requis correspondant, ce qui permet de savoir precisement quel document obligatoire a ete fourni.

Migration ajoutee :

- `backend/migrations/versions/20260519_request_document_required_type.py`

### 5.4 Notifications

Les notifications sont stockees en base et rattachees au citoyen.

Elles sont creees automatiquement lorsque l'admin change le statut d'une demande.

## 6. Verifications effectuees

### Backend

Verifications deja faites :

- compilation Python ciblee des fichiers modifies ;
- demarrage backend avec Uvicorn ;
- endpoint `/health` OK ;
- inscription / login classique testes ;
- login CIN teste avec upload multipart ;
- creation de demande testee ;
- upload document teste ;
- completude demande testee ;
- liste admin testee ;
- redirection utilisateur analphabete testee via la reponse login.

### Frontend

Verifications deja faites :

- `flutter pub get` OK ;
- analyse Dart ciblee sur les fichiers modifies ;
- build Android debug OK avec Gradle ;
- resolution du conflit Android Gradle Plugin / `image_picker_android` via override compatible ;
- diagnostic des erreurs ADB / emulator.

## 7. Problemes connus

### Flutter clean sous OneDrive

Sur Windows, `flutter clean` peut echouer a supprimer :

- `.dart_tool`
- `ios/Flutter/ephemeral`
- `linux/flutter/ephemeral`
- `macos/Flutter/ephemeral`
- `windows/flutter/ephemeral`

Cause probable :

- fichiers verrouilles par OneDrive ;
- processus Flutter/Dart/Gradle encore actif ;
- dossier synchronise dans OneDrive.

Ce probleme n'empeche pas toujours le build Android, mais il peut ralentir ou bloquer certains nettoyages.

### ADB / emulateur

Des erreurs comme `Broken pipe (32)` ou `device is still booting` peuvent apparaitre au moment de l'installation APK.

Cause probable :

- emulateur pas totalement demarre ;
- ADB bloque ;
- installation precedente interrompue.

Solution habituelle :

- fermer l'application ;
- redemarrer ADB ;
- redemarrer l'emulateur ;
- relancer `flutter run`.

### IA non integree

Les elements suivants sont simules :

- assistant vocal ;
- reconnaissance vocale ;
- synthese vocale ;
- OCR CIN ;
- reconnaissance automatique intelligente du type de document.

## 8. Commandes de lancement

### Backend

Depuis la racine du projet :

```powershell
cd "C:\Users\fatima zahra\OneDrive\Desktop\idarati\backend"
.\venv\Scripts\activate
pip install python-multipart
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

URL backend :

```text
http://127.0.0.1:8000
```

### Frontend Flutter

Dans un autre terminal :

```powershell
cd "C:\Users\fatima zahra\OneDrive\Desktop\idarati\mobile"
flutter pub get
flutter run
```

Pour Android emulator, l'application Flutter doit utiliser l'adresse backend compatible emulateur si necessaire :

```text
http://10.0.2.2:8000
```

## 9. Scenarios de test manuel recommandes

### Scenario 1 - Inscription classique

1. Ouvrir l'application.
2. Creer un compte.
3. Renseigner telephone et CIN.
4. Confirmer le mot de passe.
5. Finaliser l'inscription.
6. Verifier la redirection vers login.

### Scenario 2 - Connexion par CIN

1. Depuis la page login, choisir CIN.
2. Saisir CIN et date de naissance.
3. Prendre une photo ou importer une image.
4. Valider.
5. Verifier que la photo est envoyee au backend.
6. Verifier la redirection apres connexion.

### Scenario 3 - Coffre numerique et demande

1. Se connecter comme citoyen.
2. Uploader un document.
3. Creer une nouvelle demande ou lier a une demande existante.
4. Verifier la checklist des documents requis.
5. Ajouter les documents manquants.
6. Soumettre quand le dossier est complet.

### Scenario 4 - Dashboard admin

1. Se connecter comme admin.
2. Ouvrir le dashboard.
3. Consulter une demande soumise.
4. Voir les documents lies.
5. Changer le statut.
6. Verifier qu'une notification est creee pour le citoyen.

### Scenario 5 - Mode analphabete

1. Se connecter avec un utilisateur `mode_interface = analphabete`.
2. Verifier la redirection vers l'accueil guide.
3. Choisir une demarche avec les grandes cartes.
4. Passer par l'ecran vocal simule.
5. Ajouter un document via camera ou galerie.
6. Choisir une agence.
7. Reserver un rendez-vous.
8. Consulter le suivi visuel.
9. Consulter les notifications.

## 10. Fichiers importants modifies ou ajoutes

### Backend

- `backend/app/main.py`
- `backend/app/routers/classique_api.py`
- `backend/app/models/request_document.py`
- `backend/app/services/classique_db.py`
- `backend/migrations/versions/20260519_request_document_required_type.py`

### Mobile

- `mobile/lib/main.dart`
- `mobile/lib/auth/auth_session.dart`
- `mobile/lib/auth/auth_api_client.dart`
- `mobile/lib/screens/login_screen.dart`
- `mobile/lib/screens/login_cin_screen.dart`
- `mobile/lib/screens/signup_step1_screen.dart`
- `mobile/lib/screens/signup_step2_screen.dart`
- `mobile/lib/screens/dashboard_screen.dart`
- `mobile/lib/citoyen/api_client.dart`
- `mobile/lib/citoyen/citoyen_classique_screen.dart`
- `mobile/lib/citoyen/citoyen_models.dart`
- `mobile/lib/analphabete/analphabete_home_screen.dart`
- `mobile/lib/analphabete/guided_flow_args.dart`
- `mobile/lib/analphabete/voice_guidance_screen.dart`
- `mobile/lib/analphabete/visual_documents_screen.dart`
- `mobile/lib/analphabete/simple_map_screen.dart`
- `mobile/lib/analphabete/visual_tracking_screen.dart`
- `mobile/pubspec.yaml`
- `mobile/android/app/src/main/AndroidManifest.xml`

## 11. Conclusion

Le projet dispose maintenant d'une base fonctionnelle avancee :

- authentification et redirection par profil ;
- inscription complete ;
- coffre numerique ;
- demandes administratives ;
- completude automatique ;
- dashboard admin ;
- notifications ;
- mode citoyen analphabete connecte au backend pour les parties non IA.

La prochaine grande etape consiste a stabiliser les tests utilisateurs, finaliser les details UX, nettoyer les donnees de test, puis integrer progressivement les modules IA lorsque l'equipe responsable sera prete.
