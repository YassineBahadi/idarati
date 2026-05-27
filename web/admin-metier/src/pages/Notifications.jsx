import { useState } from 'react';
import { Bell, Send, CheckCircle, Clock, User, AlertCircle } from 'lucide-react';
import { notifications, dossiers } from '../data/mockData';
import { PageWrapper, Btn, BtnGold, Modal, Badge } from '../components/ui';

const typesNotif = [
  { value: 'information', label: 'Information', color: '#0d4c82', bg: '#e8f4fd' },
  { value: 'approbation', label: 'Approbation', color: '#155724', bg: '#eaf6ef' },
  { value: 'rejet',       label: 'Rejet',        color: '#8b1a1a', bg: '#fef0f0' },
  { value: 'correction',  label: 'Correction',   color: '#7a5500', bg: '#fff8e1' },
  { value: 'rappel',      label: 'Rappel',       color: '#005C39', bg: '#F4F7F5' },
];

const modeles = {
  approbation: 'Bonjour {citoyen}, votre dossier a été approuvé. Votre carte sera disponible sous 10 jours ouvrés.',
  rejet:       'Bonjour {citoyen}, votre dossier a été rejeté. Veuillez contacter votre agence pour plus d\'informations.',
  correction:  'Bonjour {citoyen}, votre dossier nécessite des corrections. Merci de soumettre les documents manquants.',
  rappel:      'Bonjour {citoyen}, nous vous rappelons votre rendez-vous prévu prochainement à l\'agence.',
  information: 'Bonjour {citoyen}, nous avons une information importante concernant votre dossier.',
};

export default function Notifications() {
  const [historique, setHistorique] = useState(notifications);
  const [showModal, setShowModal] = useState(false);
  const [form, setForm] = useState({ citoyen: '', type: 'information', message: '' });
  const [successMsg, setSuccessMsg] = useState('');

  const handleTypeChange = (type) => {
    const citoyen = form.citoyen || 'Citoyen';
    setForm((f) => ({
      ...f,
      type,
      message: modeles[type].replace('{citoyen}', citoyen),
    }));
  };

  const handleCitoyenChange = (citoyen) => {
    setForm((f) => ({
      ...f,
      citoyen,
      message: modeles[f.type].replace('{citoyen}', citoyen || 'Citoyen'),
    }));
  };

  const envoyer = () => {
    if (!form.citoyen || !form.message) return;
    const nouvelle = {
      id: `NOT${Date.now()}`,
      citoyen: form.citoyen,
      type: form.type,
      message: form.message,
      date: new Date().toLocaleString('fr-FR'),
      statut: 'envoyee',
    };
    setHistorique((prev) => [nouvelle, ...prev]);
    setSuccessMsg(`Notification envoyée à ${form.citoyen} avec succès.`);
    setShowModal(false);
    setForm({ citoyen: '', type: 'information', message: '' });
    setTimeout(() => setSuccessMsg(''), 4000);
  };

  const getTypeConfig = (type) =>
    typesNotif.find((t) => t.value === type) || typesNotif[0];

  return (
    <PageWrapper>
      {/* Toast succès */}
      {successMsg && (
        <div className="flex items-center gap-2 p-3 rounded-xl animate-fade-in text-sm"
          style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
          <CheckCircle size={15} /> {successMsg}
        </div>
      )}

      {/* Header + bouton */}
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xl font-semibold" style={{ color: '#005C39', fontFamily: "'Playfair Display', serif" }}>
            Notifications citoyens
          </h2>
          <p className="text-sm mt-0.5" style={{ color: '#7a9e8a' }}>
            {historique.length} notification(s) envoyée(s)
          </p>
        </div>
        <BtnGold onClick={() => setShowModal(true)} icon={Send}>
          Nouvelle notification
        </BtnGold>
      </div>

      {/* Statistiques types */}
      <div className="grid grid-cols-2 sm:grid-cols-5 gap-3">
        {typesNotif.map((t) => {
          const count = historique.filter((n) => n.type === t.value).length;
          return (
            <div key={t.value} className="card p-3 text-center" style={{ background: t.bg, border: 'none' }}>
              <p className="text-xl font-semibold" style={{ color: t.color }}>{count}</p>
              <p className="text-xs mt-0.5" style={{ color: t.color, opacity: 0.75 }}>{t.label}</p>
            </div>
          );
        })}
      </div>

      {/* Historique */}
      <div className="card p-0 overflow-hidden">
        <div className="px-5 py-4 border-b" style={{ borderColor: '#e0ede7' }}>
          <h3 className="font-semibold text-sm" style={{ color: '#005C39' }}>Historique des notifications</h3>
        </div>

        <div className="divide-y" style={{ borderColor: '#F4F7F5' }}>
          {historique.length === 0 ? (
            <div className="text-center py-12">
              <Bell size={32} className="mx-auto mb-3" style={{ color: '#b3d4c4' }} />
              <p className="text-sm" style={{ color: '#7a9e8a' }}>Aucune notification envoyée</p>
            </div>
          ) : (
            historique.map((notif) => {
              const typeConf = getTypeConfig(notif.type);
              return (
                <div key={notif.id} className="p-5 flex items-start gap-4 hover:bg-gray-50 transition-colors">
                  {/* Icône type */}
                  <div
                    className="w-10 h-10 rounded-xl flex items-center justify-center flex-shrink-0"
                    style={{ background: typeConf.bg }}
                  >
                    <Bell size={16} style={{ color: typeConf.color }} />
                  </div>

                  {/* Contenu */}
                  <div className="flex-1 min-w-0">
                    <div className="flex items-center gap-2 mb-1 flex-wrap">
                      <p className="font-medium text-sm" style={{ color: '#1a2e24' }}>{notif.citoyen}</p>
                      <span
                        className="px-2 py-0.5 rounded-full text-xs font-medium"
                        style={{ background: typeConf.bg, color: typeConf.color }}
                      >
                        {typeConf.label}
                      </span>
                    </div>
                    <p className="text-xs leading-relaxed" style={{ color: '#7a9e8a' }}>{notif.message}</p>
                    <div className="flex items-center gap-1.5 mt-2 text-xs" style={{ color: '#b3d4c4' }}>
                      <Clock size={11} />
                      <span>{notif.date}</span>
                      <span className="ml-2 flex items-center gap-1" style={{ color: '#155724' }}>
                        <CheckCircle size={11} /> Envoyée
                      </span>
                    </div>
                  </div>
                </div>
              );
            })
          )}
        </div>
      </div>

      {/* Modal nouvelle notification */}
      <Modal open={showModal} onClose={() => setShowModal(false)} title="Envoyer une notification" width="540px">
        <div className="space-y-4">
          {/* Citoyen */}
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              <User size={12} className="inline mr-1" />
              Citoyen destinataire
            </label>
            <select
              value={form.citoyen}
              onChange={(e) => handleCitoyenChange(e.target.value)}
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none"
              style={{ borderColor: '#e0ede7', color: '#1a2e24' }}
            >
              <option value="">Sélectionner un citoyen...</option>
              {dossiers.map((d) => (
                <option key={d.id} value={d.citoyen}>{d.citoyen} — {d.cin}</option>
              ))}
            </select>
          </div>

          {/* Type */}
          <div>
            <label className="block text-xs font-medium mb-2" style={{ color: '#005C39' }}>
              Type de notification
            </label>
            <div className="flex flex-wrap gap-2">
              {typesNotif.map((t) => (
                <button
                  key={t.value}
                  onClick={() => handleTypeChange(t.value)}
                  className="px-3 py-1.5 rounded-lg text-xs font-medium transition-all border"
                  style={{
                    background: form.type === t.value ? t.color : t.bg,
                    color:      form.type === t.value ? 'white'  : t.color,
                    borderColor: t.color,
                  }}
                >
                  {t.label}
                </button>
              ))}
            </div>
          </div>

          {/* Message */}
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Message
            </label>
            <textarea
              value={form.message}
              onChange={(e) => setForm((f) => ({ ...f, message: e.target.value }))}
              rows={4}
              placeholder="Rédigez votre message..."
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none resize-none"
              style={{ borderColor: '#e0ede7', color: '#1a2e24' }}
            />
            <p className="text-xs mt-1" style={{ color: '#b3d4c4' }}>{form.message.length} caractères</p>
          </div>

          {/* Aperçu */}
          {form.citoyen && form.message && (
            <div className="p-3 rounded-xl text-xs" style={{ background: '#F4F7F5', border: '1px solid #e0ede7' }}>
              <p className="font-medium mb-1" style={{ color: '#005C39' }}>Aperçu :</p>
              <p style={{ color: '#1a2e24' }}>{form.message}</p>
            </div>
          )}

          <div className="flex gap-3 justify-end pt-1">
            <Btn variant="secondary" onClick={() => setShowModal(false)}>Annuler</Btn>
            <BtnGold
              onClick={envoyer}
              icon={Send}
              disabled={!form.citoyen || !form.message}
            >
              Envoyer
            </BtnGold>
          </div>
        </div>
      </Modal>
    </PageWrapper>
  );
}