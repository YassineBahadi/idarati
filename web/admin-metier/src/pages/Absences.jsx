import { useState, useEffect } from 'react';
import { UserX, Phone, RefreshCw, MessageSquare, Calendar } from 'lucide-react';
import { PageWrapper, Btn, BtnGold, Modal } from '../components/ui/index';
import { getAbsences, replanifierRdv, envoyerNotification } from '../services/api';

const motifs = [
  'Problème de transport', 'Urgence familiale',
  'Maladie', 'Oubli du rendez-vous', 'Documents manquants', 'Autre',
];

export default function Absences() {
  const [absents, setAbsents]     = useState([]);
  const [loading, setLoading]     = useState(true);
  const [selected, setSelected]   = useState(null);
  const [showModal, setShowModal] = useState(false);
  const [modalType, setModalType] = useState('');
  const [motif, setMotif]         = useState('');
  const [newDate, setNewDate]     = useState('');
  const [newHeure, setNewHeure]   = useState('');
  const [message, setMessage]     = useState('');
  const [successes, setSuccesses] = useState([]);

  useEffect(() => {
    const fetchAbsents = async () => {
      try {
        const data = await getAbsences();
        setAbsents(Array.isArray(data) ? data : []);
      } catch (err) {
        console.error('Erreur:', err);
      } finally {
        setLoading(false);
      }
    };
    fetchAbsents();
  }, []);

  const openModal = (rdv, type) => {
    setSelected(rdv);
    setModalType(type);
    setShowModal(true);
    setMotif('');
    setNewDate('');
    setNewHeure('');
    setMessage(
      type === 'notifier'
        ? `Bonjour, nous avons noté votre absence au RDV de ${rdv.heure}. Merci de reprendre contact.`
        : ''
    );
  };

  const confirmer = async () => {
    if (!selected) return;
    try {
      if (modalType === 'replanifier') {
        await replanifierRdv(selected.id, newDate, newHeure);
        setAbsents((prev) => prev.filter((r) => r.id !== selected.id));
        setSuccesses((prev) => [...prev,
          `Rendez-vous replanifié pour ${selected.citoyen} — ${newDate} à ${newHeure}`]);
      } else {
        await envoyerNotification(selected.citoyen_id, message, 'ABSENCE');
        setSuccesses((prev) => [...prev, `Notification envoyée à ${selected.citoyen}`]);
      }
      setShowModal(false);
      setSelected(null);
      setTimeout(() => setSuccesses((prev) => prev.slice(1)), 4000);
    } catch (err) {
      console.error('Erreur:', err);
    }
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

  return (
    <PageWrapper>
      {successes.map((s, i) => (
        <div key={i} className="flex items-center gap-2 p-3 rounded-xl text-sm"
          style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
          <RefreshCw size={14} /> {s}
        </div>
      ))}

      <div className="card p-5 flex items-center gap-4"
        style={{ background: '#fef0f0', border: '1px solid #f7c1c1' }}>
        <div className="w-12 h-12 rounded-xl flex items-center justify-center flex-shrink-0"
          style={{ background: 'rgba(139,26,26,0.1)' }}>
          <UserX size={22} style={{ color: '#8b1a1a' }} />
        </div>
        <div>
          <p className="text-2xl font-semibold" style={{ color: '#8b1a1a' }}>{absents.length}</p>
          <p className="text-sm" style={{ color: '#8b1a1a', opacity: 0.75 }}>
            absence{absents.length > 1 ? 's' : ''} à gérer
          </p>
        </div>
      </div>

      <div className="card p-5">
        <h3 className="font-semibold text-base mb-4" style={{ color: '#005C39' }}>
          Citoyens absents
        </h3>
        {absents.length === 0 ? (
          <div className="text-center py-10">
            <UserX size={32} className="mx-auto mb-3" style={{ color: '#b3d4c4' }} />
            <p className="text-sm" style={{ color: '#7a9e8a' }}>Aucune absence aujourd'hui</p>
          </div>
        ) : (
          <div className="space-y-4">
            {absents.map((rdv) => (
              <div key={rdv.id} className="rounded-xl p-4"
                style={{ background: '#F4F7F5', border: '1px solid #e0ede7' }}>
                <div className="flex flex-col sm:flex-row sm:items-center gap-3">
                  <div className="flex items-center gap-3 flex-1">
                    <div className="w-10 h-10 rounded-lg flex items-center justify-center text-xs font-bold flex-shrink-0"
                      style={{ background: '#fef0f0', color: '#8b1a1a', border: '1px solid #f7c1c1' }}>
                      {rdv.citoyen?.split(' ').map((n) => n[0]).join('').slice(0, 2)}
                    </div>
                    <div>
                      <p className="font-medium text-sm" style={{ color: '#1a2e24' }}>{rdv.citoyen}</p>
                      <p className="text-xs" style={{ color: '#7a9e8a' }}>{rdv.demarche}</p>
                      <div className="flex items-center gap-3 mt-0.5 flex-wrap">
                        <span className="text-xs px-1.5 py-0.5 rounded"
                          style={{ background: '#e0ede7', color: '#7a9e8a' }}>{rdv.cin}</span>
                        <span className="flex items-center gap-1 text-xs" style={{ color: '#7a9e8a' }}>
                          <Phone size={10} /> {rdv.telephone}
                        </span>
                        <span className="flex items-center gap-1 text-xs" style={{ color: '#7a9e8a' }}>
                          <Calendar size={10} /> RDV à {rdv.heure}
                        </span>
                      </div>
                    </div>
                  </div>
                  <div className="flex items-center gap-2 sm:ml-auto flex-wrap">
                    <BtnGold onClick={() => openModal(rdv, 'replanifier')} icon={RefreshCw} size="sm">
                      Replanifier
                    </BtnGold>
                    <Btn variant="secondary" onClick={() => openModal(rdv, 'notifier')} icon={MessageSquare} size="sm">
                      Notifier
                    </Btn>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      <Modal open={showModal && modalType === 'replanifier' && selected !== null}
        onClose={() => { setShowModal(false); setSelected(null); }}
        title="Replanifier le rendez-vous" width="480px">
        {selected && (
          <div className="space-y-4">
            <div className="p-3 rounded-xl text-sm" style={{ background: '#F4F7F5' }}>
              <p className="font-medium" style={{ color: '#1a2e24' }}>{selected.citoyen}</p>
              <p style={{ color: '#7a9e8a' }}>{selected.demarche} · RDV à {selected.heure}</p>
            </div>
            <div>
              <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
                Motif d'absence
              </label>
              <select value={motif} onChange={(e) => setMotif(e.target.value)}
                className="w-full text-sm px-3 py-2 rounded-xl border outline-none"
                style={{ borderColor: '#e0ede7' }}>
                <option value="">Sélectionner...</option>
                {motifs.map((m) => <option key={m} value={m}>{m}</option>)}
              </select>
            </div>
            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
                  Nouvelle date
                </label>
                <input type="date" value={newDate}
                  onChange={(e) => setNewDate(e.target.value)}
                  className="w-full text-sm px-3 py-2 rounded-xl border outline-none"
                  style={{ borderColor: '#e0ede7' }} />
              </div>
              <div>
                <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
                  Nouveau créneau
                </label>
                <select value={newHeure} onChange={(e) => setNewHeure(e.target.value)}
                  className="w-full text-sm px-3 py-2 rounded-xl border outline-none"
                  style={{ borderColor: '#e0ede7' }}>
                  <option value="">Choisir...</option>
                  {['09:00','09:30','10:00','10:30','11:00','11:30','14:00','14:30','15:00','15:30'].map((h) => (
                    <option key={h} value={h}>{h}</option>
                  ))}
                </select>
              </div>
            </div>
            <div className="flex gap-3 justify-end">
              <Btn variant="secondary" onClick={() => { setShowModal(false); setSelected(null); }}>
                Annuler
              </Btn>
              <BtnGold onClick={confirmer} disabled={!newDate || !newHeure} icon={RefreshCw}>
                Confirmer
              </BtnGold>
            </div>
          </div>
        )}
      </Modal>

      <Modal open={showModal && modalType === 'notifier' && selected !== null}
        onClose={() => { setShowModal(false); setSelected(null); }}
        title="Envoyer une notification" width="480px">
        {selected && (
          <div className="space-y-4">
            <div className="p-3 rounded-xl text-sm" style={{ background: '#F4F7F5' }}>
              <p className="font-medium" style={{ color: '#1a2e24' }}>{selected.citoyen}</p>
              <p style={{ color: '#7a9e8a' }}>{selected.telephone}</p>
            </div>
            <div>
              <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
                Message
              </label>
              <textarea value={message} onChange={(e) => setMessage(e.target.value)}
                rows={4}
                className="w-full text-sm px-3 py-2 rounded-xl border outline-none resize-none"
                style={{ borderColor: '#e0ede7' }} />
            </div>
            <div className="flex gap-3 justify-end">
              <Btn variant="secondary" onClick={() => { setShowModal(false); setSelected(null); }}>
                Annuler
              </Btn>
              <BtnGold onClick={confirmer} icon={MessageSquare}>Envoyer</BtnGold>
            </div>
          </div>
        )}
      </Modal>
    </PageWrapper>
  );
}