import { useState } from 'react';
import { MessageSquareWarning, Send, CheckCircle, Clock, FileX, AlertTriangle } from 'lucide-react';
import { dossiers } from '../data/mockData';
import { PageWrapper, Btn, BtnGold, Modal } from '../components/ui';

const typesCorrection = [
  { value: 'document_manquant',  label: 'Document manquant',  icon: FileX,            color: '#92630a', bg: '#fff8e1' },
  { value: 'document_invalide',  label: 'Document invalide',  icon: AlertTriangle,    color: '#8b1a1a', bg: '#fef0f0' },
  { value: 'info_incorrecte',    label: 'Info incorrecte',    icon: MessageSquareWarning, color: '#0d4c82', bg: '#e8f4fd' },
  { value: 'photo_non_conforme', label: 'Photo non conforme', icon: FileX,            color: '#5a0080', bg: '#f3e8ff' },
];

const documentsParDemarche = {
  'Renouvellement CIN':   ['Ancienne CIN', 'Photo d\'identité x2', 'Certificat de résidence'],
  '1ère demande CIN':     ['Acte de naissance', 'Photo d\'identité x4', 'Certificat de résidence', 'Formulaire signé'],
  'Perte CIN':            ['Déclaration de perte', 'Photo d\'identité x2', 'Certificat de résidence'],
  'Correction CIN':       ['Acte de naissance', 'Justificatif de correction'],
};

export default function Corrections() {
  const [historique, setHistorique] = useState([]);
  const [showModal, setShowModal] = useState(false);
  const [form, setForm] = useState({
    dossier: '',
    typeCorrection: 'document_manquant',
    documentsManquants: [],
    messageLibre: '',
    delai: '5',
  });
  const [successMsg, setSuccessMsg] = useState('');

  const dossierSelectionne = dossiers.find((d) => d.id === form.dossier);
  const docsDisponibles = dossierSelectionne
    ? documentsParDemarche[dossierSelectionne.demarche] || []
    : [];

  const toggleDoc = (doc) => {
    setForm((f) => ({
      ...f,
      documentsManquants: f.documentsManquants.includes(doc)
        ? f.documentsManquants.filter((d) => d !== doc)
        : [...f.documentsManquants, doc],
    }));
  };

  const envoyer = () => {
    if (!form.dossier) return;
    const nouvelle = {
      id: `COR${Date.now()}`,
      citoyen: dossierSelectionne.citoyen,
      cin: dossierSelectionne.cin,
      demarche: dossierSelectionne.demarche,
      typeCorrection: form.typeCorrection,
      documentsManquants: form.documentsManquants,
      messageLibre: form.messageLibre,
      delai: form.delai,
      date: new Date().toLocaleString('fr-FR'),
      statut: 'envoyee',
    };
    setHistorique((prev) => [nouvelle, ...prev]);
    setSuccessMsg(`Demande de correction envoyée à ${dossierSelectionne.citoyen}.`);
    setShowModal(false);
    setForm({ dossier: '', typeCorrection: 'document_manquant', documentsManquants: [], messageLibre: '', delai: '5' });
    setTimeout(() => setSuccessMsg(''), 4000);
  };

  const getTypeConf = (type) => typesCorrection.find((t) => t.value === type) || typesCorrection[0];

  return (
    <PageWrapper>
      {successMsg && (
        <div className="flex items-center gap-2 p-3 rounded-xl animate-fade-in text-sm"
          style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
          <CheckCircle size={15} /> {successMsg}
        </div>
      )}

      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xl font-semibold" style={{ color: '#005C39', fontFamily: "'Playfair Display', serif" }}>
            Demandes de correction
          </h2>
          <p className="text-sm mt-0.5" style={{ color: '#7a9e8a' }}>
            Demandez aux citoyens de corriger leurs dossiers incomplets
          </p>
        </div>
        <BtnGold onClick={() => setShowModal(true)} icon={MessageSquareWarning}>
          Nouvelle demande
        </BtnGold>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
        {[
          { label: 'Total envoyées', value: historique.length, color: '#005C39', bg: '#eaf6ef' },
          { label: 'En attente réponse', value: historique.filter((h) => h.statut === 'envoyee').length, color: '#92630a', bg: '#fff8e1' },
          { label: 'Dossiers incomplets', value: dossiers.filter((d) => d.statut === 'incomplet').length, color: '#8b1a1a', bg: '#fef0f0' },
          { label: 'Corrigées', value: 0, color: '#155724', bg: '#eaf6ef' },
        ].map((s) => (
          <div key={s.label} className="card p-4 text-center" style={{ background: s.bg, border: 'none' }}>
            <p className="text-2xl font-semibold" style={{ color: s.color }}>{s.value}</p>
            <p className="text-xs mt-0.5" style={{ color: s.color, opacity: 0.7 }}>{s.label}</p>
          </div>
        ))}
      </div>

      {/* Dossiers incomplets — accès rapide */}
      <div className="card p-5">
        <h3 className="font-semibold text-sm mb-4" style={{ color: '#005C39' }}>
          Dossiers nécessitant une correction
        </h3>
        <div className="space-y-3">
          {dossiers.filter((d) => d.statut === 'incomplet' || d.statut === 'rejete').length === 0 ? (
            <p className="text-sm text-center py-6" style={{ color: '#7a9e8a' }}>Aucun dossier ne nécessite de correction</p>
          ) : (
            dossiers
              .filter((d) => d.statut === 'incomplet' || d.statut === 'rejete')
              .map((d) => (
                <div key={d.id}
                  className="flex items-center justify-between p-4 rounded-xl"
                  style={{ background: '#F4F7F5', border: '1px solid #e0ede7' }}
                >
                  <div className="flex items-center gap-3">
                    <div
                      className="w-9 h-9 rounded-lg flex items-center justify-center text-xs font-bold"
                      style={{ background: '#fef0f0', color: '#8b1a1a' }}
                    >
                      {d.citoyen.split(' ').map((n) => n[0]).join('').slice(0, 2)}
                    </div>
                    <div>
                      <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>{d.citoyen}</p>
                      <p className="text-xs" style={{ color: '#7a9e8a' }}>{d.demarche}</p>
                      {d.notes && (
                        <p className="text-xs mt-0.5" style={{ color: '#92630a' }}>⚠ {d.notes}</p>
                      )}
                    </div>
                  </div>
                  <BtnGold
                    size="sm"
                    icon={MessageSquareWarning}
                    onClick={() => {
                      setForm((f) => ({ ...f, dossier: d.id }));
                      setShowModal(true);
                    }}
                  >
                    Demander correction
                  </BtnGold>
                </div>
              ))
          )}
        </div>
      </div>

      {/* Historique corrections */}
      {historique.length > 0 && (
        <div className="card p-0 overflow-hidden">
          <div className="px-5 py-4 border-b" style={{ borderColor: '#e0ede7' }}>
            <h3 className="font-semibold text-sm" style={{ color: '#005C39' }}>Historique des demandes envoyées</h3>
          </div>
          <div className="divide-y" style={{ borderColor: '#F4F7F5' }}>
            {historique.map((item) => {
              const typeConf = getTypeConf(item.typeCorrection);
              const Icon = typeConf.icon;
              return (
                <div key={item.id} className="p-5 flex items-start gap-4">
                  <div className="w-10 h-10 rounded-xl flex items-center justify-center flex-shrink-0"
                    style={{ background: typeConf.bg }}>
                    <Icon size={16} style={{ color: typeConf.color }} />
                  </div>
                  <div className="flex-1">
                    <div className="flex items-center gap-2 mb-1">
                      <p className="font-medium text-sm" style={{ color: '#1a2e24' }}>{item.citoyen}</p>
                      <span className="px-2 py-0.5 rounded-full text-xs font-medium"
                        style={{ background: typeConf.bg, color: typeConf.color }}>
                        {typeConf.label}
                      </span>
                    </div>
                    <p className="text-xs" style={{ color: '#7a9e8a' }}>{item.demarche}</p>
                    {item.documentsManquants.length > 0 && (
                      <p className="text-xs mt-1" style={{ color: '#92630a' }}>
                        Documents : {item.documentsManquants.join(', ')}
                      </p>
                    )}
                    {item.messageLibre && (
                      <p className="text-xs mt-1 italic" style={{ color: '#7a9e8a' }}>{item.messageLibre}</p>
                    )}
                    <div className="flex items-center gap-2 mt-2 text-xs" style={{ color: '#b3d4c4' }}>
                      <Clock size={11} /> {item.date}
                      <span style={{ color: '#155724' }} className="flex items-center gap-1">
                        <CheckCircle size={11} /> Envoyée
                      </span>
                      <span style={{ color: '#92630a' }}>· Délai : {item.delai} jours</span>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* Modal */}
      <Modal open={showModal} onClose={() => setShowModal(false)} title="Demande de correction de dossier" width="560px">
        <div className="space-y-4">
          {/* Sélection dossier */}
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>Dossier concerné</label>
            <select
              value={form.dossier}
              onChange={(e) => setForm((f) => ({ ...f, dossier: e.target.value, documentsManquants: [] }))}
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none"
              style={{ borderColor: '#e0ede7', color: '#1a2e24' }}
            >
              <option value="">Sélectionner un dossier...</option>
              {dossiers.map((d) => (
                <option key={d.id} value={d.id}>{d.citoyen} — {d.demarche}</option>
              ))}
            </select>
          </div>

          {/* Type de correction */}
          <div>
            <label className="block text-xs font-medium mb-2" style={{ color: '#005C39' }}>Type de correction</label>
            <div className="grid grid-cols-2 gap-2">
              {typesCorrection.map((t) => {
                const Icon = t.icon;
                return (
                  <button
                    key={t.value}
                    onClick={() => setForm((f) => ({ ...f, typeCorrection: t.value }))}
                    className="flex items-center gap-2 px-3 py-2.5 rounded-xl text-xs font-medium transition-all border text-left"
                    style={{
                      background:  form.typeCorrection === t.value ? t.color : t.bg,
                      color:       form.typeCorrection === t.value ? 'white'  : t.color,
                      borderColor: t.color,
                    }}
                  >
                    <Icon size={13} />
                    {t.label}
                  </button>
                );
              })}
            </div>
          </div>

          {/* Documents manquants (si dossier sélectionné) */}
          {docsDisponibles.length > 0 && (
            <div>
              <label className="block text-xs font-medium mb-2" style={{ color: '#005C39' }}>
                Documents concernés
              </label>
              <div className="flex flex-wrap gap-2">
                {docsDisponibles.map((doc) => (
                  <button
                    key={doc}
                    onClick={() => toggleDoc(doc)}
                    className="px-3 py-1.5 rounded-lg text-xs border transition-all"
                    style={{
                      background:  form.documentsManquants.includes(doc) ? '#005C39' : 'white',
                      color:       form.documentsManquants.includes(doc) ? 'white'   : '#7a9e8a',
                      borderColor: form.documentsManquants.includes(doc) ? '#005C39' : '#e0ede7',
                    }}
                  >
                    {doc}
                  </button>
                ))}
              </div>
            </div>
          )}

          {/* Message libre */}
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Message explicatif (optionnel)
            </label>
            <textarea
              value={form.messageLibre}
              onChange={(e) => setForm((f) => ({ ...f, messageLibre: e.target.value }))}
              rows={3}
              placeholder="Expliquez au citoyen ce qui doit être corrigé..."
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none resize-none"
              style={{ borderColor: '#e0ede7', color: '#1a2e24' }}
            />
          </div>

          {/* Délai */}
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Délai accordé (jours)
            </label>
            <div className="flex gap-2">
              {['3', '5', '7', '10', '15'].map((d) => (
                <button
                  key={d}
                  onClick={() => setForm((f) => ({ ...f, delai: d }))}
                  className="px-3 py-1.5 rounded-lg text-xs font-medium border transition-all"
                  style={{
                    background:  form.delai === d ? '#C5A059' : 'white',
                    color:       form.delai === d ? 'white'   : '#7a9e8a',
                    borderColor: form.delai === d ? '#C5A059' : '#e0ede7',
                  }}
                >
                  {d}j
                </button>
              ))}
            </div>
          </div>

          <div className="flex gap-3 justify-end pt-1">
            <Btn variant="secondary" onClick={() => setShowModal(false)}>Annuler</Btn>
            <BtnGold onClick={envoyer} icon={Send} disabled={!form.dossier}>
              Envoyer la demande
            </BtnGold>
          </div>
        </div>
      </Modal>
    </PageWrapper>
  );
}