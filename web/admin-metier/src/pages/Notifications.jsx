import { useState, useEffect } from 'react';
import { Bell, Send, CheckCircle, Clock } from 'lucide-react';
import { PageWrapper, Btn, BtnGold, Modal } from '../components/ui/index';
import { getNotifications, envoyerNotification, getDossiers } from '../services/api';

const typesNotif = [
  { value: 'information', label: 'Information', color: '#0d4c82', bg: '#e8f4fd' },
  { value: 'approbation', label: 'Approbation', color: '#155724', bg: '#eaf6ef' },
  { value: 'rejet',       label: 'Rejet',       color: '#8b1a1a', bg: '#fef0f0' },
  { value: 'correction',  label: 'Correction',  color: '#7a5500', bg: '#fff8e1' },
  { value: 'rappel',      label: 'Rappel',      color: '#005C39', bg: '#F4F7F5' },
];

export default function Notifications() {
  const [historique, setHistorique] = useState([]);
  const [dossiers, setDossiers]     = useState([]);
  const [loading, setLoading]       = useState(true);
  const [showModal, setShowModal]   = useState(false);
  const [form, setForm] = useState({ citoyen_id: '', message: '', type: 'information' });
  const [successMsg, setSuccessMsg] = useState('');
  const [errMsg, setErrMsg]         = useState('');

  useEffect(() => {
    const fetchData = async () => {
      try {
        const [notifs, dos] = await Promise.all([getNotifications(), getDossiers()]);
        setHistorique(Array.isArray(notifs) ? notifs : []);
        setDossiers(Array.isArray(dos) ? dos : []);
      } catch (err) {
        console.error('Erreur:', err);
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, []);

  const envoyer = async () => {
    console.log("form complet:", form);
    if (!form.citoyen_id) {
      setErrMsg('Veuillez sélectionner un citoyen.');
      return;
    }
    if (!form.message) {
      setErrMsg('Veuillez écrire un message.');
      return;
    }
    setErrMsg('');
    try {
      const result = await envoyerNotification(
        parseInt(form.citoyen_id),
        form.message,
        form.type
      );
      console.log("Résultat:", result);
      const notifs = await getNotifications();
      setHistorique(Array.isArray(notifs) ? notifs : []);
      setSuccessMsg('Notification envoyée avec succès !');
      setShowModal(false);
      setForm({ citoyen_id: '', message: '', type: 'information' });
      setTimeout(() => setSuccessMsg(''), 4000);
    } catch (err) {
      console.error('Erreur envoi:', err);
      setErrMsg('Erreur lors de l\'envoi.');
    }
  };

  const getTypeConfig = (type) =>
    typesNotif.find((t) => t.value === type?.toLowerCase()) || typesNotif[0];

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

      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xl font-semibold"
            style={{ color: '#005C39', fontFamily: "'Playfair Display', serif" }}>
            Notifications citoyens
          </h2>
          <p className="text-sm mt-0.5" style={{ color: '#7a9e8a' }}>
            {historique.length} notification(s)
          </p>
        </div>
        <BtnGold onClick={() => {
          setForm({ citoyen_id: '', message: '', type: 'information' });
          setErrMsg('');
          setShowModal(true);
        }} icon={Send}>
          Nouvelle notification
        </BtnGold>
      </div>

      <div className="grid grid-cols-2 sm:grid-cols-5 gap-3">
        {typesNotif.map((t) => {
          const count = historique.filter((n) =>
            n.type?.toLowerCase() === t.value).length;
          return (
            <div key={t.value} className="card p-3 text-center"
              style={{ background: t.bg, border: 'none' }}>
              <p className="text-xl font-semibold" style={{ color: t.color }}>{count}</p>
              <p className="text-xs mt-0.5" style={{ color: t.color, opacity: 0.75 }}>
                {t.label}
              </p>
            </div>
          );
        })}
      </div>

      <div className="card p-0 overflow-hidden">
        <div className="px-5 py-4 border-b" style={{ borderColor: '#e0ede7' }}>
          <h3 className="font-semibold text-sm" style={{ color: '#005C39' }}>
            Historique
          </h3>
        </div>
        <div className="divide-y" style={{ borderColor: '#F4F7F5' }}>
          {historique.length === 0 ? (
            <div className="text-center py-12">
              <Bell size={32} className="mx-auto mb-3" style={{ color: '#b3d4c4' }} />
              <p className="text-sm" style={{ color: '#7a9e8a' }}>Aucune notification</p>
            </div>
          ) : (
            historique.map((notif) => {
              const typeConf = getTypeConfig(notif.type);
              return (
                <div key={notif.id} className="p-5 flex items-start gap-4">
                  <div className="w-10 h-10 rounded-xl flex items-center justify-center flex-shrink-0"
                    style={{ background: typeConf.bg }}>
                    <Bell size={16} style={{ color: typeConf.color }} />
                  </div>
                  <div className="flex-1">
                    <div className="flex items-center gap-2 mb-1">
                      <span className="px-2 py-0.5 rounded-full text-xs font-medium"
                        style={{ background: typeConf.bg, color: typeConf.color }}>
                        {typeConf.label}
                      </span>
                      <span className="text-xs" style={{ color: '#b3d4c4' }}>
                        {notif.lu ? '✓ Lu' : '● Non lu'}
                      </span>
                    </div>
                    <p className="text-xs font-medium mb-1" style={{ color: '#1a2e24' }}>
  {notif.citoyen || 'Citoyen'}
</p>
<p className="text-xs leading-relaxed" style={{ color: '#7a9e8a' }}>
  {notif.message}
</p>
                    <div className="flex items-center gap-1.5 mt-2 text-xs"
                      style={{ color: '#b3d4c4' }}>
                      <Clock size={11} />
                      <span>{notif.date_envoi?.slice(0, 16).replace('T', ' ')}</span>
                    </div>
                  </div>
                </div>
              );
            })
          )}
        </div>
      </div>

      <Modal open={showModal} onClose={() => setShowModal(false)}
        title="Envoyer une notification" width="540px">
        <div className="space-y-4">

          {errMsg && (
            <div className="p-3 rounded-xl text-xs"
              style={{ background: '#fef0f0', color: '#8b1a1a', border: '1px solid #f7c1c1' }}>
              {errMsg}
            </div>
          )}

          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Citoyen destinataire *
            </label>
            <select
              value={form.citoyen_id}
              onChange={(e) => {
                console.log("Citoyen sélectionné:", e.target.value);
                setForm((f) => ({ ...f, citoyen_id: e.target.value }));
              }}
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none"
              style={{ borderColor: '#e0ede7' }}>
              <option value="">Sélectionner un citoyen...</option>
              {dossiers.map((d) => (
                <option key={d.id} value={d.citoyen_id}>
                  {d.citoyen} — {d.cin}
                </option>
              ))}
            </select>
            <p className="text-xs mt-1" style={{ color: '#7a9e8a' }}>
              Valeur actuelle : {form.citoyen_id || 'vide'}
            </p>
          </div>

          <div>
            <label className="block text-xs font-medium mb-2" style={{ color: '#005C39' }}>
              Type
            </label>
            <div className="flex flex-wrap gap-2">
              {typesNotif.map((t) => (
                <button key={t.value}
                  onClick={() => setForm((f) => ({ ...f, type: t.value }))}
                  className="px-3 py-1.5 rounded-lg text-xs font-medium border transition-all"
                  style={{
                    background:  form.type === t.value ? t.color : t.bg,
                    color:       form.type === t.value ? 'white'  : t.color,
                    borderColor: t.color,
                  }}>
                  {t.label}
                </button>
              ))}
            </div>
          </div>

          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Message *
            </label>
            <textarea
              value={form.message}
              onChange={(e) => setForm((f) => ({ ...f, message: e.target.value }))}
              rows={4}
              placeholder="Rédigez votre message..."
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none resize-none"
              style={{ borderColor: '#e0ede7' }}
            />
          </div>

          <div className="flex gap-3 justify-end">
            <Btn variant="secondary" onClick={() => setShowModal(false)}>Annuler</Btn>
            <BtnGold onClick={envoyer} icon={Send}>
              Envoyer
            </BtnGold>
          </div>
        </div>
      </Modal>
    </PageWrapper>
  );
}