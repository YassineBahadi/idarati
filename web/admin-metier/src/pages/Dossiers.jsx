import { useState, useEffect } from 'react';
import {
  FolderOpen, Search, Eye, FileCheck, FileX,
  Filter, RefreshCw, CheckCircle,
  MessageSquareWarning, ChevronLeft, Save, Send
} from 'lucide-react';
import { PageWrapper, Btn, BtnGold, Modal } from '../components/ui/index';
import {
  getDossiers, getDossierDetail,
  validerDocument, rejeterDocument,
  updateStatut, demanderCorrection,
} from '../services/api';

const statutOptions = [
  { value: 'EN_ATTENTE',           label: 'En attente',    color: '#92630a', bg: '#fff8e1' },
  { value: 'EN_COURS',             label: 'En traitement', color: '#0d4c82', bg: '#e8f4fd' },
  { value: 'ACCEPTEE',             label: 'Approuvé',      color: '#155724', bg: '#eaf6ef' },
  { value: 'REFUSEE',              label: 'Rejeté',        color: '#8b1a1a', bg: '#fef0f0' },
  { value: 'DOCUMENTS_EN_ATTENTE', label: 'Incomplet',     color: '#7a5500', bg: '#fff8e1' },
];

const typesCorrection = [
  { value: 'document_manquant',  label: 'Document manquant'  },
  { value: 'document_invalide',  label: 'Document invalide'  },
  { value: 'info_incorrecte',    label: 'Info incorrecte'    },
  { value: 'photo_non_conforme', label: 'Photo non conforme' },
];

const iconeDoc = (type) => {
  if (!type) return '📄';
  const t = type.toLowerCase();
  if (t === 'jpeg' || t === 'jpg' || t === 'png') return '🖼️';
  return '📄';
};

const BASE = 'http://localhost:8015';

export default function Dossiers() {
  const [dossiers, setDossiers]         = useState([]);
  const [loading, setLoading]           = useState(true);
  const [search, setSearch]             = useState('');
  const [filterStatut, setFilterStatut] = useState('tous');
  const [selected, setSelected]         = useState(null);
  const [detail, setDetail]             = useState(null);
  const [vue, setVue]                   = useState('liste');
  const [loadingDetail, setLoadingDetail]             = useState(false);
  const [apercu, setApercu]                           = useState(null);
  const [showStatutModal, setShowStatutModal]         = useState(false);
  const [newStatut, setNewStatut]                     = useState('');
  const [noteStatut, setNoteStatut]                   = useState('');
  const [showCorrectionModal, setShowCorrectionModal] = useState(false);
  const [typeCorrection, setTypeCorrection]           = useState('document_manquant');
  const [messageCorrection, setMessageCorrection]     = useState('');
  const [delai, setDelai]                             = useState('5');
  const [successMsg, setSuccessMsg]                   = useState('');

  useEffect(() => { fetchDossiers(); }, []);

  const fetchDossiers = async () => {
    try {
      const data = await getDossiers();
      setDossiers(Array.isArray(data) ? data : []);
    } catch (err) {
      console.error('Erreur:', err);
    } finally {
      setLoading(false);
    }
  };

  const showSuccess = (msg) => {
    setSuccessMsg(msg);
    setTimeout(() => setSuccessMsg(''), 4000);
  };

  const ouvrirDossier = async (d) => {
    setSelected(d);
    setNewStatut(d.statut);
    setNoteStatut('');
    setVue('detail');
    setLoadingDetail(true);
    try {
      const data = await getDossierDetail(d.id);
      setDetail(data);
    } catch (err) {
      console.error('Erreur:', err);
    } finally {
      setLoadingDetail(false);
    }
  };

  const handleValiderDoc = async (docId) => {
    try {
      await validerDocument(selected.id, docId);
      const data = await getDossierDetail(selected.id);
      setDetail(data);
      showSuccess('Document validé !');
    } catch (err) {
      console.error('Erreur:', err);
    }
  };

  const handleRejeterDoc = async (docId) => {
    try {
      await rejeterDocument(selected.id, docId);
      const data = await getDossierDetail(selected.id);
      setDetail(data);
      showSuccess('Document rejeté.');
    } catch (err) {
      console.error('Erreur:', err);
    }
  };

  const sauvegarderStatut = async () => {
    try {
      await updateStatut(selected.id, newStatut, noteStatut);
      setDossiers((prev) => prev.map((d) =>
        d.id === selected.id ? { ...d, statut: newStatut } : d
      ));
      setSelected((prev) => ({ ...prev, statut: newStatut }));
      setShowStatutModal(false);
      showSuccess('Statut mis à jour !');
    } catch (err) {
      console.error('Erreur:', err);
    }
  };

  const envoyerCorrection = async () => {
    try {
      await demanderCorrection({
        citoyen_id: detail?.citoyen?.id,
        demande_id: selected.id,
        message: messageCorrection,
        type_correction: typeCorrection,
        delai_jours: parseInt(delai),
      });
      setShowCorrectionModal(false);
      showSuccess('Demande de correction envoyée !');
    } catch (err) {
      console.error('Erreur:', err);
    }
  };

  const filtered = dossiers.filter((d) => {
    const matchSearch =
      d.citoyen?.toLowerCase().includes(search.toLowerCase()) ||
      d.cin?.toLowerCase().includes(search.toLowerCase()) ||
      d.demarche?.toLowerCase().includes(search.toLowerCase());
    const matchStatut = filterStatut === 'tous' || d.statut === filterStatut;
    return matchSearch && matchStatut;
  });

  const getStatutConfig = (statut) =>
    statutOptions.find((s) => s.value === statut) ||
    { label: statut, color: '#7a9e8a', bg: '#F4F7F5' };

  // ✅ Composant Modal d'aperçu corrigé
  const ModalApercu = () => {
    if (!apercu) return null;
    
    const isImage = apercu.type === 'JPEG' || apercu.type === 'PNG' || apercu.type === 'JPG' || 
                    apercu.type === 'jpg' || apercu.type === 'png' || apercu.type === 'jpeg';
    const isPDF = apercu.type === 'PDF' || apercu.type === 'pdf';
    
    // ✅ Construction correcte de l'URL
    let fichierUrl = null;
    if (apercu.url) {
      if (apercu.url.startsWith('http')) {
        fichierUrl = apercu.url;
      } else if (apercu.url.startsWith('/documents/')) {
        fichierUrl = `http://localhost:8015${apercu.url}`;
      } else if (apercu.url.startsWith('documents/')) {
        fichierUrl = `http://localhost:8015/${apercu.url}`;
      } else if (apercu.url.startsWith('/uploads/')) {
        fichierUrl = `http://localhost:8015${apercu.url}`;
      } else {
        fichierUrl = `http://localhost:8015/documents/${apercu.url.split('/').pop()}`;
      }
    }
    
    return (
      <Modal open={apercu !== null} onClose={() => setApercu(null)} 
        title={apercu.nom || 'Aperçu'} width="700px">
        <div>
          {fichierUrl ? (
            <div className="mb-4">
              {isImage ? (
                <img 
                  src={fichierUrl} 
                  alt={apercu.nom}
                  className="w-full object-contain max-h-96 rounded-xl"
                  onError={(e) => {
                    console.error('Erreur chargement image:', fichierUrl);
                    e.target.style.display = 'none';
                    e.target.parentElement.innerHTML = '<div class="text-center py-10"><p style="color: #8b1a1a">⚠️ Fichier non trouvé</p><p class="text-xs mt-2" style="color: #7a9e8a">Chemin: ' + fichierUrl + '</p></div>';
                  }}
                />
              ) : isPDF ? (
                <iframe
                  src={fichierUrl}
                  className="w-full rounded-xl"
                  style={{ height: '500px', border: 'none' }}
                  title={apercu.nom}
                />
              ) : (
                <div className="text-center py-10">
                  <div style={{ fontSize: '48px' }}>{iconeDoc(apercu.type)}</div>
                  <p className="text-sm mt-2" style={{ color: '#1a2e24' }}>{apercu.nom}</p>
                  <p className="text-xs mt-1" style={{ color: '#7a9e8a' }}>Type: {apercu.type || 'Inconnu'}</p>
                  <p className="text-xs mt-1" style={{ color: '#b3d4c4' }}>Cliquez sur Télécharger pour voir le fichier</p>
                </div>
              )}
              <div className="flex justify-center mt-3 gap-3">
                <a 
                  href={fichierUrl} 
                  target="_blank" 
                  rel="noreferrer"
                  className="inline-flex items-center gap-2 px-4 py-2 rounded-lg text-xs font-medium text-white"
                  style={{ background: '#005C39' }}
                >
                  📥 Télécharger
                </a>
              </div>
            </div>
          ) : (
            <div className="w-full h-48 rounded-xl flex flex-col items-center justify-center mb-4"
              style={{ background: '#F4F7F5', border: '2px dashed #e0ede7' }}>
              <div style={{ fontSize: '48px' }}>{iconeDoc(apercu.type)}</div>
              <p className="text-sm font-medium mt-3" style={{ color: '#1a2e24' }}>{apercu.nom}</p>
              <p className="text-xs mt-1" style={{ color: '#7a9e8a' }}>Aucun fichier uploadé</p>
              <p className="text-xs mt-1" style={{ color: '#b3d4c4' }}>URL: {apercu.url || 'Non définie'}</p>
            </div>
          )}
          <div className="flex justify-center mt-4">
            <Btn variant="secondary" onClick={() => setApercu(null)}>Fermer</Btn>
          </div>
        </div>
      </Modal>
    );
  };

  if (loading) {
    return (
      <PageWrapper>
        <div className="flex items-center justify-center py-20">
          <div className="w-10 h-10 rounded-full border-4 animate-spin mx-auto"
            style={{ borderColor: '#005C39', borderTopColor: 'transparent' }} />
        </div>
      </PageWrapper>
    );
  }

  if (vue === 'liste') {
    return (
      <PageWrapper>
        {successMsg && (
          <div className="flex items-center gap-2 p-3 rounded-xl text-sm"
            style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
            <CheckCircle size={15} /> {successMsg}
          </div>
        )}

        <div className="card p-4 flex flex-col sm:flex-row gap-3">
          <div className="flex-1 flex items-center gap-2 px-3 py-2 rounded-xl"
            style={{ background: '#F4F7F5' }}>
            <Search size={15} style={{ color: '#7a9e8a' }} />
            <input type="text" placeholder="Rechercher..."
              value={search} onChange={(e) => setSearch(e.target.value)}
              className="bg-transparent text-sm w-full outline-none"
              style={{ color: '#1a2e24' }} />
          </div>
          <div className="flex items-center gap-2">
            <Filter size={15} style={{ color: '#7a9e8a' }} />
            <select value={filterStatut} onChange={(e) => setFilterStatut(e.target.value)}
              className="text-sm rounded-xl px-3 py-2 border outline-none"
              style={{ borderColor: '#e0ede7', color: '#005C39' }}>
              <option value="tous">Tous</option>
              {statutOptions.map((s) => (
                <option key={s.value} value={s.value}>{s.label}</option>
              ))}
            </select>
          </div>
        </div>

        <div className="grid grid-cols-3 sm:grid-cols-5 gap-3">
          {[
            { label: 'Total',         value: dossiers.length, color: '#005C39' },
            { label: 'En attente',    value: dossiers.filter((d) => d.statut === 'EN_ATTENTE').length, color: '#92630a' },
            { label: 'Incomplets',    value: dossiers.filter((d) => d.statut === 'DOCUMENTS_EN_ATTENTE').length, color: '#7a5500' },
            { label: 'En traitement', value: dossiers.filter((d) => d.statut === 'EN_COURS').length, color: '#0d4c82' },
            { label: 'Approuvés',     value: dossiers.filter((d) => d.statut === 'ACCEPTEE').length, color: '#155724' },
          ].map((s) => (
            <div key={s.label} className="card p-3 text-center">
              <p className="text-xl font-semibold" style={{ color: s.color }}>{s.value}</p>
              <p className="text-xs mt-0.5" style={{ color: '#7a9e8a' }}>{s.label}</p>
            </div>
          ))}
        </div>

        <div className="card p-0 overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead style={{ background: '#F4F7F5', borderBottom: '1px solid #e0ede7' }}>
                <tr>
                  {['Citoyen', 'CIN', 'Démarche', 'Date', 'Documents', 'Statut', 'Actions'].map((h) => (
                    <th key={h} className="text-left px-5 py-3 text-xs font-semibold"
                      style={{ color: '#7a9e8a' }}>{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {filtered.map((d) => {
                  const conf = getStatutConfig(d.statut);
                  return (
                    <tr key={d.id} style={{ borderBottom: '1px solid #F4F7F5' }}>
                      <td className="px-5 py-4">
                        <div className="flex items-center gap-2.5">
                          <div className="w-8 h-8 rounded-lg flex items-center justify-center text-xs font-bold"
                            style={{ background: '#e0ede7', color: '#005C39' }}>
                            {d.citoyen?.split(' ').map((n) => n[0]).join('').slice(0, 2)}
                          </div>
                          <span className="text-sm font-medium" style={{ color: '#1a2e24' }}>
                            {d.citoyen}
                          </span>
                        </div>
                      </td>
                      <td className="px-5 py-4 text-xs" style={{ color: '#7a9e8a' }}>{d.cin}</td>
                      <td className="px-5 py-4 text-xs" style={{ color: '#1a2e24' }}>{d.demarche}</td>
                      <td className="px-5 py-4 text-xs" style={{ color: '#7a9e8a' }}>
                        {d.date_creation?.slice(0, 10)}
                      </td>
                      <td className="px-5 py-4 text-xs" style={{ color: '#7a9e8a' }}>
                        {d.documents_valides}/{d.nb_documents}
                      </td>
                      <td className="px-5 py-4">
                        <span className="px-2 py-0.5 rounded-full text-xs font-medium"
                          style={{ background: conf.bg, color: conf.color }}>
                          {conf.label}
                        </span>
                      </td>
                      <td className="px-5 py-4">
                        <BtnGold size="sm" icon={Eye} onClick={() => ouvrirDossier(d)}>
                          Voir
                        </BtnGold>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
            {filtered.length === 0 && (
              <div className="text-center py-12">
                <FolderOpen size={32} className="mx-auto mb-3" style={{ color: '#b3d4c4' }} />
                <p className="text-sm" style={{ color: '#7a9e8a' }}>Aucun dossier trouvé</p>
              </div>
            )}
          </div>
        </div>
      </PageWrapper>
    );
  }

  return (
    <PageWrapper>
      {successMsg && (
        <div className="flex items-center gap-2 p-3 rounded-xl text-sm"
          style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
          <CheckCircle size={15} /> {successMsg}
        </div>
      )}

      <button onClick={() => setVue('liste')}
        className="flex items-center gap-2 text-sm font-medium hover:opacity-70"
        style={{ color: '#005C39' }}>
        <ChevronLeft size={18} /> Retour à la liste
      </button>

      <div className="card p-5">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="flex items-center gap-4">
            <div className="w-14 h-14 rounded-2xl flex items-center justify-center text-lg font-bold"
              style={{ background: '#e0ede7', color: '#005C39' }}>
              {selected?.citoyen?.split(' ').map((n) => n[0]).join('').slice(0, 2)}
            </div>
            <div>
              <h2 className="text-lg font-semibold" style={{ color: '#005C39' }}>
                {selected?.citoyen}
              </h2>
              <p className="text-sm" style={{ color: '#7a9e8a' }}>
                {selected?.demarche} · {selected?.cin}
              </p>
              <p className="text-xs mt-0.5" style={{ color: '#7a9e8a' }}>
                Dossier #{selected?.numero_dossier}
              </p>
            </div>
          </div>
          <div className="flex items-center gap-2 flex-wrap">
            <span className="px-2 py-0.5 rounded-full text-xs font-medium"
              style={{
                background: getStatutConfig(selected?.statut).bg,
                color: getStatutConfig(selected?.statut).color,
              }}>
              {getStatutConfig(selected?.statut).label}
            </span>
            <Btn icon={RefreshCw} onClick={() => setShowStatutModal(true)}
              variant="secondary" size="sm">
              Mettre à jour statut
            </Btn>
            <BtnGold icon={MessageSquareWarning}
              onClick={() => setShowCorrectionModal(true)} size="sm">
              Demander correction
            </BtnGold>
          </div>
        </div>
      </div>

      {loadingDetail ? (
        <div className="card p-12 text-center">
          <div className="w-8 h-8 rounded-full border-4 animate-spin mx-auto"
            style={{ borderColor: '#005C39', borderTopColor: 'transparent' }} />
        </div>
      ) : (
        <div className="card p-5">
          <h3 className="font-semibold text-base mb-4" style={{ color: '#005C39' }}>
            Documents soumis ({detail?.documents?.length || 0})
          </h3>
          {detail?.documents?.length === 0 ? (
            <p className="text-sm text-center py-6" style={{ color: '#7a9e8a' }}>
              Aucun document soumis
            </p>
          ) : (
            <div className="space-y-3">
              {detail?.documents?.map((doc) => (
                <div key={doc.id} className="rounded-xl p-4 transition-all"
                  style={{
                    background: doc.valide ? '#eaf6ef' : '#fef0f0',
                    border: '1px solid ' + (doc.valide ? '#b3d4c4' : '#f7c1c1'),
                  }}>
                  <div className="flex items-center justify-between gap-3 flex-wrap">
                    <div className="flex items-center gap-3">
                      {doc.valide
                        ? <FileCheck size={18} style={{ color: '#155724' }} />
                        : <FileX size={18} style={{ color: '#8b1a1a' }} />
                      }
                      <div>
                        <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>{doc.nom}</p>
                        <p className="text-xs" style={{ color: '#7a9e8a' }}>{doc.type}</p>
                      </div>
                    </div>
                    <div className="flex items-center gap-2 flex-wrap">
                      <button onClick={() => setApercu(doc)}
                        className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs border"
                        style={{ background: 'white', color: '#7a9e8a', borderColor: '#e0ede7' }}>
                        👁 Aperçu
                      </button>
                      {!doc.valide && (
                        <Btn size="sm" icon={FileCheck} onClick={() => handleValiderDoc(doc.id)}>
                          Valider
                        </Btn>
                      )}
                      {doc.valide && (
                        <Btn size="sm" variant="danger" icon={FileX}
                          onClick={() => handleRejeterDoc(doc.id)}>
                          Rejeter
                        </Btn>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
          {detail?.historique?.length > 0 && (
            <div className="mt-5 pt-5 border-t" style={{ borderColor: '#e0ede7' }}>
              <h4 className="text-xs font-semibold mb-3 uppercase" style={{ color: '#005C39' }}>
                Historique
              </h4>
              <div className="space-y-2">
                {detail.historique.map((h, i) => (
                  <div key={i} className="flex items-center gap-3 text-xs"
                    style={{ color: '#7a9e8a' }}>
                    <span>{h.date?.slice(0, 10)}</span>
                    <span>→</span>
                    <span style={{ color: '#005C39', fontWeight: '600' }}>
                      {detail?.citoyen?.nom}
                    </span>
                    <span>→</span>
                    <span style={{ color: '#1a2e24' }}>{h.label}</span>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}

      <ModalApercu />

      <Modal open={showStatutModal} onClose={() => setShowStatutModal(false)}
        title="Mettre à jour le statut" width="480px">
        <div className="space-y-4">
          <div className="grid grid-cols-2 gap-2">
            {statutOptions.map((opt) => (
              <button key={opt.value} onClick={() => setNewStatut(opt.value)}
                className="flex items-center gap-2 px-3 py-2.5 rounded-xl text-xs font-medium border"
                style={{
                  background:  newStatut === opt.value ? opt.color : opt.bg,
                  color:       newStatut === opt.value ? 'white'   : opt.color,
                  borderColor: opt.color,
                }}>
                {newStatut === opt.value && <CheckCircle size={11} />}
                {opt.label}
              </button>
            ))}
          </div>
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Note
            </label>
            <input type="text" value={noteStatut}
              onChange={(e) => setNoteStatut(e.target.value)}
              placeholder="Note optionnelle..."
              className="w-full text-sm px-3 py-2 rounded-xl border outline-none"
              style={{ borderColor: '#e0ede7' }} />
          </div>
          <div className="flex gap-3 justify-end">
            <Btn variant="secondary" onClick={() => setShowStatutModal(false)}>Annuler</Btn>
            <BtnGold onClick={sauvegarderStatut} icon={Save}>Enregistrer</BtnGold>
          </div>
        </div>
      </Modal>

      <Modal open={showCorrectionModal} onClose={() => setShowCorrectionModal(false)}
        title="Demande de correction" width="520px">
        <div className="space-y-4">
          <div className="grid grid-cols-2 gap-2">
            {typesCorrection.map((t) => (
              <button key={t.value} onClick={() => setTypeCorrection(t.value)}
                className="px-3 py-2 rounded-xl text-xs font-medium border transition-all"
                style={{
                  background:  typeCorrection === t.value ? '#005C39' : 'white',
                  color:       typeCorrection === t.value ? 'white'   : '#7a9e8a',
                  borderColor: typeCorrection === t.value ? '#005C39' : '#e0ede7',
                }}>
                {t.label}
              </button>
            ))}
          </div>
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Message au citoyen
            </label>
            <textarea value={messageCorrection}
              onChange={(e) => setMessageCorrection(e.target.value)}
              rows={3} placeholder="Expliquez ce qui doit être corrigé..."
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none resize-none"
              style={{ borderColor: '#e0ede7' }} />
          </div>
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Délai accordé
            </label>
            <div className="flex gap-2">
              {['3', '5', '7', '10', '15'].map((d) => (
                <button key={d} onClick={() => setDelai(d)}
                  className="px-3 py-1.5 rounded-lg text-xs font-medium border"
                  style={{
                    background:  delai === d ? '#C5A059' : 'white',
                    color:       delai === d ? 'white'   : '#7a9e8a',
                    borderColor: delai === d ? '#C5A059' : '#e0ede7',
                  }}>
                  {d}j
                </button>
              ))}
            </div>
          </div>
          <div className="flex gap-3 justify-end">
            <Btn variant="secondary" onClick={() => setShowCorrectionModal(false)}>Annuler</Btn>
            <BtnGold onClick={envoyerCorrection} icon={Send}>Envoyer</BtnGold>
          </div>
        </div>
      </Modal>

    </PageWrapper>
  );
}