import { useState } from 'react';
import { UserCheck, UserX, Clock, CheckCircle } from 'lucide-react';
import { Badge, PageWrapper, Btn, BtnGold, Modal } from '../components/ui/index';
import { useNavigate } from 'react-router-dom';

export default function Presence({ rdvs = [], updateRdvStatut }) {
  const [selected, setSelected] = useState(null);
  const [showModal, setShowModal] = useState(false);
  const [action, setAction] = useState('');
  const [success, setSuccess] = useState('');
  const navigate = useNavigate();

  const handleAction = (rdv, act) => {
    setSelected(rdv);
    setAction(act);
    setShowModal(true);
  };

  const confirmerAction = () => {
    if (!selected) return;
    updateRdvStatut(selected.id, action);
    setShowModal(false);
    if (action === 'present') {
      setSuccess(`${selected.citoyen} marqué comme Présent ✓`);
      setSelected(null);
      setTimeout(() => setSuccess(''), 4000);
    } else {
      setSelected(null);
      navigate('/absences');
    }
  };

  const nonTraites = rdvs.filter((r) => r.statut === 'confirme');
  const traites    = rdvs.filter((r) => r.statut === 'present' || r.statut === 'absent');

  return (
    <PageWrapper>
      {success && (
        <div className="flex items-center gap-3 p-4 rounded-xl"
          style={{ background: '#eaf6ef', border: '1px solid #b3d4c4' }}>
          <CheckCircle size={18} style={{ color: '#005C39' }} />
          <p className="text-sm font-medium" style={{ color: '#005C39' }}>{success}</p>
        </div>
      )}

      <div className="grid grid-cols-3 gap-4">
        {[
          { icon: Clock,     label: 'En attente', value: nonTraites.length,                                    color: '#0d4c82', bg: '#e8f4fd' },
          { icon: UserCheck, label: 'Présents',   value: traites.filter((r) => r.statut === 'present').length, color: '#155724', bg: '#eaf6ef' },
          { icon: UserX,     label: 'Absents',    value: traites.filter((r) => r.statut === 'absent').length,  color: '#8b1a1a', bg: '#fef0f0' },
        ].map((s) => (
          <div key={s.label} className="card p-4 flex items-center gap-3"
            style={{ background: s.bg, border: 'none' }}>
            <s.icon size={20} style={{ color: s.color }} />
            <div>
              <p className="text-xl font-semibold" style={{ color: s.color }}>{s.value}</p>
              <p className="text-xs" style={{ color: s.color, opacity: 0.7 }}>{s.label}</p>
            </div>
          </div>
        ))}
      </div>

      <div className="card p-5">
        <h3 className="font-semibold text-base mb-4" style={{ color: '#005C39' }}>
          Citoyens à valider ({nonTraites.length})
        </h3>
        {nonTraites.length === 0 ? (
          <div className="text-center py-10">
            <CheckCircle size={36} className="mx-auto mb-3" style={{ color: '#b3d4c4' }} />
            <p className="text-sm" style={{ color: '#7a9e8a' }}>Tous les citoyens ont été traités !</p>
          </div>
        ) : (
          <div className="space-y-3">
            {nonTraites.map((rdv) => (
              <div key={rdv.id}
                className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 p-4 rounded-xl"
                style={{ background: '#F4F7F5', border: '1px solid #e0ede7' }}>
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 rounded-lg flex items-center justify-center text-xs font-bold flex-shrink-0"
                    style={{ background: '#005C39', color: '#C5A059' }}>
                    {rdv.heure}
                  </div>
                  <div>
                    <p className="font-medium text-sm" style={{ color: '#1a2e24' }}>{rdv.citoyen}</p>
                    <p className="text-xs" style={{ color: '#7a9e8a' }}>{rdv.demarche} · {rdv.cin}</p>
                    <p className="text-xs" style={{ color: '#7a9e8a' }}>{rdv.telephone}</p>
                  </div>
                </div>
                <div className="flex items-center gap-2">
                  <BtnGold onClick={() => handleAction(rdv, 'present')} icon={UserCheck} size="sm">
                    Présent
                  </BtnGold>
                  <Btn variant="danger" onClick={() => handleAction(rdv, 'absent')} icon={UserX} size="sm">
                    Absent
                  </Btn>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {traites.length > 0 && (
        <div className="card p-5">
          <h3 className="font-semibold text-sm mb-4" style={{ color: '#005C39' }}>
            Déjà traités ({traites.length})
          </h3>
          <div className="space-y-2">
            {traites.map((rdv) => (
              <div key={rdv.id}
                className="flex items-center justify-between py-2.5 px-3 rounded-lg"
                style={{ background: '#F4F7F5' }}>
                <div>
                  <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>{rdv.citoyen}</p>
                  <p className="text-xs" style={{ color: '#7a9e8a' }}>{rdv.heure} · {rdv.demarche}</p>
                </div>
                <div className="flex items-center gap-2">
                  <Badge statut={rdv.statut} />
                  {rdv.statut === 'absent' && (
                    <Btn size="sm" variant="secondary" onClick={() => navigate('/absences')}>
                      Gérer
                    </Btn>
                  )}
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      <Modal
        open={showModal && selected !== null}
        onClose={() => { setShowModal(false); setSelected(null); }}
        title="Confirmer l'action"
        width="400px"
      >
        {selected && (
          <div>
            <div className="p-4 rounded-xl mb-4" style={{ background: '#F4F7F5' }}>
              <p className="font-medium text-sm" style={{ color: '#1a2e24' }}>{selected.citoyen}</p>
              <p className="text-xs mt-0.5" style={{ color: '#7a9e8a' }}>
                {selected.demarche} · {selected.heure}
              </p>
            </div>
            <p className="text-sm mb-4" style={{ color: '#1a2e24' }}>
              Confirmer que <strong>{selected.citoyen}</strong> est{' '}
              <strong style={{ color: action === 'present' ? '#155724' : '#8b1a1a' }}>
                {action === 'present' ? 'présent(e)' : 'absent(e)'}
              </strong> ?
            </p>
           
            <div className="flex gap-3 justify-end">
              <Btn variant="secondary" onClick={() => { setShowModal(false); setSelected(null); }}>
                Annuler
              </Btn>
              {action === 'present'
                ? <BtnGold onClick={confirmerAction} icon={UserCheck}>Confirmer présence</BtnGold>
                : <Btn variant="danger" onClick={confirmerAction} icon={UserX}>Confirmer absence</Btn>
              }
            </div>
          </div>
        )}
      </Modal>
    </PageWrapper>
  );
}