# IDARATI

Plateforme nationale intelligente d'acces simplifie aux services publics.

IDARATI est une solution mobile et web qui aide les citoyens a effectuer des demarches administratives marocaines avec un parcours simple, un coffre numerique, un suivi des demandes et un mode guide vocal pense pour les personnes analphabetes.

## Objectif

Le projet vise a rendre les services administratifs plus accessibles en proposant :

- une application mobile citoyenne ;
- un mode classique pour les utilisateurs lecteurs ;
- un mode analphabete avec grandes cartes visuelles et parcours guide ;
- une authentification securisee avec JWT ;
- un coffre numerique pour televerser et associer des documents ;
- un suivi des demandes administratives ;
- un systeme de rendez-vous et de notifications ;
- un dashboard web pour l'administration.

## Architecture

```text
idarati/
├── backend/              API FastAPI, base de donnees, migrations Alembic
├── mobile/               Application Flutter
├── web/admin-dashboard/  Dashboard admin React + Vite
├── docker/               Fichiers lies a l'environnement Docker
├── logo/                 Ressources graphiques
└── AVANCEMENT.md         Detail de l'avancement fonctionnel
```

## Technologies

### Backend

- Python
- FastAPI
- SQLAlchemy
- PostgreSQL
- Alembic
- JWT
- Uvicorn

### Mobile

- Flutter
- Dart
- Material Design
- Upload de fichiers/images
- Camera et galerie via `image_picker`

### Web admin

- React
- Vite
- Tailwind CSS
- React Router
- Recharts
- Lucide React
- Axios

## Fonctionnalites principales

### Citoyen classique

- Inscription et connexion.
- Connexion par email ou CIN.
- Redirection selon le mode utilisateur.
- Consultation des demarches.
- Creation et suivi des demandes.
- Upload de documents dans le coffre numerique.
- Association des documents aux demandes.
- Verification de completude du dossier.
- Soumission de demande lorsque le dossier est complet.
- Notifications citoyennes.

### Mode analphabete / guide vocal

- Accueil avec grandes cartes visuelles.
- Parcours simplifie pour CIN, permis, passeport et etat civil.
- Interface microphone simulee.
- Navigation etape par etape.
- Upload depuis camera ou galerie.
- Suivi visuel de l'avancement.
- Selection d'un centre administratif.
- Reservation de rendez-vous.
- Notifications avec bouton d'ecoute simule.

### Administration

- Dashboard admin.
- Consultation des demandes citoyennes.
- Changement du statut des demandes.
- Creation automatique de notifications lors des changements de statut.
- Pages de gestion et statistiques cote interface web.

## Etat actuel

Fonctionnel :

- authentification JWT ;
- inscription avec telephone et CIN obligatoires ;
- redirection selon le mode d'interface ;
- coffre numerique ;
- demandes administratives ;
- documents requis et calcul de completude ;
- notifications ;
- rendez-vous ;
- dashboard admin ;
- mode analphabete avec interface visuelle simplifiee.

Simule ou a integrer plus tard :

- reconnaissance vocale reelle ;
- synthese vocale ;
- OCR CIN ;
- assistant IA Darija ;
- carte geographique avancee.

## Installation

### 1. Cloner le projet

```bash
git clone <url-du-repository>
cd idarati
```

### 2. Backend

Creer un environnement virtuel puis installer les dependances :

```bash
cd backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

Creer le fichier `.env` a partir de l'exemple :

```bash
copy .env.example .env
```

La configuration par defaut utilise PostgreSQL :

```env
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/idarati
```

Appliquer les migrations :

```bash
alembic upgrade head
```

Lancer l'API :

```bash
uvicorn app.main:app --host 127.0.0.1 --port 8015 --reload
```

Endpoints utiles :

- `GET http://127.0.0.1:8015/`
- `GET http://127.0.0.1:8015/health`
- `http://127.0.0.1:8015/docs`

### 3. Application mobile

```bash
cd mobile
flutter pub get
flutter run
```

Sur emulateur Android, l'application utilise actuellement l'URL :

```text
http://10.0.2.2:8015
```

Cette adresse permet a l'emulateur Android d'acceder au backend lance sur la machine locale.

### 4. Dashboard admin web

```bash
cd web/admin-dashboard
npm install
npm run dev
```

Puis ouvrir l'URL affichee par Vite, generalement :

```text
http://localhost:5173
```

## Structure backend

```text
backend/app/
├── main.py              Point d'entree FastAPI
├── database.py          Connexion SQLAlchemy
├── routers/             Routes API
├── models/              Modeles de donnees
├── services/            Logique metier
├── rag/                 Elements IA/RAG
└── utils/               Utilitaires
```

## Structure mobile

```text
mobile/lib/
├── auth/                Authentification et session
├── citoyen/             Parcours citoyen classique
├── analphabete/         Parcours guide visuel
├── screens/             Ecrans principaux
├── theme/               Theme de l'application
└── widgets/             Composants reutilisables
```

## Structure web

```text
web/admin-dashboard/src/
├── pages/               Pages principales
├── components/          Composants UI
├── hooks/               Hooks React
├── utils/               Constantes et utilitaires
└── assets/              Images et ressources
```

## Equipe

- IA et backend : Yassine Bahadi, Wahiba Moussaoui
- Mobile et administration : Touahri Ghizlane, Es-Sadiki Fatima Zahra, Zandar Chaimaa

## Documentation projet

Pour le detail de l'avancement, consulter :

```text
AVANCEMENT.md
```
