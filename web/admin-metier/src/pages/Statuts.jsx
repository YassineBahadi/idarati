import { useState, useEffect } from 'react';
import { RefreshCw, CheckCircle, Save } from 'lucide-react';
import { PageWrapper, Btn, BtnGold } from '../components/ui/index';
import { getDossiers, updateStatut } from '../services/api';

const statutOptions = [
  { value: 'EN_ATTENTE',           label: 'En attente',    color: '#92630a', bg: '#fff8e1' },
  { value: 'EN_COURS',             label: 'En traitement', color: '#0d4c82', bg: '#e8f4fd' },
  { value: 'DOCUMENTS_EN_ATTENTE', label: 'Incomplet',     color: '#7a5500', bg: '#fff8e1' },
  { value: 'ACCEPTEE',             label: 'Approuvé',      color: '#155724', bg: '#eaf6ef' },
  { value: 'REFUSEE',              label: 'Rejeté',        color: '#8b1a1a', bg: '#fef0f0' },
];

export default function Statuts() {
  const [dossiers, setDossiers] = useState([]);
  const [loading, setLoading]   = useState(true);
  const [changes, setChanges]   = useState({});
  const [saved, setSaved]       = useState([]);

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

  const handleChange = (id, field, value) => {
    setChanges((prev) => ({
      ...prev,
      [id]: { ...prev[id], [field]: value, modified: true },
    }));
  };

  const saveOne = async (dossier) => {
    const change = changes[dossier.id];
    if (!change) return;
    try {
      await updateStatut(dossier.id, change.statut || dossier.statut, change.note || '');
      setDossiers((prev) => prev.map((d) =>
        d.id === dossier.id ? { ...d, statut: change.statut || d.statut } : d
      ));
      setChanges((prev) => {
        const updated = { ...prev };
        delete updated[dossier.id];
        return updated;
      });
      setSaved((prev) => [...prev, `Statut de ${dossier.citoyen} mis à jour.`]);
      setTimeout(() => setSaved((prev) => prev.slice(1)), 3500);
    } catch (err) {
      console.error('Erreur:', err);
    }
  };

  const saveAll = async () => {
    const modified = dossiers.filter((d) => changes[d.id]?.modified);
    for (const dossier of modified) {
      await saveOne(dossier);
    }
  };

  const hasModified = Object.values(changes).some((c) => c.modified);

  const getStatutConfig = (statut) =>
    statutOptions.find((s) => s.value === statut) ||
    { label: statut, color: '#7a9e8a', bg: '#F4F7F5' };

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
      {saved.map((s, i) => (
        <div key={i} className="flex items-center gap-2 p-3 rounded-xl text-sm"
          style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
          <CheckCircle size={14} /> {s}
        </div>
      ))}

      {hasModified && (
        <div className="flex items-center justify-between p-4 rounded-xl"
          style={{ background: '#fef9ec', border: '1px solid #f7c1c1' }}>
          <p className="text-sm" style={{ color: '#92630a' }}>
            {Object.values(changes).filter((c) => c.modified).length} modification(s) en attente
          </p>
          <BtnGold onClick={saveAll} icon={Save}>Tout enregistrer</BtnGold>
        </div>
      )}

      <div className="card p-0 overflow-hidden">
        <div className="px-5 py-4 border-b" style={{ borderColor: '#e0ede7' }}>
          <h3 className="font-semibold text-sm" style={{ color: '#005C39' }}>
            Mise à jour des statuts
          </h3>
        </div>

        {dossiers.length === 0 ? (
          <div className="text-center py-12">
            <p className="text-sm" style={{ color: '#7a9e8a' }}>Aucun dossier disponible</p>
          </div>
        ) : (
          <div className="divide-y" style={{ borderColor: '#F4F7F5' }}>
            {dossiers.map((d) => {
              const change = changes[d.id];
              const currentStatut = change?.statut || d.statut;
              const conf = getStatutConfig(currentStatut);
              return (
                <div key={d.id} className="p-5 transition-colors"
                  style={{ background: change?.modified ? '#fef9ec' : 'white' }}>
                  <div className="flex flex-col lg:flex-row lg:items-start gap-4">
                    <div className="flex items-center gap-3 lg:w-64 flex-shrink-0">
                      <div className="w-10 h-10 rounded-xl flex items-center justify-center text-xs font-bold"
                        style={{ background: '#e0ede7', color: '#005C39' }}>
                        {d.citoyen?.split(' ').map((n) => n[0]).join('').slice(0, 2)}
                      </div>
                      <div>
                        <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>{d.citoyen}</p>
                        <p className="text-xs" style={{ color: '#7a9e8a' }}>{d.demarche}</p>
                        <p className="text-xs" style={{ color: '#7a9e8a' }}>{d.cin}</p>
                      </div>
                    </div>

                    <div className="flex-shrink-0 flex flex-col gap-1">
                      <p className="text-xs" style={{ color: '#7a9e8a' }}>Statut actuel</p>
                      <span className="px-2 py-0.5 rounded-full text-xs font-medium"
                        style={{ background: conf.bg, color: conf.color }}>
                        {conf.label}
                      </span>
                    </div>

                    <div className="flex items-center" style={{ color: '#b3d4c4' }}>
                      <RefreshCw size={14} />
                    </div>

                    <div className="flex-1">
                      <p className="text-xs mb-1.5" style={{ color: '#7a9e8a' }}>Nouveau statut</p>
                      <div className="flex flex-wrap gap-2">
                        {statutOptions.map((opt) => (
                          <button key={opt.value}
                            onClick={() => handleChange(d.id, 'statut', opt.value)}
                            className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-medium border"
                            style={{
                              background:  currentStatut === opt.value ? opt.color : 'white',
                              color:       currentStatut === opt.value ? 'white'   : '#7a9e8a',
                              borderColor: currentStatut === opt.value ? opt.color : '#e0ede7',
                            }}>
                            {currentStatut === opt.value && <CheckCircle size={11} />}
                            {opt.label}
                          </button>
                        ))}
                      </div>
                      <div className="mt-3">
                        <input type="text"
                          placeholder="Ajouter une note (optionnel)..."
                          onChange={(e) => handleChange(d.id, 'note', e.target.value)}
                          className="w-full text-xs px-3 py-2 rounded-lg border outline-none"
                          style={{ borderColor: '#e0ede7' }} />
                      </div>
                    </div>

                    {change?.modified && (
                      <div className="flex-shrink-0">
                        <Btn size="sm" onClick={() => saveOne(d)} icon={Save}>
                          Enregistrer
                        </Btn>
                      </div>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>
    </PageWrapper>
  );
}