import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../auth/auth_api_client.dart';
import '../auth/auth_session.dart';
import '../location/gps_location.dart';
import '../screens/home_screen.dart';
import '../theme/app_theme.dart';
import 'api_client.dart';
import 'citoyen_models.dart';

class CitoyenClassiqueScreen extends StatefulWidget {
  static const routeName = '/citoyen-classique';

  const CitoyenClassiqueScreen({super.key});

  @override
  State<CitoyenClassiqueScreen> createState() => _CitoyenClassiqueScreenState();
}

class _CitoyenClassiqueScreenState extends State<CitoyenClassiqueScreen> {
  final _api = CitoyenApiClient();
  final _searchController = TextEditingController();
  int _tab = 0;
  bool _loading = true;
  bool _uploadingDocument = false;
  String? _error;
  Demarche? _selectedDemarche;
  CentreAdministratif? _selectedCentre;
  String _selectedHour = '09:00';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  int _stepIndex = 0;
  int? _editingAppointmentId;
  int? _editingDemandeId;
  String _agencyQuery = '';
  String _selectedCity = 'Casablanca';
  GpsPosition? _gpsPosition;
  bool _locating = false;

  List<Demarche> _demarches = [];
  List<CentreAdministratif> _centres = [];
  List<DemandeCitoyen> _demandes = [];
  List<CoffreDocument> _documents = [];
  List<NotificationCitoyen> _notifications = [];
  List<SuggestionCitoyen> _suggestions = [];
  List<CreneauRdv> _creneaux = [];
  List<RendezVousCitoyen> _rendezVous = [];
  final Set<String> _checkedDocs = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({String? query}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final demarches = await _api.getDemarches(query: query);
      final selected = demarches.any((item) => item.id == _selectedDemarche?.id)
          ? _selectedDemarche
          : (demarches.isNotEmpty ? demarches.first : null);
      final centres = await _api.getCentres(
        typeDemarche: selected?.categorie,
        ville: _gpsPosition == null ? _selectedCity : null,
        lat: _gpsPosition?.lat,
        lng: _gpsPosition?.lng,
      );
      final rendezVous = await _api.getRendezVous();
      final selectedCentre =
          centres.any((item) => item.id == _selectedCentre?.id)
          ? _selectedCentre
          : (centres.isNotEmpty ? centres.first : null);
      final creneaux = selectedCentre == null
          ? <CreneauRdv>[]
          : await _api.getCreneaux(selectedCentre.id, _selectedDate);
      final demandes = await _api.getDemandes();
      final documents = await _api.getDocuments();
      final notifications = await _api.getNotifications();
      final suggestions = await _api.getSuggestions();
      if (!mounted) return;
      setState(() {
        _demarches = demarches;
        _selectedDemarche = selected;
        _centres = centres;
        _selectedCentre = selectedCentre;
        _demandes = demandes;
        _documents = documents;
        _notifications = notifications;
        _suggestions = suggestions;
        _rendezVous = rendezVous;
        _creneaux = creneaux;
        if (_creneaux.isNotEmpty &&
            !_creneaux.any(
              (slot) => slot.heure == _selectedHour && slot.disponible,
            )) {
          _selectedHour = _creneaux
              .firstWhere(
                (slot) => slot.disponible,
                orElse: () => _creneaux.first,
              )
              .heure;
        }
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _demarches = [];
        _selectedDemarche = null;
        _centres = [];
        _selectedCentre = null;
        _demandes = [];
        _documents = [];
        _notifications = [];
        _rendezVous = [];
        _creneaux = [];
        _error = 'Backend non joignable ou session expiree. Reconnectez-vous.';
        _loading = false;
      });
    }
  }

  Future<void> _createDemande() async {
    final demarche = _selectedDemarche;
    if (demarche == null) return;
    try {
      await _api.creerDemande(
        demarcheId: demarche.id,
        centreId: _selectedCentre?.id,
        documents: _documents.map((doc) => doc.id).toList(),
      );
      await _load();
      _showSnack('Demande creee avec succes');
    } catch (_) {
      _showSnack('Impossible de creer la demande pour le moment');
    }
  }

  Future<void> _reserveAppointment() async {
    final demarche = _selectedDemarche;
    final centre = _selectedCentre;
    if (demarche == null || centre == null) return;
    try {
      final appointment = _editingAppointmentId == null
          ? await _api.reserverRdv(
              demarcheId: demarche.id,
              centreId: centre.id,
              date: _selectedDate,
              heure: _selectedHour,
            )
          : await _api.modifierRdv(
              rendezVousId: _editingAppointmentId!,
              demandeId: _editingDemandeId,
              demarcheId: demarche.id,
              centreId: centre.id,
              date: _selectedDate,
              heure: _selectedHour,
            );
      _editingAppointmentId = null;
      _editingDemandeId = null;
      await _load();
      _showAppointmentConfirmation(RendezVousCitoyen.fromJson(appointment));
    } catch (_) {
      _showSnack('Reservation impossible pour le moment');
    }
  }

  Future<void> _cancelAppointment(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler le rendez-vous ?'),
        content: const Text('Le creneau sera libere pour les autres citoyens.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Garder'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _api.annulerRdv(id);
      await _load();
      _showSnack('Rendez-vous annule');
    } catch (_) {
      _showSnack('Annulation impossible pour le moment');
    }
  }

  Future<void> _loadSlots() async {
    final centre = _selectedCentre;
    if (centre == null) return;
    try {
      final slots = await _api.getCreneaux(centre.id, _selectedDate);
      if (!mounted) return;
      setState(() {
        _creneaux = slots;
        if (slots.isNotEmpty &&
            !slots.any(
              (slot) => slot.heure == _selectedHour && slot.disponible,
            )) {
          _selectedHour = slots
              .firstWhere((slot) => slot.disponible, orElse: () => slots.first)
              .heure;
        }
      });
    } catch (_) {
      _showSnack('Impossible de charger les creneaux');
    }
  }

  Future<void> _useGpsForCenters() async {
    setState(() => _locating = true);
    try {
      final position = await GpsLocation.current();
      if (!mounted) return;
      if (position == null) {
        _showSnack('Position GPS indisponible. Choisissez une ville.');
        setState(() => _locating = false);
        return;
      }
      setState(() {
        _gpsPosition = position;
        _locating = false;
      });
      await _load();
      _showSnack('Centres tries par distance GPS');
    } catch (_) {
      if (!mounted) return;
      setState(() => _locating = false);
      _showSnack('Autorisez la localisation ou choisissez une ville.');
    }
  }

  Future<void> _useCityForCenters(String city) async {
    setState(() {
      _selectedCity = city;
      _gpsPosition = null;
    });
    await _load();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 45)),
    );
    if (picked == null) return;
    setState(() => _selectedDate = picked);
    await _loadSlots();
  }

  Future<void> _addDocument() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: false,
    );
    if (picked == null || picked.files.single.path == null) return;
    final file = picked.files.single;
    if ((file.size) > 10 * 1024 * 1024) {
      _showSnack('Fichier trop grand: limite 10 Mo');
      return;
    }
    setState(() => _uploadingDocument = true);
    try {
      final document = await _api.uploaderDocument(
        path: file.path!,
        fileName: file.name,
        categorie: _selectedDemarche?.categorie ?? 'general',
      );
      await _load();
      _showSnack('Document uploade dans le coffre');
      if (!mounted) return;
      await _showPostUploadActions(document);
    } on FormatException catch (error) {
      _showSnack(error.message);
    } catch (_) {
      _showSnack('Upload impossible: backend indisponible');
    } finally {
      if (mounted) setState(() => _uploadingDocument = false);
    }
  }

  Future<void> _showPostUploadActions(CoffreDocument document) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(document.nom, style: _titleStyle),
              const SizedBox(height: 8),
              const Text('Que souhaitez-vous faire avec ce document ?'),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Lier a une demande existante'),
                onTap: () {
                  Navigator.pop(context);
                  _chooseRequestForDocument(document);
                },
              ),
              ListTile(
                leading: const Icon(Icons.add_circle_outline),
                title: const Text('Creer une nouvelle demande'),
                onTap: () {
                  Navigator.pop(context);
                  _createRequestFromDocument(document);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _chooseRequestForDocument(CoffreDocument document) async {
    final modifiables = _demandes
        .where(
          (item) =>
              item.statut == 'CREEE' ||
              item.statut == 'DOCUMENTS_EN_ATTENTE' ||
              item.statut == 'EN_ATTENTE',
        )
        .toList();
    if (modifiables.isEmpty) {
      _showSnack('Aucune demande modifiable');
      return;
    }
    final selected = await showModalBottomSheet<DemandeCitoyen>(
      context: context,
      builder: (context) => ListView(
        padding: const EdgeInsets.all(20),
        shrinkWrap: true,
        children: [
          const Text('Choisir une demande', style: _titleStyle),
          const SizedBox(height: 12),
          ...modifiables.map(
            (demande) => ListTile(
              leading: const Icon(Icons.assignment_outlined),
              title: Text(demande.numeroDossier),
              subtitle: Text(
                'Documents: ${demande.completion['provided'] ?? 0}/${demande.completion['total'] ?? demande.checklist.length}',
              ),
              onTap: () => Navigator.pop(context, demande),
            ),
          ),
        ],
      ),
    );
    if (selected == null) return;
    await _attachDocumentToRequest(document, selected);
  }

  Future<void> _createRequestFromDocument(CoffreDocument document) async {
    final demarche = _selectedDemarche;
    if (demarche == null) {
      _showSnack('Choisissez une demarche avant de creer une demande');
      return;
    }
    try {
      final created = await _api.creerDemande(
        demarcheId: demarche.id,
        centreId: _selectedCentre?.id,
        documents: [document.id],
      );
      await _load();
      _showSnack('Demande ${created['numero_dossier'] ?? ''} creee');
    } catch (_) {
      _showSnack('Creation de demande impossible avec ce document');
    }
  }

  Future<void> _downloadDocument(CoffreDocument document) async {
    try {
      final bytes = await _api.telechargerDocument(document.id);
      _showSnack('${document.nom} telecharge (${bytes.length} octets)');
    } catch (_) {
      _showSnack('Telechargement impossible');
    }
  }

  Future<void> _attachDocumentToCurrentRequest(CoffreDocument document) async {
    if (_demandes.isEmpty) {
      _showSnack('Creez une demande avant d associer un document');
      return;
    }
    final demande = _demandes.first;
    await _attachDocumentToRequest(document, demande);
  }

  Future<void> _attachDocumentToRequest(
    CoffreDocument document,
    DemandeCitoyen demande,
  ) async {
    try {
      await _api.associerDocument(
        demandeId: demande.id,
        documentId: document.id,
      );
      await _load();
      _showSnack('${document.nom} associe au dossier ${demande.numeroDossier}');
    } catch (_) {
      _showSnack(
        'Association impossible: type non requis ou dossier verrouille',
      );
    }
  }

  Future<void> _submitRequest(DemandeCitoyen demande) async {
    try {
      await _api.soumettreDemande(demande.id);
      await _load();
      _showSnack('Demande transmise au dashboard admin');
    } catch (_) {
      _showSnack('La demande est encore incomplete');
    }
  }

  Future<void> _downloadPdf(DemandeCitoyen demande) async {
    try {
      final bytes = await _api.telechargerRecepisse(demande.id);
      _showSnack('Recepisse PDF genere (${bytes.length} octets)');
    } catch (_) {
      _showSnack('Generation PDF impossible pour le moment');
    }
  }

  Future<void> _chooseDelivery(DemandeCitoyen demande) async {
    final addressController = TextEditingController(
      text: AuthSession.user?['adresse'] as String? ?? '',
    );
    var mode = 'retrait';
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Retrait ou livraison', style: _titleStyle),
                  const SizedBox(height: 12),
                  RadioListTile<String>(
                    value: 'retrait',
                    groupValue: mode,
                    onChanged: (value) => setSheetState(() => mode = value!),
                    title: const Text('Retrait en agence'),
                  ),
                  RadioListTile<String>(
                    value: 'livraison',
                    groupValue: mode,
                    onChanged: (value) => setSheetState(() => mode = value!),
                    title: const Text('Livraison a domicile'),
                  ),
                  if (mode == 'livraison')
                    TextField(
                      controller: addressController,
                      decoration: const InputDecoration(
                        labelText: 'Adresse de livraison',
                        prefixIcon: Icon(Icons.home_outlined),
                      ),
                    ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context, true),
                      icon: const Icon(Icons.check),
                      label: const Text('Confirmer'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (result != true) return;
    try {
      await _api.choisirRetraitLivraison(
        demandeId: demande.id,
        mode: mode,
        adresseLivraison: mode == 'livraison'
            ? addressController.text.trim()
            : null,
      );
      await _load();
      _showSnack('Choix enregistre');
    } catch (_) {
      _showSnack('Enregistrement impossible');
    } finally {
      addressController.dispose();
    }
  }

  bool _isDocumentAvailable(DemandeCitoyen demande) {
    return demande.statut == 'PRETE' ||
        demande.statut == 'ACCEPTEE' ||
        demande.historique.any(
          (item) => '${item['statut']}'.toUpperCase() == 'DOCUMENT_DISPONIBLE',
        );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _logout() {
    AuthSession.logout();
    Navigator.pushNamedAndRemoveUntil(
      context,
      HomeScreen.routeName,
      (route) => false,
    );
  }

  Future<void> _showProfileEditor() async {
    Map<String, dynamic> user = AuthSession.user ?? {};
    try {
      user = await AuthApiClient().me();
      AuthSession.user = user;
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) {
        _showSnack(
          ApiErrorMessages.from(
            error,
            fallback: 'Impossible de charger le profil',
          ),
        );
      }
    }
    final nomController = TextEditingController(text: '${user['nom'] ?? ''}');
    final prenomController = TextEditingController(
      text: '${user['prenom'] ?? ''}',
    );
    final emailController = TextEditingController(
      text: '${user['email'] ?? ''}',
    );
    final telephoneController = TextEditingController(
      text: '${user['telephone'] ?? ''}',
    );
    final cinController = TextEditingController(text: '${user['cin'] ?? ''}');
    final villeController = TextEditingController(
      text: '${user['ville'] ?? ''}',
    );
    final adresseController = TextEditingController(
      text: '${user['adresse'] ?? ''}',
    );
    var saving = false;
    String? formError;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> save() async {
              final nom = nomController.text.trim();
              final prenom = prenomController.text.trim();
              final email = emailController.text.trim();
              final telephone = telephoneController.text.trim();
              final cin = cinController.text.trim().toUpperCase();
              final ville = villeController.text.trim();
              final adresse = adresseController.text.trim();

              if (nom.isEmpty ||
                  prenom.isEmpty ||
                  email.isEmpty ||
                  telephone.isEmpty ||
                  cin.isEmpty) {
                setSheetState(() {
                  formError =
                      'Nom, prenom, email, telephone et CIN sont obligatoires.';
                });
                return;
              }
              if (!email.contains('@')) {
                setSheetState(() => formError = 'Email invalide.');
                return;
              }
              setSheetState(() => saving = true);
              try {
                final response = await AuthApiClient().updateMe({
                  'nom': nom,
                  'prenom': prenom,
                  'email': email,
                  'telephone': telephone,
                  'cin': cin,
                  'ville': ville,
                  'adresse': adresse,
                });
                if (response['access_token'] is String) {
                  AuthSession.saveAuth(response);
                } else if (response['user'] is Map<String, dynamic>) {
                  AuthSession.user = response['user'] as Map<String, dynamic>;
                }
                if (!context.mounted) return;
                Navigator.of(context).pop(true);
              } catch (error) {
                if (mounted && context.mounted) {
                  setSheetState(() {
                    formError = ApiErrorMessages.from(
                      error,
                      fallback: 'Modification impossible',
                    );
                    saving = false;
                  });
                }
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Modifier le profil', style: _titleStyle),
                    const SizedBox(height: 14),
                    _profileField('Nom', nomController),
                    _profileField('Prenom', prenomController),
                    _profileField('Email', emailController),
                    _profileField('Telephone', telephoneController),
                    _profileField('CIN', cinController),
                    _profileField('Ville', villeController),
                    _profileField('Adresse', adresseController),
                    if (formError != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        formError!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: saving ? null : save,
                        icon: saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: const Text('Enregistrer'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (saved == true && mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {});
        _showSnack('Profil mis a jour');
      });
    }
    await Future<void>.delayed(const Duration(milliseconds: 350));
    nomController.dispose();
    prenomController.dispose();
    emailController.dispose();
    telephoneController.dispose();
    cinController.dispose();
    villeController.dispose();
    adresseController.dispose();
  }

  Widget _profileField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0xFFF5FBF7),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  void _showAppointmentConfirmation(RendezVousCitoyen appointment) {
    final center = appointment.centre;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rendez-vous confirme'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _dialogLine(
                'Numero de dossier',
                appointment.numeroDossier ?? '-',
              ),
              _dialogLine(
                'Date et heure',
                '${appointment.date} a ${appointment.heure}',
              ),
              _dialogLine('Agence', center?.nom ?? '-'),
              _dialogLine('Adresse', center?.adresse ?? '-'),
              const SizedBox(height: 10),
              const Text('Documents a apporter', style: _titleStyle),
              const SizedBox(height: 6),
              ...appointment.documents.map(
                (document) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('- $document', style: _bodyStyle),
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _dialogLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: _bodyStyle,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        title: const Text('IDARATI'),
        actions: [
          IconButton(
            onPressed: _showProfileEditor,
            icon: const Icon(Icons.person_outline),
            tooltip: 'Modifier le profil',
          ),
          IconButton(
            onPressed: () => _load(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Deconnexion',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_error != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    color: const Color(0xFFFFF3E1),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: Color(0xFF7A5A17),
                        fontSize: 12,
                      ),
                    ),
                  ),
                Expanded(child: _buildSelectedTab()),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        surfaceTintColor: Colors.transparent,
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            label: 'Demarches',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'RDV',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            label: 'Coffre',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            label: 'Suivi',
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedTab() {
    switch (_tab) {
      case 1:
        return _buildDemarches();
      case 2:
        return _buildRendezVous();
      case 3:
        return _buildCoffre();
      case 4:
        return _buildSuivi();
      default:
        return _buildAccueil();
    }
  }

  Widget _buildAccueil() {
    final items = [
      ('CIN', Icons.credit_card),
      ('Permis', Icons.directions_car),
      ('Passeport', Icons.travel_explore),
      ('Etat civil', Icons.family_restroom),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _profileHeader(),
        const SizedBox(height: 14),
        if (_suggestions.isNotEmpty) ...[
          _suggestionsSection(),
          const SizedBox(height: 18),
        ],
        TextField(
          controller: _searchController,
          onSubmitted: (value) {
            _tab = 1;
            _load(query: value);
          },
          decoration: InputDecoration(
            hintText: 'Rechercher une demarche',
            prefixIcon: const Icon(Icons.search, color: AppColors.highlight),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Services principaux', style: _titleStyle),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          childAspectRatio: 1.35,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final item in items)
              _ActionTile(
                title: item.$1,
                icon: item.$2,
                onTap: () {
                  _searchController.text = item.$1;
                  _tab = 1;
                  _load(query: item.$1);
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
        _emptyAware(
          title: 'Dernieres notifications',
          isEmpty: _notifications.isEmpty,
          child: Column(
            children: _notifications.take(2).map(_notificationTile).toList(),
          ),
        ),
      ],
    );
  }

  Widget _suggestionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Suggestions pour vous', style: _titleStyle),
            const Spacer(),
            IconButton(
              tooltip: 'Recalculer',
              onPressed: () async {
                try {
                  final refreshed = await _api.refreshSuggestions();
                  if (!mounted) return;
                  setState(() => _suggestions = refreshed);
                } catch (_) {
                  _showSnack('Suggestions indisponibles');
                }
              },
              icon: const Icon(Icons.refresh, color: AppColors.highlight),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _suggestions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return _SuggestionCard(
                suggestion: _suggestions[index],
                onTap: () => _openSuggestion(_suggestions[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openSuggestion(SuggestionCitoyen suggestion) {
    final demarcheId = suggestion.demarcheId;
    if (demarcheId == null) {
      _showSnack(suggestion.reason.isEmpty ? suggestion.title : suggestion.reason);
      return;
    }
    final matches = _demarches.where((item) => item.id == demarcheId);
    if (matches.isEmpty) {
      _searchController.text = suggestion.title;
      setState(() => _tab = 1);
      _load(query: suggestion.title);
      return;
    }
    setState(() {
      _selectedDemarche = matches.first;
      _tab = suggestion.type == 'appointment' ? 2 : 1;
    });
  }

  Widget _buildDemarches() {
    final demarche = _selectedDemarche;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'CIN, passeport, permis...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            IconButton(
              onPressed: () => _load(query: _searchController.text),
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_demarches.isEmpty)
          _emptyCard('Aucune demarche trouvee')
        else
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _demarches.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = _demarches[index];
                final selected = item.id == demarche?.id;
                return ChoiceChip(
                  selected: selected,
                  label: Text(item.nom),
                  avatar: Icon(_iconForCategory(item.categorie), size: 18),
                  onSelected: (_) async {
                    setState(() {
                      _selectedDemarche = item;
                      _checkedDocs.clear();
                      _stepIndex = 0;
                    });
                    final centres = await _api
                        .getCentres(typeDemarche: item.categorie)
                        .catchError((_) => <CentreAdministratif>[]);
                    if (mounted) {
                      setState(() {
                        _centres = centres;
                        _selectedCentre = centres.isNotEmpty
                            ? centres.first
                            : null;
                      });
                    }
                  },
                );
              },
            ),
          ),
        if (demarche != null) _demarcheDetail(demarche),
      ],
    );
  }

  Widget _demarcheDetail(Demarche demarche) {
    final stepCount = demarche.etapes.length;
    final safeStepIndex = stepCount == 0
        ? 0
        : _stepIndex.clamp(0, stepCount - 1).toInt();
    final currentStep = stepCount == 0 ? null : demarche.etapes[safeStepIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(demarche.nom, style: _titleStyle),
              const SizedBox(height: 8),
              Text(demarche.description, style: _bodyStyle),
              const Divider(height: 28),
              _infoLine(Icons.account_balance, demarche.administration),
              _infoLine(Icons.payments_outlined, demarche.frais),
              _infoLine(Icons.schedule, demarche.delai),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('Documents requis - ${demarche.categorie}', style: _titleStyle),
        const SizedBox(height: 8),
        ...demarche.documentsRequis.map(
          (doc) => CheckboxListTile(
            value: _checkedDocs.contains(doc),
            onChanged: (checked) {
              setState(() {
                checked == true
                    ? _checkedDocs.add(doc)
                    : _checkedDocs.remove(doc);
              });
            },
            title: Text(doc),
            subtitle: _documentTypeLabel(doc),
            tileColor: Colors.white,
            activeColor: AppColors.backgroundTop,
            checkColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text('Guidage etape par etape', style: _titleStyle),
        if (currentStep == null)
          _emptyCard('Aucune etape disponible')
        else
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Etape ${safeStepIndex + 1} sur $stepCount',
                  style: const TextStyle(
                    color: AppColors.backgroundTop,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(currentStep.titre, style: _titleStyle),
                const SizedBox(height: 8),
                Text(currentStep.description, style: _bodyStyle),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: safeStepIndex == 0
                            ? null
                            : () => setState(() => _stepIndex--),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Precedent'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: safeStepIndex >= stepCount - 1
                            ? null
                            : () => setState(() => _stepIndex++),
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Suivant'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _createDemande,
                icon: const Icon(Icons.send_outlined),
                label: const Text('Creer demande'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _tab = 2),
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Prendre RDV'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _tab = 4),
            icon: const Icon(Icons.track_changes_outlined),
            label: const Text('Suivre ma demande'),
          ),
        ),
      ],
    );
  }

  Widget _buildRendezVous() {
    final centre = _selectedCentre;
    final filteredCentres = _centres.where((item) {
      final query = _agencyQuery.trim().toLowerCase();
      if (query.isEmpty) return true;
      return item.nom.toLowerCase().contains(query) ||
          item.adresse.toLowerCase().contains(query);
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          'Choisir un centre ${_selectedDemarche?.categorie ?? ''}',
          style: _titleStyle,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _locating ? null : _useGpsForCenters,
                icon: _locating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: const Text('Utiliser ma position'),
              ),
            ),
            const SizedBox(width: 10),
            DropdownButton<String>(
              value: _selectedCity,
              items: const [
                DropdownMenuItem(value: 'Casablanca', child: Text('Casablanca')),
                DropdownMenuItem(value: 'Rabat', child: Text('Rabat')),
                DropdownMenuItem(value: 'Marrakech', child: Text('Marrakech')),
                DropdownMenuItem(value: 'Fes', child: Text('Fes')),
              ],
              onChanged: (value) {
                if (value != null) _useCityForCenters(value);
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          onChanged: (value) => setState(() => _agencyQuery = value),
          decoration: InputDecoration(
            hintText: 'Rechercher par nom ou adresse',
            hintStyle: _bodyStyle,
            prefixIcon: const Icon(Icons.search, color: AppColors.highlight),
          ),
        ),
        const SizedBox(height: 12),
        _agencyMap(filteredCentres),
        const SizedBox(height: 12),
        if (filteredCentres.isEmpty)
          _emptyCard('Aucun centre disponible')
        else
          ...filteredCentres.map(
            (item) => RadioListTile<CentreAdministratif>(
              value: item,
              groupValue: centre,
              onChanged: (value) {
                setState(() => _selectedCentre = value);
                _loadSlots();
              },
              title: Text(item.nom, style: _bodyStyle),
              subtitle: Text(
                '${item.adresse} - ${item.distanceKm.toStringAsFixed(1)} km'
                '${item.horaires.isEmpty ? '' : ' - ${item.horaires}'}',
                style: _subtitleStyle,
              ),
              tileColor: Colors.white,
            ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(
              child: Text('Creneaux disponibles', style: _titleStyle),
            ),
            TextButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _creneaux.isEmpty
            ? _emptyCard('Aucun creneau pour cette date')
            : Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _creneaux
                    .map(
                      (slot) => ChoiceChip(
                        label: Text(slot.heure),
                        selected: _selectedHour == slot.heure,
                        disabledColor: const Color(0xFFE0E5E1),
                        labelStyle: TextStyle(
                          color: slot.disponible
                              ? AppColors.backgroundTop
                              : const Color(0xFF4C5A52),
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: slot.disponible
                            ? (_) => setState(() => _selectedHour = slot.heure)
                            : null,
                      ),
                    )
                    .toList(),
              ),
        const SizedBox(height: 16),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Recapitulatif', style: _titleStyle),
              const SizedBox(height: 8),
              Text(
                'Citoyen: ${AuthSession.user?['prenom'] ?? ''} ${AuthSession.user?['nom'] ?? ''}',
                style: _bodyStyle,
              ),
              Text(
                'Demarche: ${_selectedDemarche?.nom ?? '-'}',
                style: _bodyStyle,
              ),
              Text('Agence: ${centre?.nom ?? '-'}', style: _bodyStyle),
              Text('Adresse: ${centre?.adresse ?? '-'}', style: _bodyStyle),
              Text(
                'Date: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year} a $_selectedHour',
                style: _bodyStyle,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _reserveAppointment,
          icon: const Icon(Icons.calendar_month),
          label: Text(
            _editingAppointmentId == null
                ? 'Reserver le rendez-vous'
                : 'Enregistrer la modification',
          ),
        ),
        if (_editingAppointmentId != null)
          TextButton.icon(
            onPressed: () => setState(() {
              _editingAppointmentId = null;
              _editingDemandeId = null;
            }),
            icon: const Icon(Icons.close),
            label: const Text('Quitter le mode modification'),
          ),
        const SizedBox(height: 20),
        const Text('Mes rendez-vous en cours', style: _titleStyle),
        const SizedBox(height: 10),
        if (_rendezVous.isEmpty)
          _emptyCard('Aucun rendez-vous en cours')
        else
          ..._rendezVous.map(_appointmentTile),
      ],
    );
  }

  Widget _agencyMap(List<CentreAdministratif> centres) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _MapGridPainter())),
          for (final center in centres)
            Positioned(
              left: _markerLeft(center),
              top: _markerTop(center),
              child: GestureDetector(
                onTap: () {
                  setState(() => _selectedCentre = center);
                  _loadSlots();
                  _showSnack('${center.nom} selectionnee');
                },
                child: Tooltip(
                  message: '${center.nom}\n${center.adresse}',
                  child: Icon(
                    Icons.location_on,
                    size: center.id == _selectedCentre?.id ? 42 : 34,
                    color: center.id == _selectedCentre?.id
                        ? AppColors.highlight
                        : AppColors.backgroundTop,
                  ),
                ),
              ),
            ),
          Positioned(
            left: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Position approx. Casablanca',
                style: _subtitleStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _markerLeft(CentreAdministratif center) {
    final lng = center.longitude ?? -7.60;
    return ((lng + 7.66) / 0.16 * 260).clamp(18, 285).toDouble();
  }

  double _markerTop(CentreAdministratif center) {
    final lat = center.latitude ?? 33.59;
    return ((33.63 - lat) / 0.08 * 170).clamp(18, 165).toDouble();
  }

  Widget _appointmentTile(RendezVousCitoyen appointment) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appointment.numeroDossier ?? 'Dossier en cours',
            style: _titleStyle,
          ),
          const SizedBox(height: 6),
          Text('${appointment.date} a ${appointment.heure}', style: _bodyStyle),
          Text(appointment.centre?.nom ?? '-', style: _bodyStyle),
          Text(appointment.centre?.adresse ?? '-', style: _subtitleStyle),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _editingAppointmentId = appointment.id;
                      _editingDemandeId = appointment.demandeId;
                      _selectedHour = appointment.heure;
                      _selectedDate = DateTime.parse(appointment.date);
                      if (appointment.centre != null) {
                        _selectedCentre = appointment.centre;
                      }
                    });
                    _loadSlots();
                  },
                  icon: const Icon(Icons.edit_calendar),
                  label: const Text('Modifier'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextButton.icon(
                  onPressed: () => _cancelAppointment(appointment.id),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Annuler'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoffre() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Coffre-fort numerique', style: _titleStyle),
            ),
            IconButton.filled(
              onPressed: _uploadingDocument ? null : _addDocument,
              icon: _uploadingDocument
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.backgroundTop,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        if (_documents.isEmpty)
          _emptyCard('Aucun document personnel ajoute')
        else
          ..._documents.map(
            (doc) => Dismissible(
              key: ValueKey(doc.id),
              background: Container(color: Colors.red.shade100),
              confirmDismiss: (_) async {
                try {
                  await _api.supprimerDocument(doc.id);
                  setState(() => _documents.remove(doc));
                  _showSnack('Document supprime');
                  return true;
                } catch (_) {
                  _showSnack('Suppression impossible');
                  return false;
                }
              },
              child: ListTile(
                tileColor: Colors.white,
                leading: const Icon(Icons.insert_drive_file_outlined),
                title: Text(doc.nom),
                subtitle: Text(
                  'Type ${doc.type}${doc.taille == null ? '' : ' - ${doc.taille} octets'}',
                ),
                trailing: Wrap(
                  spacing: 2,
                  children: [
                    IconButton(
                      onPressed: () => _downloadDocument(doc),
                      icon: const Icon(Icons.download_outlined),
                    ),
                    IconButton(
                      onPressed: () => _attachDocumentToCurrentRequest(doc),
                      icon: const Icon(Icons.link),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _uploadingDocument ? null : _addDocument,
          icon: _uploadingDocument
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.upload_file),
          label: Text(
            _uploadingDocument ? 'Upload en cours...' : 'Uploader un document',
          ),
        ),
      ],
    );
  }

  Widget _buildSuivi() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const Text('Suivi des demandes', style: _titleStyle),
        const SizedBox(height: 10),
        if (_demandes.isEmpty)
          _emptyCard('Aucune demande en cours')
        else
          ..._demandes.map(
            (demande) => _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(demande.numeroDossier, style: _titleStyle),
                  Text('Statut: ${demande.statut}'),
                  if (demande.completion.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (demande.completion['progress'] as num? ?? 0)
                          .toDouble(),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Completude: ${demande.completion['provided'] ?? 0}/${demande.completion['total'] ?? 0} documents',
                      style: _subtitleStyle,
                    ),
                  ],
                  if (demande.retraitMode != null)
                    Text(
                      'Choix: ${demande.retraitMode} ${demande.statutLivraison ?? ''}',
                      style: _subtitleStyle,
                    ),
                  const SizedBox(height: 8),
                  if (demande.checklist.isNotEmpty) ...[
                    const Text('Checklist sauvegardee', style: _titleStyle),
                    ...demande.checklist.map(
                      (item) => CheckboxListTile(
                        value: item['checked'] == true,
                        onChanged: (value) async {
                          await _api.mettreAJourChecklist(
                            demande.id,
                            item['id'] as int,
                            value == true,
                          );
                          await _load();
                        },
                        title: Text(item['nom'] as String),
                      ),
                    ),
                  ],
                  ...demande.historique.map(
                    (step) => _infoLine(
                      Icons.check_circle_outline,
                      '${step['date']} - ${step['label']}',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _downloadPdf(demande),
                        icon: const Icon(Icons.picture_as_pdf_outlined),
                        label: const Text('Telecharger PDF'),
                      ),
                      ElevatedButton.icon(
                        onPressed: demande.completion['complete'] == true
                            ? () => _submitRequest(demande)
                            : null,
                        icon: const Icon(Icons.send_outlined),
                        label: const Text('Soumettre'),
                      ),
                      if (_isDocumentAvailable(demande))
                        ElevatedButton.icon(
                          onPressed: () => _chooseDelivery(demande),
                          icon: const Icon(Icons.local_shipping_outlined),
                          label: const Text('Retrait/Livraison'),
                        )
                      else
                        const Chip(
                          avatar: Icon(Icons.lock_clock, size: 16),
                          label: Text('Retrait disponible apres validation'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 18),
        const Text('Notifications', style: _titleStyle),
        const SizedBox(height: 10),
        if (_notifications.isEmpty)
          _emptyCard('Aucune notification')
        else
          ..._notifications.map(_notificationTile),
      ],
    );
  }

  Widget _profileHeader() {
    final prenom = AuthSession.user?['prenom'] as String? ?? 'citoyen';
    final nom = AuthSession.user?['nom'] as String? ?? '';
    final telephone = AuthSession.user?['telephone'] as String? ?? '';
    final email = AuthSession.user?['email'] as String? ?? '';
    final ville = AuthSession.user?['ville'] as String? ?? '';
    return _card(
      color: AppColors.backgroundTop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.person_outline, color: Colors.white),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Mode classique',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Bonjour, $prenom',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            nom.isEmpty ? 'Citoyen lettre' : '$nom - Citoyen lettre',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (telephone.isNotEmpty)
                _profileChip(Icons.phone_outlined, telephone),
              if (email.isNotEmpty) _profileChip(Icons.email_outlined, email),
              if (ville.isNotEmpty)
                _profileChip(Icons.location_city_outlined, ville),
            ],
          ),
        ],
      ),
    );
  }

  Widget _profileChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _notificationTile(NotificationCitoyen notification) {
    return ListTile(
      tileColor: Colors.white,
      leading: Icon(
        notification.lu ? Icons.notifications_none : Icons.notifications_active,
      ),
      title: Text(notification.message),
      subtitle: Text(
        [
          notification.type,
          if (notification.pushSent) 'Push',
          if (notification.smsSent) 'SMS',
          if (notification.emailSent) 'Email',
        ].join(' - '),
      ),
      trailing: notification.lu
          ? null
          : IconButton(
              icon: const Icon(Icons.done),
              onPressed: () {
                setState(() {
                  _notifications = [
                    for (final item in _notifications)
                      item.id == notification.id
                          ? NotificationCitoyen(
                              id: item.id,
                              title: item.title,
                              message: item.message,
                              type: item.type,
                              channel: item.channel,
                              lu: true,
                              smsSent: item.smsSent,
                              emailSent: item.emailSent,
                              pushSent: item.pushSent,
                              dateCreation: item.dateCreation,
                            )
                          : item,
                  ];
                });
                _api.marquerNotificationLue(notification.id).catchError((_) {});
              },
            ),
    );
  }

  Widget _emptyAware({
    required String title,
    required bool isEmpty,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _titleStyle),
        const SizedBox(height: 8),
        isEmpty ? _emptyCard('Aucun element a afficher') : child,
      ],
    );
  }

  Widget _emptyCard(String message) {
    return _card(
      child: Center(
        child: Text(message, style: const TextStyle(color: Color(0xFF6A7B70))),
      ),
    );
  }

  Widget _card({required Widget child, Color color = Colors.white}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color == Colors.white ? AppColors.border : Colors.transparent,
        ),
        boxShadow: AppColors.cardShadow,
      ),
      child: child,
    );
  }

  Widget _infoLine(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.highlight),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'cin':
        return Icons.credit_card;
      case 'permis':
        return Icons.directions_car;
      case 'passeport':
        return Icons.travel_explore;
      default:
        return Icons.description_outlined;
    }
  }

  Text? _documentTypeLabel(String document) {
    if (document.startsWith('Premiere demande:')) {
      return const Text('Premiere demande', style: _subtitleStyle);
    }
    if (document.startsWith('Renouvellement:')) {
      return const Text('Renouvellement', style: _subtitleStyle);
    }
    if (document.startsWith('Perte ou vol:')) {
      return const Text('Perte ou vol', style: _subtitleStyle);
    }
    return null;
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xFFC9DCD0)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final thinPaint = Paint()
      ..color = const Color(0xFFDDE9E1)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (var i = 1; i < 4; i++) {
      final x = size.width * i / 4;
      canvas.drawLine(Offset(x, 0), Offset(x - 30, size.height), thinPaint);
    }
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 18), thinPaint);
    }
    final mainRoad = Path()
      ..moveTo(0, size.height * 0.68)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.46,
        size.width * 0.58,
        size.height * 0.88,
        size.width,
        size.height * 0.55,
      );
    canvas.drawPath(mainRoad, roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0EAE3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.highlight),
            const Spacer(),
            Text(title, style: _titleStyle),
          ],
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion, required this.onTap});

  final SuggestionCitoyen suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0EAE3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.highlight.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _suggestionIcon(suggestion.icon),
                    color: AppColors.highlight,
                    size: 21,
                  ),
                ),
                const Spacer(),
                Text(
                  suggestion.type,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              suggestion.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _titleStyle,
            ),
            const SizedBox(height: 6),
            Text(
              suggestion.reason.isEmpty
                  ? suggestion.description
                  : suggestion.reason,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _subtitleStyle,
            ),
          ],
        ),
      ),
    );
  }
}

IconData _suggestionIcon(String icon) {
  switch (icon) {
    case 'calendar':
      return Icons.calendar_month_outlined;
    case 'id_card':
      return Icons.credit_card;
    case 'passport':
      return Icons.travel_explore;
    case 'car':
      return Icons.directions_car;
    case 'location':
      return Icons.location_on_outlined;
    case 'tracking':
      return Icons.track_changes;
    default:
      return Icons.auto_awesome_outlined;
  }
}

const _titleStyle = TextStyle(
  color: AppColors.textPrimary,
  fontSize: 16,
  fontWeight: FontWeight.w900,
);

const _bodyStyle = TextStyle(
  color: AppColors.textPrimary,
  fontSize: 14,
  height: 1.45,
);

const _subtitleStyle = TextStyle(
  color: AppColors.textSecondary,
  fontSize: 12,
  fontWeight: FontWeight.w600,
);
