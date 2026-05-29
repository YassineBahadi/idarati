import { useState, useEffect } from 'react';
import { MessageSquareWarning, Send, CheckCircle, Clock, FileX, AlertTriangle } from 'lucide-react';
import { PageWrapper, Btn, BtnGold, Modal } from '../components/ui/index';
import { getDossiers, demanderCorrection } from '../services/api';

const typesCorrection = [
  { value: 'document_manquant',  label: 'Document manquant',  color: '#92630a', bg: '#fff8e1' },
  { value: 'document_invalide',  label: 'Document invalide',  color: '#8b1a1a', bg: '#fef0f0' },
  { value: 'info_incorrecte',    label: 'Info incorrecte',    color: '#0d4c82', bg: '#e8f4fd' },
  { value: 'photo_non_conforme', label: 'Photo non conforme', color: '#5a0080', bg: '#f3e8ff' },
];

export default function Corrections() {
  const [dossiers, setDossiers]           = useState([]);
  const [loading, setLoading]             = useState(true);
  const [historique, setHistorique]       = useState([]);
  const [showModal, setShowModal]         = useState(false);
  const [selectedDossier, setSelectedDossier] = useState(null);
  const [form, setForm] = useState({
    typeCorrection: 'document_manquant',
    message: '',
    delai: '5',
  });
  const [successMsg, setSuccessMsg] = useState('');

  useEffect(() => {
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
    fetchDossiers();
  }, []);

  const dossiersIncomplets = dossiers.filter((d) =>
    d.statut === 'DOCUMENTS_EN_ATTENTE' || d.statut === 'REFUSEE'
  );

  const openModal = (dossier) => {
    setSelectedDossier(dossier);
    setForm({
      typeCorrection: 'document_manquant',
      message: `Bonjour, votre dossier nécessite des corrections. Merci de soumettre les documents manquants dans un délai de 5 jours.`,
      delai: '5',
    });
    setShowModal(true);
  };

  const envoyer = async () => {
    if (!selectedDossier) return;
    try {
      await demanderCorrection({
        citoyen_id: selectedDossier.citoyen_id,
        demande_id: selectedDossier.id,
        message: form.message,
        type_correction: form.typeCorrection,
        delai_jours: parseInt(form.delai),
      });

      const nouvelle = {
        id: Date.now(),
        citoyen: selectedDossier.citoyen,
        demarche: selectedDossier.demarche,
        typeCorrection: form.typeCorrection,
        message: form.message,
        delai: form.delai,
        date: new Date().toLocaleString('fr-FR'),
      };
      setHistorique((prev) => [nouvelle, ...prev]);
      setShowModal(false);
      setSuccessMsg(`Demande de correction envoyée à ${selectedDossier.citoyen}`);
      setTimeout(() => setSuccessMsg(''), 4000);
    } catch (err) {
      console.error('Erreur:', err);
    }
  };

  const getTypeConf = (type) =>
    typesCorrection.find((t) => t.value === type) || typesCorrection[0];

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

  return (
    <PageWrapper>
      {successMsg && (
        <div className="flex items-center gap-2 p-3 rounded-xl text-sm"
          style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
          <CheckCircle size={15} /> {successMsg}
        </div>
      )}

      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xl font-semibold"
            style={{ color: '#005C39', fontFamily: "'Playfair Display', serif" }}>
            Demandes de correction
          </h2>
          <p className="text-sm mt-0.5" style={{ color: '#7a9e8a' }}>
            Demandez aux citoyens de corriger leurs dossiers
          </p>
        </div>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-2 sm:grid-cols-3 gap-3">
        {[
          { label: 'Corrections envoyées', value: historique.length, color: '#005C39', bg: '#eaf6ef' },
          { label: 'Dossiers incomplets', value: dossiersIncomplets.length, color: '#8b1a1a', bg: '#fef0f0' },
          { label: 'Total dossiers', value: dossiers.length, color: '#0d4c82', bg: '#e8f4fd' },
        ].map((s) => (
          <div key={s.label} className="card p-4 text-center"
            style={{ background: s.bg, border: 'none' }}>
            <p className="text-2xl font-semibold" style={{ color: s.color }}>{s.value}</p>
            <p className="text-xs mt-0.5" style={{ color: s.color, opacity: 0.7 }}>{s.label}</p>
          </div>
        ))}
      </div>

      {/* Dossiers nécessitant correction */}
      <div className="card p-5">
        <h3 className="font-semibold text-sm mb-4" style={{ color: '#005C39' }}>
          Dossiers nécessitant une correction ({dossiersIncomplets.length})
        </h3>
        {dossiersIncomplets.length === 0 ? (
          <div className="text-center py-8">
            <CheckCircle size={32} className="mx-auto mb-3" style={{ color: '#b3d4c4' }} />
            <p className="text-sm" style={{ color: '#7a9e8a' }}>
              Aucun dossier ne nécessite de correction
            </p>
          </div>
        ) : (
          <div className="space-y-3">
            {dossiersIncomplets.map((d) => (
              <div key={d.id} className="flex items-center justify-between p-4 rounded-xl"
                style={{ background: '#F4F7F5', border: '1px solid #e0ede7' }}>
                <div className="flex items-center gap-3">
                  <div className="w-9 h-9 rounded-lg flex items-center justify-center text-xs font-bold"
                    style={{ background: '#fef0f0', color: '#8b1a1a' }}>
                    {d.citoyen?.split(' ').map((n) => n[0]).join('').slice(0, 2)}
                  </div>
                  <div>
                    <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>{d.citoyen}</p>
                    <p className="text-xs" style={{ color: '#7a9e8a' }}>{d.demarche}</p>
                    <span className="text-xs px-1.5 py-0.5 rounded mt-0.5 inline-block"
                      style={{ background: '#fef0f0', color: '#8b1a1a' }}>
                      {d.statut === 'REFUSEE' ? 'Rejeté' : 'Incomplet'}
                    </span>
                  </div>
                </div>
                <BtnGold size="sm" icon={MessageSquareWarning} onClick={() => openModal(d)}>
                  Demander correction
                </BtnGold>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Tous les dossiers */}
      <div className="card p-5">
        <h3 className="font-semibold text-sm mb-4" style={{ color: '#005C39' }}>
          Tous les dossiers ({dossiers.length})
        </h3>
        {dossiers.length === 0 ? (
          <p className="text-sm text-center py-6" style={{ color: '#7a9e8a' }}>
            Aucun dossier disponible
          </p>
        ) : (
          <div className="space-y-2">
            {dossiers.map((d) => (
              <div key={d.id}
                className="flex items-center justify-between py-2.5 px-3 rounded-lg"
                style={{ background: '#F4F7F5' }}>
                <div>
                  <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>{d.citoyen}</p>
                  <p className="text-xs" style={{ color: '#7a9e8a' }}>{d.demarche} · {d.cin}</p>
                </div>
                <div className="flex items-center gap-2">
                  <span className="text-xs px-2 py-0.5 rounded-full"
                    style={{ background: '#e0ede7', color: '#7a9e8a' }}>
                    {d.statut}
                  </span>
                  <Btn size="sm" variant="secondary" icon={MessageSquareWarning}
                    onClick={() => openModal(d)}>
                    Corriger
                  </Btn>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Historique */}
      {historique.length > 0 && (
        <div className="card p-0 overflow-hidden">
          <div className="px-5 py-4 border-b" style={{ borderColor: '#e0ede7' }}>
            <h3 className="font-semibold text-sm" style={{ color: '#005C39' }}>
              Corrections envoyées ({historique.length})
            </h3>
          </div>
          <div className="divide-y" style={{ borderColor: '#F4F7F5' }}>
            {historique.map((item) => {
              const typeConf = getTypeConf(item.typeCorrection);
              return (
                <div key={item.id} className="p-5 flex items-start gap-4">
                  <div className="w-10 h-10 rounded-xl flex items-center justify-center flex-shrink-0"
                    style={{ background: typeConf.bg }}>
                    <MessageSquareWarning size={16} style={{ color: typeConf.color }} />
                  </div>
                  <div className="flex-1">
                    <div className="flex items-center gap-2 mb-1">
                      <p className="font-medium text-sm" style={{ color: '#1a2e24' }}>
                        {item.citoyen}
                      </p>
                      <span className="px-2 py-0.5 rounded-full text-xs font-medium"
                        style={{ background: typeConf.bg, color: typeConf.color }}>
                        {typeConf.label}
                      </span>
                    </div>
                    <p className="text-xs" style={{ color: '#7a9e8a' }}>{item.demarche}</p>
                    <p className="text-xs mt-1 italic" style={{ color: '#7a9e8a' }}>
                      {item.message}
                    </p>
                    <div className="flex items-center gap-2 mt-2 text-xs"
                      style={{ color: '#b3d4c4' }}>
                      <Clock size={11} /> {item.date}
                      <span style={{ color: '#92630a' }}>· Délai : {item.delai}j</span>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* Modal */}
      <Modal open={showModal} onClose={() => setShowModal(false)}
        title="Demande de correction" width="540px">
        <div className="space-y-4">
          <div className="p-3 rounded-xl text-sm" style={{ background: '#F4F7F5' }}>
            <p className="font-medium" style={{ color: '#1a2e24' }}>{selectedDossier?.citoyen}</p>
            <p style={{ color: '#7a9e8a' }}>{selectedDossier?.demarche}</p>
          </div>

          <div>
            <label className="block text-xs font-medium mb-2" style={{ color: '#005C39' }}>
              Type de correction
            </label>
            <div className="grid grid-cols-2 gap-2">
              {typesCorrection.map((t) => (
                <button key={t.value}
                  onClick={() => setForm((f) => ({ ...f, typeCorrection: t.value }))}
                  className="flex items-center gap-2 px-3 py-2.5 rounded-xl text-xs font-medium border"
                  style={{
                    background:  form.typeCorrection === t.value ? t.color : t.bg,
                    color:       form.typeCorrection === t.value ? 'white'  : t.color,
                    borderColor: t.color,
                  }}>
                  {t.label}
                </button>
              ))}
            </div>
          </div>

          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Message au citoyen
            </label>
            <textarea value={form.message}
              onChange={(e) => setForm((f) => ({ ...f, message: e.target.value }))}
              rows={4}
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none resize-none"
              style={{ borderColor: '#e0ede7' }} />
          </div>

          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Délai accordé
            </label>
            <div className="flex gap-2">
              {['3', '5', '7', '10', '15'].map((d) => (
                <button key={d} onClick={() => setForm((f) => ({ ...f, delai: d }))}
                  className="px-3 py-1.5 rounded-lg text-xs font-medium border"
                  style={{
                    background:  form.delai === d ? '#C5A059' : 'white',
                    color:       form.delai === d ? 'white'   : '#7a9e8a',
                    borderColor: form.delai === d ? '#C5A059' : '#e0ede7',
                  }}>
                  {d}j
                </button>
              ))}
            </div>
          </div>

          <div className="flex gap-3 justify-end">
            <Btn variant="secondary" onClick={() => setShowModal(false)}>Annuler</Btn>
            <BtnGold onClick={envoyer} icon={Send}>Envoyer la demande</BtnGold>
          </div>
        </div>
      </Modal>
    </PageWrapper>
  );
}