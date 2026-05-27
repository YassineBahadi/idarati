import { useState } from 'react';
import {
  FolderOpen, Search, Eye, FileCheck, FileX,
  Filter, RefreshCw, CheckCircle, AlertCircle,
  MessageSquareWarning, ChevronLeft, Save, Send
} from 'lucide-react';
import { dossiers as dossiersInit } from '../data/mockData';
import { Badge, PageWrapper, Btn, BtnGold, Modal } from '../components/ui/index';

const statutOptions = [
  { value: 'en_attente',    label: 'En attente',    color: '#92630a', bg: '#fff8e1' },
  { value: 'en_traitement', label: 'En traitement', color: '#0d4c82', bg: '#e8f4fd' },
  { value: 'incomplet',     label: 'Incomplet',     color: '#7a5500', bg: '#fff8e1' },
  { value: 'approuve',      label: 'Approuvé',      color: '#155724', bg: '#eaf6ef' },
  { value: 'rejete',        label: 'Rejeté',        color: '#8b1a1a', bg: '#fef0f0' },
];

const typesCorrection = [
  { value: 'document_manquant',  label: 'Document manquant'  },
  { value: 'document_invalide',  label: 'Document invalide'  },
  { value: 'info_incorrecte',    label: 'Info incorrecte'    },
  { value: 'photo_non_conforme', label: 'Photo non conforme' },
];

const iconeDoc = (type) => {
  if (type === 'photo')      return '🖼️';
  if (type === 'identite')   return '🪪';
  if (type === 'naissance')  return '📋';
  if (type === 'residence')  return '🏠';
  if (type === 'declaration')return '📝';
  if (type === 'scolarite')  return '🎓';
  return '📄';
};

export default function Dossiers() {
  const [dossiers, setDossiers]             = useState(dossiersInit);
  const [search, setSearch]                 = useState('');
  const [filterStatut, setFilterStatut]     = useState('tous');
  const [selected, setSelected]             = useState(null);
  const [vue, setVue]                       = useState('liste');
  const [apercu, setApercu]                 = useState(null);
  const [showStatutModal, setShowStatutModal]         = useState(false);
  const [newStatut, setNewStatut]                     = useState('');
  const [noteStatut, setNoteStatut]                   = useState('');
  const [showCorrectionModal, setShowCorrectionModal] = useState(false);
  const [typeCorrection, setTypeCorrection]           = useState('document_manquant');
  const [docsManquants, setDocsManquants]             = useState([]);
  const [messageCorrection, setMessageCorrection]     = useState('');
  const [delai, setDelai]                             = useState('5');
  const [successMsg, setSuccessMsg]                   = useState('');

  const [docStatuts, setDocStatuts] = useState(() => {
    const init = {};
    dossiersInit.forEach((d) =>
      d.documents.forEach((doc, i) => {
        init[`${d.id}-${i}`] = doc.valide ? 'valide' : 'a_verifier';
      })
    );
    return init;
  });

  const showSuccess = (msg) => {
    setSuccessMsg(msg);
    setTimeout(() => setSuccessMsg(''), 4000);
  };

  const filtered = dossiers.filter((d) => {
    const matchSearch =
      d.citoyen.toLowerCase().includes(search.toLowerCase()) ||
      d.cin.toLowerCase().includes(search.toLowerCase()) ||
      d.demarche.toLowerCase().includes(search.toLowerCase());
    const matchStatut = filterStatut === 'tous' || d.statut === filterStatut;
    return matchSearch && matchStatut;
  });

  const ouvrirDossier = (d) => {
    setSelected(d);
    setNewStatut(d.statut);
    setNoteStatut(d.notes || '');
    setDocsManquants([]);
    setVue('detail');
  };

  const setDocStatut = (dossierId, idx, statut) => {
    setDocStatuts((prev) => ({ ...prev, [`${dossierId}-${idx}`]: statut }));
  };

  const tousValides = selected
    ? selected.documents.every((_, i) => docStatuts[`${selected.id}-${i}`] === 'valide')
    : false;

  const hasInvalide = selected
    ? selected.documents.some((_, i) => docStatuts[`${selected.id}-${i}`] === 'rejete')
    : false;

  const sauvegarderStatut = () => {
    setDossiers((prev) =>
      prev.map((d) => d.id === selected.id ? { ...d, statut: newStatut, notes: noteStatut } : d)
    );
    setSelected((prev) => ({ ...prev, statut: newStatut, notes: noteStatut }));
    setShowStatutModal(false);
    showSuccess(`Statut de ${selected.citoyen} mis à jour : ${newStatut}`);
  };

  const envoyerCorrection = () => {
    setDossiers((prev) =>
      prev.map((d) => d.id === selected.id ? { ...d, statut: 'incomplet' } : d)
    );
    setSelected((prev) => ({ ...prev, statut: 'incomplet' }));
    setShowCorrectionModal(false);
    showSuccess(`Demande de correction envoyée à ${selected.citoyen}`);
  };

  const toggleDoc = (doc) => {
    setDocsManquants((prev) =>
      prev.includes(doc) ? prev.filter((d) => d !== doc) : [...prev, doc]
    );
  };

  // ==============================
  // VUE LISTE
  // ==============================
  if (vue === 'liste') {
    return (
      <PageWrapper>
        {successMsg && (
          <div className="flex items-center gap-2 p-3 rounded-xl text-sm animate-fade-in"
            style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
            <CheckCircle size={15} /> {successMsg}
          </div>
        )}

        <div className="card p-4 flex flex-col sm:flex-row gap-3">
          <div className="flex-1 flex items-center gap-2 px-3 py-2 rounded-xl" style={{ background: '#F4F7F5' }}>
            <Search size={15} style={{ color: '#7a9e8a' }} />
            <input
              type="text"
              placeholder="Rechercher par nom, CIN, démarche..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="bg-transparent text-sm w-full outline-none"
              style={{ color: '#1a2e24' }}
            />
          </div>
          <div className="flex items-center gap-2">
            <Filter size={15} style={{ color: '#7a9e8a' }} />
            <select
              value={filterStatut}
              onChange={(e) => setFilterStatut(e.target.value)}
              className="text-sm rounded-xl px-3 py-2 border outline-none"
              style={{ borderColor: '#e0ede7', color: '#005C39' }}
            >
              <option value="tous">Tous</option>
              {statutOptions.map((s) => (
                <option key={s.value} value={s.value}>{s.label}</option>
              ))}
            </select>
          </div>
        </div>

        <div className="grid grid-cols-3 sm:grid-cols-5 gap-3">
          {[
            { label: 'Total',         value: dossiers.length,                                             color: '#005C39' },
            { label: 'En attente',    value: dossiers.filter((d) => d.statut === 'en_attente').length,    color: '#92630a' },
            { label: 'Incomplets',    value: dossiers.filter((d) => d.statut === 'incomplet').length,     color: '#7a5500' },
            { label: 'En traitement', value: dossiers.filter((d) => d.statut === 'en_traitement').length, color: '#0d4c82' },
            { label: 'Approuvés',     value: dossiers.filter((d) => d.statut === 'approuve').length,      color: '#155724' },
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
                  {['Citoyen', 'CIN', 'Démarche', 'Date dépôt', 'Documents', 'Statut', 'Actions'].map((h) => (
                    <th key={h} className="text-left px-5 py-3 text-xs font-semibold" style={{ color: '#7a9e8a' }}>{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {filtered.map((d) => {
                  const docsValides = d.documents.filter((_, i) => docStatuts[`${d.id}-${i}`] === 'valide').length;
                  return (
                    <tr key={d.id} className="table-row" style={{ borderBottom: '1px solid #F4F7F5' }}>
                      <td className="px-5 py-4">
                        <div className="flex items-center gap-2.5">
                          <div className="w-8 h-8 rounded-lg flex items-center justify-center text-xs font-bold flex-shrink-0"
                            style={{ background: '#e0ede7', color: '#005C39' }}>
                            {d.citoyen.split(' ').map((n) => n[0]).join('').slice(0, 2)}
                          </div>
                          <span className="text-sm font-medium" style={{ color: '#1a2e24' }}>{d.citoyen}</span>
                        </div>
                      </td>
                      <td className="px-5 py-4 text-xs" style={{ color: '#7a9e8a' }}>{d.cin}</td>
                      <td className="px-5 py-4 text-xs" style={{ color: '#1a2e24' }}>{d.demarche}</td>
                      <td className="px-5 py-4 text-xs" style={{ color: '#7a9e8a' }}>{d.dateDepot}</td>
                      <td className="px-5 py-4">
                        <div className="flex items-center gap-1.5">
                          <div className="h-1.5 rounded-full overflow-hidden" style={{ background: '#e0ede7', width: '60px' }}>
                            <div className="h-full rounded-full transition-all"
                              style={{
                                width: `${(docsValides / d.documents.length) * 100}%`,
                                background: docsValides === d.documents.length ? '#005C39' : '#C5A059',
                              }} />
                          </div>
                          <span className="text-xs" style={{ color: '#7a9e8a' }}>{docsValides}/{d.documents.length}</span>
                        </div>
                      </td>
                      <td className="px-5 py-4"><Badge statut={d.statut} /></td>
                      <td className="px-5 py-4">
                        <BtnGold size="sm" icon={Eye} onClick={() => ouvrirDossier(d)}>
                          Voir dossier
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

  // ==============================
  // VUE DÉTAIL DOSSIER
  // ==============================
  return (
    <PageWrapper>
      {successMsg && (
        <div className="flex items-center gap-2 p-3 rounded-xl text-sm animate-fade-in"
          style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
          <CheckCircle size={15} /> {successMsg}
        </div>
      )}

      {/* Bouton retour */}
      <button
        onClick={() => setVue('liste')}
        className="flex items-center gap-2 text-sm font-medium hover:opacity-70 transition-opacity"
        style={{ color: '#005C39' }}
      >
        <ChevronLeft size={18} /> Retour à la liste
      </button>

      {/* En-tête dossier */}
      <div className="card p-5">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="flex items-center gap-4">
            <div className="w-14 h-14 rounded-2xl flex items-center justify-center text-lg font-bold flex-shrink-0"
              style={{ background: '#e0ede7', color: '#005C39' }}>
              {selected.citoyen.split(' ').map((n) => n[0]).join('').slice(0, 2)}
            </div>
            <div>
              <h2 className="text-lg font-semibold" style={{ color: '#005C39' }}>{selected.citoyen}</h2>
              <p className="text-sm" style={{ color: '#7a9e8a' }}>{selected.demarche} · {selected.cin}</p>
              <p className="text-xs mt-0.5" style={{ color: '#7a9e8a' }}>Déposé le {selected.dateDepot}</p>
            </div>
          </div>
          <div className="flex items-center gap-2 flex-wrap">
            <Badge statut={selected.statut} />
            <Btn icon={RefreshCw} onClick={() => setShowStatutModal(true)} variant="secondary" size="sm">
              Mettre à jour statut
            </Btn>
            {hasInvalide && (
              <BtnGold icon={MessageSquareWarning} onClick={() => setShowCorrectionModal(true)} size="sm">
                Demander correction
              </BtnGold>
            )}
          </div>
        </div>
        {selected.notes && (
          <div className="mt-4 p-3 rounded-xl text-xs"
            style={{ background: '#fff8e1', border: '1px solid #f7c1c1', color: '#7a5500' }}>
            ⚠ {selected.notes}
          </div>
        )}
      </div>

      {/* Documents */}
      <div className="card p-5">
        <div className="flex items-center justify-between mb-4">
          <h3 className="font-semibold text-base" style={{ color: '#005C39' }}>
            Documents soumis ({selected.documents.length})
          </h3>
          {!tousValides && (
            <Btn size="sm" icon={CheckCircle} onClick={() => {
              const updated = { ...docStatuts };
              selected.documents.forEach((_, i) => { updated[`${selected.id}-${i}`] = 'valide'; });
              setDocStatuts(updated);
              showSuccess('Tous les documents validés !');
            }}>
              Tout valider
            </Btn>
          )}
        </div>

        {/* Barre progression */}
        <div className="mb-5">
          <div className="flex items-center justify-between text-xs mb-1.5" style={{ color: '#7a9e8a' }}>
            <span>Progression</span>
            <span>
              {selected.documents.filter((_, i) => docStatuts[`${selected.id}-${i}`] === 'valide').length}
              /{selected.documents.length} validés
            </span>
          </div>
          <div className="h-2 rounded-full overflow-hidden" style={{ background: '#e0ede7' }}>
            <div className="h-full rounded-full transition-all duration-500"
              style={{
                width: `${(selected.documents.filter((_, i) =>
                  docStatuts[`${selected.id}-${i}`] === 'valide').length / selected.documents.length) * 100}%`,
                background: tousValides ? '#005C39' : '#C5A059',
              }}
            />
          </div>
        </div>

        <div className="space-y-3">
          {selected.documents.map((doc, i) => {
            const key    = `${selected.id}-${i}`;
            const statut = docStatuts[key] || 'a_verifier';
            return (
              <div key={i} className="rounded-xl p-4 transition-all"
                style={{
                  background: statut === 'valide' ? '#eaf6ef' : statut === 'rejete' ? '#fef0f0' : '#F4F7F5',
                  border: `1px solid ${statut === 'valide' ? '#b3d4c4' : statut === 'rejete' ? '#f7c1c1' : '#e0ede7'}`,
                }}>
                <div className="flex items-center justify-between gap-3 flex-wrap">
                  {/* Info document */}
                  <div className="flex items-center gap-3">
                    {statut === 'valide'
                      ? <FileCheck size={18} style={{ color: '#155724' }} />
                      : statut === 'rejete'
                      ? <FileX size={18} style={{ color: '#8b1a1a' }} />
                      : <AlertCircle size={18} style={{ color: '#92630a' }} />
                    }
                    <div>
                      <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>{doc.nom}</p>
                      <p className="text-xs capitalize" style={{ color: '#7a9e8a' }}>{doc.type}</p>
                    </div>
                  </div>

                  {/* Actions */}
                  <div className="flex items-center gap-2 flex-wrap">
                    {/* BOUTON APERÇU */}
                    <button
                      onClick={() => setApercu({ nom: doc.nom, type: doc.type })}
                      className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs border transition-all hover:bg-gray-50"
                      style={{ background: 'white', color: '#7a9e8a', borderColor: '#e0ede7' }}
                    >
                      👁 Aperçu
                    </button>

                    {statut !== 'valide' && (
                      <Btn size="sm" icon={FileCheck} onClick={() => setDocStatut(selected.id, i, 'valide')}>
                        Valider
                      </Btn>
                    )}
                    {statut !== 'rejete' && (
                      <Btn size="sm" variant="danger" icon={FileX} onClick={() => setDocStatut(selected.id, i, 'rejete')}>
                        Rejeter
                      </Btn>
                    )}
                    {statut !== 'a_verifier' && (
                      <Btn size="sm" variant="ghost" onClick={() => setDocStatut(selected.id, i, 'a_verifier')}>
                        Réinitialiser
                      </Btn>
                    )}
                  </div>
                </div>
              </div>
            );
          })}
        </div>

        {hasInvalide && (
          <div className="mt-4 pt-4 border-t flex justify-end" style={{ borderColor: '#e0ede7' }}>
            <BtnGold icon={MessageSquareWarning} onClick={() => setShowCorrectionModal(true)}>
              Demander correction au citoyen
            </BtnGold>
          </div>
        )}
      </div>

      {/* ---- MODAL APERÇU DOCUMENT ---- */}
      <Modal
        open={apercu !== null}
        onClose={() => setApercu(null)}
        title={apercu?.nom || 'Aperçu document'}
        width="500px"
      >
        {apercu && (
          <div>
            <div className="w-full h-56 rounded-xl flex flex-col items-center justify-center mb-4"
              style={{ background: '#F4F7F5', border: '2px dashed #e0ede7' }}>
              <span style={{ fontSize: '56px' }}>{iconeDoc(apercu.type)}</span>
              <p className="text-sm font-medium mt-3" style={{ color: '#1a2e24' }}>{apercu.nom}</p>
              <p className="text-xs mt-1 text-center px-4" style={{ color: '#7a9e8a' }}>
                Aperçu simulé — connectez le backend pour afficher le vrai fichier
              </p>
            </div>
            <div className="grid grid-cols-2 gap-3 mb-4 text-xs">
              <div className="p-3 rounded-xl" style={{ background: '#F4F7F5' }}>
                <p style={{ color: '#7a9e8a' }}>Type</p>
                <p className="font-medium capitalize mt-0.5" style={{ color: '#1a2e24' }}>{apercu.type}</p>
              </div>
              <div className="p-3 rounded-xl" style={{ background: '#F4F7F5' }}>
                <p style={{ color: '#7a9e8a' }}>Document</p>
                <p className="font-medium mt-0.5" style={{ color: '#1a2e24' }}>{apercu.nom}</p>
              </div>
            </div>
            <div className="flex gap-2 justify-center">
              <Btn variant="secondary" onClick={() => setApercu(null)}>Fermer</Btn>
            </div>
          </div>
        )}
      </Modal>

      {/* ---- MODAL STATUT ---- */}
      <Modal open={showStatutModal} onClose={() => setShowStatutModal(false)}
        title="Mettre à jour le statut" width="480px">
        <div className="space-y-4">
          <div className="p-3 rounded-xl text-sm" style={{ background: '#F4F7F5' }}>
            <p className="font-medium" style={{ color: '#1a2e24' }}>{selected?.citoyen}</p>
            <p style={{ color: '#7a9e8a' }}>{selected?.demarche}</p>
          </div>
          <div>
            <label className="block text-xs font-medium mb-2" style={{ color: '#005C39' }}>Nouveau statut</label>
            <div className="grid grid-cols-2 gap-2">
              {statutOptions.map((opt) => (
                <button key={opt.value} onClick={() => setNewStatut(opt.value)}
                  className="flex items-center gap-2 px-3 py-2.5 rounded-xl text-xs font-medium transition-all border"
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
          </div>
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>Note (optionnel)</label>
            <input type="text" value={noteStatut}
              onChange={(e) => setNoteStatut(e.target.value)}
              placeholder="Ajouter une note..."
              className="w-full text-sm px-3 py-2 rounded-xl border outline-none"
              style={{ borderColor: '#e0ede7' }}
            />
          </div>
          <div className="flex gap-3 justify-end">
            <Btn variant="secondary" onClick={() => setShowStatutModal(false)}>Annuler</Btn>
            <BtnGold onClick={sauvegarderStatut} icon={Save}>Enregistrer</BtnGold>
          </div>
        </div>
      </Modal>

      {/* ---- MODAL CORRECTION ---- */}
      <Modal open={showCorrectionModal} onClose={() => setShowCorrectionModal(false)}
        title="Demande de correction" width="520px">
        <div className="space-y-4">
          <div className="p-3 rounded-xl text-sm" style={{ background: '#F4F7F5' }}>
            <p className="font-medium" style={{ color: '#1a2e24' }}>{selected?.citoyen}</p>
            <p style={{ color: '#7a9e8a' }}>{selected?.demarche}</p>
          </div>
          <div>
            <label className="block text-xs font-medium mb-2" style={{ color: '#005C39' }}>Type de correction</label>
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
          </div>
          <div>
            <label className="block text-xs font-medium mb-2" style={{ color: '#005C39' }}>Documents concernés</label>
            <div className="flex flex-wrap gap-2">
              {selected?.documents.map((doc, i) => {
                const statut = docStatuts[`${selected.id}-${i}`];
                if (statut !== 'rejete') return null;
                return (
                  <button key={i} onClick={() => toggleDoc(doc.nom)}
                    className="px-3 py-1.5 rounded-lg text-xs border transition-all"
                    style={{
                      background:  docsManquants.includes(doc.nom) ? '#005C39' : '#fef0f0',
                      color:       docsManquants.includes(doc.nom) ? 'white'   : '#8b1a1a',
                      borderColor: docsManquants.includes(doc.nom) ? '#005C39' : '#f7c1c1',
                    }}>
                    {doc.nom}
                  </button>
                );
              })}
            </div>
          </div>
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>Message au citoyen</label>
            <textarea value={messageCorrection}
              onChange={(e) => setMessageCorrection(e.target.value)}
              rows={3}
              placeholder={`Bonjour ${selected?.citoyen}, votre dossier nécessite des corrections...`}
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none resize-none"
              style={{ borderColor: '#e0ede7' }}
            />
          </div>
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>Délai accordé</label>
            <div className="flex gap-2">
              {['3', '5', '7', '10', '15'].map((d) => (
                <button key={d} onClick={() => setDelai(d)}
                  className="px-3 py-1.5 rounded-lg text-xs font-medium border transition-all"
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
            <BtnGold onClick={envoyerCorrection} icon={Send}>Envoyer la demande</BtnGold>
          </div>
        </div>
      </Modal>
    </PageWrapper>
  );
}