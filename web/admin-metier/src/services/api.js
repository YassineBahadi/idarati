const BASE_URL = 'http://localhost:8000';

let token = sessionStorage.getItem('idarati_token') || null;

export const setToken = (t) => {
  token = t;
  sessionStorage.setItem('idarati_token', t);
};

const headers = () => ({
  'Content-Type': 'application/json',
  ...(token ? { Authorization: `Bearer ${token}` } : {}),
});

// ---- AUTH ----
export const login = async (email, password) => {
  const res = await fetch(`${BASE_URL}/auth/login`, {
    method: 'POST',
    headers: headers(),
    body: JSON.stringify({ identifiant: email, mot_de_passe: password }),
  });
  return res.json();
};

// ---- RENDEZ-VOUS ----
export const getRendezVous = async (date) => {
  const url = date
    ? `${BASE_URL}/admin-metier/rendez-vous?date_rdv=${date}`
    : `${BASE_URL}/admin-metier/rendez-vous`;
  const res = await fetch(url, { headers: headers() });
  return res.json();
};

export const validerPresence = async (rdvId, statut) => {
  const res = await fetch(`${BASE_URL}/admin-metier/rendez-vous/${rdvId}/presence`, {
    method: 'PUT',
    headers: headers(),
    body: JSON.stringify({ rdv_id: rdvId, statut }),
  });
  return res.json();
};

// ---- ABSENCES ----
export const getAbsences = async () => {
  const res = await fetch(`${BASE_URL}/admin-metier/absences`, { headers: headers() });
  return res.json();
};

export const replanifierRdv = async (rdvId, date, heure) => {
  const res = await fetch(
    `${BASE_URL}/admin-metier/absences/${rdvId}/replanifier?nouvelle_date=${date}&nouvelle_heure=${heure}`,
    { method: 'POST', headers: headers() }
  );
  return res.json();
};

// ---- DOSSIERS ----
export const getDossiers = async (statut) => {
  const url = statut
    ? `${BASE_URL}/admin-metier/dossiers?statut=${statut}`
    : `${BASE_URL}/admin-metier/dossiers`;
  const res = await fetch(url, { headers: headers() });
  return res.json();
};

export const getDossierDetail = async (id) => {
  const res = await fetch(`${BASE_URL}/admin-metier/dossiers/${id}`, { headers: headers() });
  return res.json();
};

export const validerDocument = async (dossierId, documentId) => {
  const res = await fetch(
    `${BASE_URL}/admin-metier/dossiers/${dossierId}/documents/${documentId}/valider`,
    { method: 'PUT', headers: headers() }
  );
  return res.json();
};

export const rejeterDocument = async (dossierId, documentId) => {
  const res = await fetch(
    `${BASE_URL}/admin-metier/dossiers/${dossierId}/documents/${documentId}/rejeter`,
    { method: 'PUT', headers: headers() }
  );
  return res.json();
};

export const updateStatut = async (dossierId, statut, note) => {
  const res = await fetch(`${BASE_URL}/admin-metier/dossiers/${dossierId}/statut`, {
    method: 'PUT',
    headers: headers(),
    body: JSON.stringify({ statut, note }),
  });
  return res.json();
};

// ---- NOTIFICATIONS ----
export const getNotifications = async () => {
  const res = await fetch(`${BASE_URL}/admin-metier/notifications`, { headers: headers() });
  return res.json();
};

export const envoyerNotification = async (citoyenId, message, type) => {
  const res = await fetch(`${BASE_URL}/admin-metier/notifications`, {
    method: 'POST',
    headers: headers(),
    body: JSON.stringify({ citoyen_id: citoyenId, message, type }),
  });
  return res.json();
};

// ---- CORRECTIONS ----
export const demanderCorrection = async (data) => {
  const res = await fetch(`${BASE_URL}/admin-metier/corrections`, {
    method: 'POST',
    headers: headers(),
    body: JSON.stringify(data),
  });
  return res.json();
};

// ---- DÉMARCHES ----
export const getDemarches = async () => {
  const res = await fetch(`${BASE_URL}/admin-metier/demarches`, { headers: headers() });
  return res.json();
};

export const ajouterEtape = async (demarcheId, etape) => {
  const res = await fetch(`${BASE_URL}/admin-metier/demarches/${demarcheId}/etapes`, {
    method: 'POST',
    headers: headers(),
    body: JSON.stringify(etape),
  });
  return res.json();
};

// ---- STATS ----
export const getStats = async () => {
  const res = await fetch(`${BASE_URL}/admin-metier/stats`, { headers: headers() });
  return res.json();
};