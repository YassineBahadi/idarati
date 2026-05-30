// ============================================================
// DONNÉES FICTIVES — IDARATI Admin Métier
// ============================================================

export const agent = {
  nom: 'Zandar Chaimaa',
  role: 'Agent Administratif — CNIE',
  avatar: 'ZC',
  service: 'Agence Casablanca Centre',
};

// ---- RENDEZ-VOUS ----
export const rendezVous = [
  { id: 'RDV001', citoyen: 'Mohamed Alami', cin: 'AB123456', heure: '09:00', demarche: 'Renouvellement CIN', statut: 'confirme', telephone: '06 61 23 45 67' },
  { id: 'RDV002', citoyen: 'Fatima Benali', cin: 'CD789012', heure: '09:30', demarche: '1ère demande CIN', statut: 'confirme', telephone: '06 72 34 56 78' },
  { id: 'RDV003', citoyen: 'Youssef Cherkaoui', cin: 'EF345678', heure: '10:00', demarche: 'Perte CIN', statut: 'present', telephone: '06 83 45 67 89' },
  { id: 'RDV004', citoyen: 'Khadija Idrissi', cin: 'GH901234', heure: '10:30', demarche: 'Renouvellement CIN', statut: 'absent', telephone: '06 94 56 78 90' },
  { id: 'RDV005', citoyen: 'Omar Tazi', cin: 'IJ567890', heure: '11:00', demarche: 'Correction CIN', statut: 'confirme', telephone: '06 55 67 89 01' },
  { id: 'RDV006', citoyen: 'Salma Mansouri', cin: 'KL123456', heure: '11:30', demarche: 'Renouvellement CIN', statut: 'confirme', telephone: '06 66 78 90 12' },
  { id: 'RDV007', citoyen: 'Hassan Berrada', cin: 'MN789012', heure: '14:00', demarche: '1ère demande CIN', statut: 'confirme', telephone: '06 77 89 01 23' },
  { id: 'RDV008', citoyen: 'Nadia Saidi', cin: 'OP345678', heure: '14:30', demarche: 'Perte CIN', statut: 'confirme', telephone: '06 88 90 12 34' },
  { id: 'RDV009', citoyen: 'Rachid El Fassi', cin: 'QR901234', heure: '15:00', demarche: 'Renouvellement CIN', statut: 'absent', telephone: '06 99 01 23 45' },
  { id: 'RDV010', citoyen: 'Amina Zouhir', cin: 'ST567890', heure: '15:30', demarche: '1ère demande CIN', statut: 'confirme', telephone: '06 60 12 34 56' },
];

// ---- DOSSIERS CITOYENS ----
export const dossiers = [
  {
    id: 'DOS001',
    citoyen: 'Mohamed Alami',
    cin: 'AB123456',
    demarche: 'Renouvellement CIN',
    dateDepot: '2025-05-10',
    statut: 'en_attente',
    documents: [
      { nom: 'Ancienne CIN', type: 'identite', valide: true, url: '#' },
      { nom: 'Photo d\'identité (x2)', type: 'photo', valide: true, url: '#' },
      { nom: 'Certificat de résidence', type: 'residence', valide: false, url: '#' },
    ],
    notes: '',
  },
  {
    id: 'DOS002',
    citoyen: 'Fatima Benali',
    cin: 'CD789012',
    demarche: '1ère demande CIN',
    dateDepot: '2025-05-09',
    statut: 'incomplet',
    documents: [
      { nom: 'Acte de naissance', type: 'naissance', valide: true, url: '#' },
      { nom: 'Photo d\'identité (x2)', type: 'photo', valide: true, url: '#' },
      { nom: 'Certificat de scolarité', type: 'scolarite', valide: false, url: '#' },
    ],
    notes: 'Certificat de résidence manquant.',
  },
  {
    id: 'DOS003',
    citoyen: 'Youssef Cherkaoui',
    cin: 'EF345678',
    demarche: 'Perte CIN',
    dateDepot: '2025-05-11',
    statut: 'en_traitement',
    documents: [
      { nom: 'Déclaration de perte', type: 'declaration', valide: true, url: '#' },
      { nom: 'Photo d\'identité (x2)', type: 'photo', valide: true, url: '#' },
      { nom: 'Certificat de résidence', type: 'residence', valide: true, url: '#' },
    ],
    notes: '',
  },
  {
    id: 'DOS004',
    citoyen: 'Khadija Idrissi',
    cin: 'GH901234',
    demarche: 'Renouvellement CIN',
    dateDepot: '2025-05-08',
    statut: 'approuve',
    documents: [
      { nom: 'Ancienne CIN', type: 'identite', valide: true, url: '#' },
      { nom: 'Photo d\'identité (x2)', type: 'photo', valide: true, url: '#' },
      { nom: 'Certificat de résidence', type: 'residence', valide: true, url: '#' },
    ],
    notes: '',
  },
  {
    id: 'DOS005',
    citoyen: 'Omar Tazi',
    cin: 'IJ567890',
    demarche: 'Correction CIN',
    dateDepot: '2025-05-12',
    statut: 'rejete',
    documents: [
      { nom: 'Acte de naissance', type: 'naissance', valide: false, url: '#' },
      { nom: 'Photo d\'identité (x2)', type: 'photo', valide: true, url: '#' },
    ],
    notes: 'Acte de naissance illisible. Demande de correction envoyée.',
  },
  {
    id: 'DOS006',
    citoyen: 'Salma Mansouri',
    cin: 'KL123456',
    demarche: 'Renouvellement CIN',
    dateDepot: '2025-05-13',
    statut: 'en_attente',
    documents: [
      { nom: 'Ancienne CIN', type: 'identite', valide: true, url: '#' },
      { nom: 'Photo d\'identité (x2)', type: 'photo', valide: true, url: '#' },
      { nom: 'Certificat de résidence', type: 'residence', valide: true, url: '#' },
    ],
    notes: '',
  },
];

// ---- FICHES DÉMARCHES ----
export const demarches = [
  {
    id: 'DEM001',
    titre: 'Renouvellement CIN',
    description: 'Procédure de renouvellement de la Carte d\'Identité Nationale arrivée à expiration.',
    etapes: [
      { ordre: 1, titre: 'Prise de rendez-vous', description: 'Le citoyen réserve un créneau via l\'application IDARATI ou au guichet.', duree: '5 min' },
      { ordre: 2, titre: 'Dépôt du dossier', description: 'Remise des documents requis au guichet de l\'agence.', duree: '10 min' },
      { ordre: 3, titre: 'Vérification documents', description: 'L\'agent vérifie l\'authenticité et la complétude des documents fournis.', duree: '15 min' },
      { ordre: 4, titre: 'Saisie & traitement', description: 'Enregistrement des données dans le système et envoi à la centrale.', duree: '5 min' },
      { ordre: 5, titre: 'Livraison CIN', description: 'Retrait à l\'agence ou livraison à domicile sous 10 jours.', duree: '10 jours' },
    ],
    documentsRequis: ['Ancienne CIN', 'Photo d\'identité x2 (fond blanc)', 'Certificat de résidence (-3 mois)'],
    delai: '10 jours ouvrés',
    actif: true,
  },
  {
    id: 'DEM002',
    titre: '1ère demande CIN',
    description: 'Procédure pour l\'obtention de la première Carte d\'Identité Nationale.',
    etapes: [
      { ordre: 1, titre: 'Prise de rendez-vous', description: 'Réservation d\'un créneau via IDARATI.', duree: '5 min' },
      { ordre: 2, titre: 'Dépôt du dossier', description: 'Remise des documents au guichet.', duree: '10 min' },
      { ordre: 3, titre: 'Vérification & biométrie', description: 'Prise d\'empreintes et photo officielle.', duree: '20 min' },
      { ordre: 4, titre: 'Traitement central', description: 'Traitement du dossier par la DGSN.', duree: '15 jours' },
      { ordre: 5, titre: 'Livraison CIN', description: 'Retrait ou livraison à domicile.', duree: '3 jours' },
    ],
    documentsRequis: ['Acte de naissance original', 'Photo d\'identité x4 (fond blanc)', 'Certificat de résidence', 'Formulaire de demande signé'],
    delai: '15 jours ouvrés',
    actif: true,
  },
  {
    id: 'DEM003',
    titre: 'Déclaration de perte CIN',
    description: 'Procédure en cas de perte ou vol de la Carte d\'Identité Nationale.',
    etapes: [
      { ordre: 1, titre: 'Déclaration de perte', description: 'Remplir le formulaire de déclaration de perte à l\'agence.', duree: '5 min' },
      { ordre: 2, titre: 'Dépôt du dossier', description: 'Remise des documents requis.', duree: '10 min' },
      { ordre: 3, titre: 'Vérification', description: 'Contrôle dans la base de données nationale.', duree: '10 min' },
      { ordre: 4, titre: 'Émission duplicata', description: 'Production d\'une nouvelle carte.', duree: '10 jours' },
    ],
    documentsRequis: ['Formulaire déclaration de perte', 'Photo d\'identité x2', 'Certificat de résidence'],
    delai: '10 jours ouvrés',
    actif: true,
  },
];

// ---- NOTIFICATIONS ENVOYÉES ----
export const notifications = [
  { id: 'NOT001', citoyen: 'Fatima Benali', type: 'correction', message: 'Votre dossier est incomplet. Veuillez fournir le certificat de résidence.', date: '2025-05-13 10:30', statut: 'envoyee' },
  { id: 'NOT002', citoyen: 'Omar Tazi', type: 'rejet', message: 'Votre demande a été rejetée. L\'acte de naissance fourni est illisible.', date: '2025-05-12 14:45', statut: 'envoyee' },
  { id: 'NOT003', citoyen: 'Khadija Idrissi', type: 'approbation', message: 'Votre dossier a été approuvé. Votre CIN sera prête dans 10 jours.', date: '2025-05-11 09:15', statut: 'envoyee' },
  { id: 'NOT004', citoyen: 'Hassan Berrada', type: 'rappel', message: 'Rappel : votre rendez-vous est demain à 14h00 à l\'agence Casablanca Centre.', date: '2025-05-10 16:00', statut: 'envoyee' },
];

// ---- STATS DASHBOARD ----
export const statsJour = {
  rdvTotal: 10,
  rdvPresents: 7,
  rdvAbsents: 2,
  rdvEnAttente: 1,
  dossiersPendants: 8,
  dossiersTraites: 15,
  notificationsEnvoyees: 4,
};

export const statsGraphique = [
  { jour: 'Lun', dossiers: 12, rdv: 8 },
  { jour: 'Mar', dossiers: 19, rdv: 10 },
  { jour: 'Mer', dossiers: 15, rdv: 9 },
  { jour: 'Jeu', dossiers: 22, rdv: 12 },
  { jour: 'Ven', dossiers: 18, rdv: 10 },
  { jour: 'Sam', dossiers: 8, rdv: 5 },
];

export const statutColors = {
  confirme: { label: 'Confirmé', class: 'badge-processing' },
  present: { label: 'Présent', class: 'badge-approved' },
  absent: { label: 'Absent', class: 'badge-rejected' },
  en_attente: { label: 'En attente', class: 'badge-pending' },
  incomplet: { label: 'Incomplet', class: 'badge-incomplete' },
  en_traitement: { label: 'En traitement', class: 'badge-processing' },
  approuve: { label: 'Approuvé', class: 'badge-approved' },
  rejete: { label: 'Rejeté', class: 'badge-rejected' },
};