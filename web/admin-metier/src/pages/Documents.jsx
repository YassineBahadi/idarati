import { useState } from 'react';
import { FileCheck, FileX, Eye, CheckCircle, AlertCircle, ZoomIn } from 'lucide-react';
import { dossiers } from '../data/mockData';
import { Badge, PageWrapper, Btn, BtnGold, Modal } from '../components/ui';

export default function Documents() {
  const [activeDossier, setActiveDossier] = useState(dossiers[0]);
  const [docStatuts, setDocStatuts] = useState(() => {
    const initial = {};
    dossiers.forEach((d) => {
      d.documents.forEach((doc, i) => {
        initial[`${d.id}-${i}`] = doc.valide ? 'valide' : 'a_verifier';
      });
    });
    return initial;
  });
  const [selected, setSelected] = useState(null);
  const [showModal, setShowModal] = useState(false);
  const [successMsg, setSuccessMsg] = useState('');

  const setDocStatut = (dossierId, idx, statut) => {
    setDocStatuts((prev) => ({ ...prev, [`${dossierId}-${idx}`]: statut }));
  };

  const validerTous = () => {
    const updated = { ...docStatuts };
    activeDossier.documents.forEach((_, i) => {
      updated[`${activeDossier.id}-${i}`] = 'valide';
    });
    setDocStatuts(updated);
    setSuccessMsg(`Tous les documents de ${activeDossier.citoyen} ont été validés.`);
    setTimeout(() => setSuccessMsg(''), 3000);
  };

  const progression = activeDossier
    ? activeDossier.documents.filter((_, i) => docStatuts[`${activeDossier.id}-${i}`] === 'valide').length
    : 0;

  return (
    <PageWrapper>
      {successMsg && (
        <div className="flex items-center gap-2 p-3 rounded-xl animate-fade-in text-sm" style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
          <CheckCircle size={15} /> {successMsg}
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-5">
        {/* Colonne gauche — liste dossiers */}
        <div className="space-y-3">
          <p className="text-xs font-semibold px-1" style={{ color: '#7a9e8a' }}>DOSSIERS À VÉRIFIER ({dossiers.length})</p>
          {dossiers.map((d) => {
            const docsValides = d.documents.filter((_, i) => docStatuts[`${d.id}-${i}`] === 'valide').length;
            const isActive = activeDossier?.id === d.id;
            return (
              <button
                key={d.id}
                onClick={() => setActiveDossier(d)}
                className="w-full text-left p-4 rounded-xl transition-all duration-200"
                style={{
                  background: isActive ? '#005C39' : 'white',
                  border: `1px solid ${isActive ? '#005C39' : '#e0ede7'}`,
                }}
              >
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <p className="text-sm font-medium" style={{ color: isActive ? 'white' : '#1a2e24' }}>{d.citoyen}</p>
                    <p className="text-xs mt-0.5" style={{ color: isActive ? 'rgba(255,255,255,0.6)' : '#7a9e8a' }}>{d.demarche}</p>
                  </div>
                  <Badge statut={d.statut} />
                </div>
                {/* Barre progression */}
                <div className="mt-3">
                  <div className="h-1 rounded-full overflow-hidden" style={{ background: isActive ? 'rgba(255,255,255,0.2)' : '#e0ede7' }}>
                    <div
                      className="h-full rounded-full transition-all duration-500"
                      style={{
                        width: `${(docsValides / d.documents.length) * 100}%`,
                        background: isActive ? '#C5A059' : '#005C39',
                      }}
                    />
                  </div>
                  <p className="text-xs mt-1" style={{ color: isActive ? 'rgba(255,255,255,0.5)' : '#7a9e8a' }}>
                    {docsValides}/{d.documents.length} documents validés
                  </p>
                </div>
              </button>
            );
          })}
        </div>

        {/* Colonne droite — documents du dossier actif */}
        <div className="lg:col-span-2">
          {activeDossier ? (
            <div className="card p-5">
              <div className="flex items-start justify-between mb-5">
                <div>
                  <h3 className="font-semibold text-base" style={{ color: '#005C39', fontFamily: "'Playfair Display', serif" }}>
                    {activeDossier.citoyen}
                  </h3>
                  <p className="text-xs mt-0.5" style={{ color: '#7a9e8a' }}>{activeDossier.demarche} · {activeDossier.cin}</p>
                </div>
                <div className="flex items-center gap-2">
                  <span className="text-sm font-medium" style={{ color: '#005C39' }}>
                    {progression}/{activeDossier.documents.length} validés
                  </span>
                  {progression < activeDossier.documents.length && (
                    <BtnGold onClick={validerTous} size="sm" icon={CheckCircle}>
                      Tout valider
                    </BtnGold>
                  )}
                </div>
              </div>

              {/* Barre globale */}
              <div className="mb-5">
                <div className="h-2 rounded-full overflow-hidden" style={{ background: '#e0ede7' }}>
                  <div
                    className="h-full rounded-full transition-all duration-700"
                    style={{
                      width: `${(progression / activeDossier.documents.length) * 100}%`,
                      background: progression === activeDossier.documents.length ? '#005C39' : '#C5A059',
                    }}
                  />
                </div>
              </div>

              <div className="space-y-3">
                {activeDossier.documents.map((doc, i) => {
                  const key = `${activeDossier.id}-${i}`;
                  const statut = docStatuts[key] || 'a_verifier';
                  return (
                    <div
                      key={i}
                      className="rounded-xl p-4 transition-all duration-200"
                      style={{
                        background: statut === 'valide' ? '#eaf6ef' : statut === 'rejete' ? '#fef0f0' : '#F4F7F5',
                        border: `1px solid ${statut === 'valide' ? '#b3d4c4' : statut === 'rejete' ? '#f7c1c1' : '#e0ede7'}`,
                      }}
                    >
                      <div className="flex items-center justify-between gap-3">
                        <div className="flex items-center gap-3">
                          {statut === 'valide' ? (
                            <FileCheck size={18} style={{ color: '#155724' }} />
                          ) : statut === 'rejete' ? (
                            <FileX size={18} style={{ color: '#8b1a1a' }} />
                          ) : (
                            <AlertCircle size={18} style={{ color: '#92630a' }} />
                          )}
                          <div>
                            <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>{doc.nom}</p>
                            <p className="text-xs capitalize" style={{ color: '#7a9e8a' }}>{doc.type}</p>
                          </div>
                        </div>

                        <div className="flex items-center gap-2">
                          <button
                            onClick={() => { setSelected({ doc, key }); setShowModal(true); }}
                            className="w-8 h-8 rounded-lg flex items-center justify-center transition-colors hover:bg-white"
                            style={{ border: '1px solid #e0ede7' }}
                            title="Aperçu"
                          >
                            <ZoomIn size={14} style={{ color: '#7a9e8a' }} />
                          </button>

                          {statut !== 'valide' && (
                            <Btn size="sm" onClick={() => setDocStatut(activeDossier.id, i, 'valide')} icon={FileCheck}>
                              Valider
                            </Btn>
                          )}
                          {statut !== 'rejete' && (
                            <Btn size="sm" variant="danger" onClick={() => setDocStatut(activeDossier.id, i, 'rejete')} icon={FileX}>
                              Rejeter
                            </Btn>
                          )}
                          {statut !== 'a_verifier' && (
                            <Btn size="sm" variant="ghost" onClick={() => setDocStatut(activeDossier.id, i, 'a_verifier')}>
                              Réinitialiser
                            </Btn>
                          )}
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>
          ) : (
            <div className="card p-12 text-center">
              <Eye size={32} className="mx-auto mb-3" style={{ color: '#b3d4c4' }} />
              <p className="text-sm" style={{ color: '#7a9e8a' }}>Sélectionner un dossier pour vérifier ses documents</p>
            </div>
          )}
        </div>
      </div>

      {/* Modal aperçu document */}
      <Modal open={showModal} onClose={() => setShowModal(false)} title="Aperçu du document" width="480px">
        {selected && (
          <div className="text-center">
            <div
              className="w-full h-48 rounded-xl mb-4 flex items-center justify-center"
              style={{ background: '#F4F7F5', border: '2px dashed #e0ede7' }}
            >
              <div className="text-center">
                <Eye size={32} className="mx-auto mb-2" style={{ color: '#b3d4c4' }} />
                <p className="text-sm" style={{ color: '#7a9e8a' }}>Aperçu du document</p>
                <p className="text-xs mt-1" style={{ color: '#b3d4c4' }}>(Simulation — document réel non disponible)</p>
              </div>
            </div>
            <div className="flex gap-2 justify-center">
              <Btn variant="secondary" onClick={() => setShowModal(false)}>Fermer</Btn>
            </div>
          </div>
        )}
      </Modal>
    </PageWrapper>
  );
}