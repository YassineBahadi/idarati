import { useState, useEffect } from 'react';
import { BookOpen, Plus, ChevronDown, ChevronUp, Edit, Trash2, CheckCircle, FileText } from 'lucide-react';
import { PageWrapper, Btn, BtnGold, Modal } from '../components/ui/index';
import { getDemarches, ajouterEtape } from '../services/api';

export default function Demarches() {
  const [demarches, setDemarches] = useState([]);
  const [loading, setLoading]     = useState(true);
  const [expanded, setExpanded]   = useState(null);
  const [showModal, setShowModal] = useState(false);
  const [selectedDem, setSelectedDem] = useState(null);
  const [formEtape, setFormEtape] = useState({ titre: '', description: '', ordre: 1 });
  const [successMsg, setSuccessMsg] = useState('');

  useEffect(() => {
    fetchDemarches();
  }, []);

  const fetchDemarches = async () => {
    try {
      const data = await getDemarches();
      setDemarches(Array.isArray(data) ? data : []);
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

  const handleAjouterEtape = async () => {
    if (!formEtape.titre || !selectedDem) return;
    try {
      await ajouterEtape(selectedDem.id, formEtape);
      await fetchDemarches();
      setShowModal(false);
      setFormEtape({ titre: '', description: '', ordre: 1 });
      showSuccess(`Étape ajoutée à "${selectedDem.nom}"`);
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
            Fiches démarches
          </h2>
          <p className="text-sm mt-0.5" style={{ color: '#7a9e8a' }}>
            {demarches.length} démarche(s) disponible(s)
          </p>
        </div>
      </div>

      <div className="space-y-4">
        {demarches.map((dem) => (
          <div key={dem.id} className="card overflow-hidden">
            <div
              className="flex items-center justify-between p-5 cursor-pointer"
              onClick={() => setExpanded(expanded === dem.id ? null : dem.id)}
            >
              <div className="flex items-center gap-4">
                <div className="w-11 h-11 rounded-xl flex items-center justify-center flex-shrink-0"
                  style={{ background: '#eaf6ef' }}>
                  <BookOpen size={18} style={{ color: '#005C39' }} />
                </div>
                <div>
                  <div className="flex items-center gap-2">
                    <h3 className="font-semibold text-sm" style={{ color: '#1a2e24' }}>{dem.nom}</h3>
                    <span className="px-2 py-0.5 rounded-full text-xs font-medium"
                      style={{ background: '#eaf6ef', color: '#155724' }}>
                      {dem.categorie || dem.type || 'Active'}
                    </span>
                  </div>
                  <div className="flex items-center gap-4 mt-1 text-xs" style={{ color: '#7a9e8a' }}>
                    <span className="flex items-center gap-1">
                      <FileText size={11} /> {dem.etapes?.length || 0} étapes
                    </span>
                    {dem.administration && (
                      <span>{dem.administration}</span>
                    )}
                  </div>
                </div>
              </div>
              <div className="flex items-center gap-2">
                <BtnGold size="sm" icon={Plus}
                  onClick={(e) => {
                    e.stopPropagation();
                    setSelectedDem(dem);
                    setFormEtape({ titre: '', description: '', ordre: (dem.etapes?.length || 0) + 1 });
                    setShowModal(true);
                  }}>
                  Ajouter étape
                </BtnGold>
                {expanded === dem.id
                  ? <ChevronUp size={16} style={{ color: '#7a9e8a' }} />
                  : <ChevronDown size={16} style={{ color: '#7a9e8a' }} />
                }
              </div>
            </div>

            {expanded === dem.id && (
              <div className="border-t px-5 pb-5 pt-4"
                style={{ borderColor: '#e0ede7' }}>
                {dem.description && (
                  <p className="text-sm mb-4" style={{ color: '#7a9e8a' }}>{dem.description}</p>
                )}

                <div className="grid grid-cols-1 lg:grid-cols-2 gap-5">
                  {/* Étapes */}
                  <div>
                    <h4 className="text-xs font-semibold mb-3 uppercase tracking-wider"
                      style={{ color: '#005C39' }}>
                      Étapes ({dem.etapes?.length || 0})
                    </h4>
                    {dem.etapes?.length === 0 ? (
                      <p className="text-xs" style={{ color: '#b3d4c4' }}>Aucune étape définie</p>
                    ) : (
                      <div className="space-y-3">
                        {dem.etapes?.map((etape, i) => (
                          <div key={i} className="flex gap-3">
                            <div className="flex-shrink-0 w-7 h-7 rounded-full flex items-center justify-center text-xs font-bold"
                              style={{ background: '#005C39', color: '#C5A059' }}>
                              {etape.ordre || i + 1}
                            </div>
                            <div className="flex-1 pb-3"
                              style={{ borderBottom: i < dem.etapes.length - 1 ? '1px dashed #e0ede7' : 'none' }}>
                              <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>
                                {etape.titre}
                              </p>
                              {etape.description && (
                                <p className="text-xs mt-0.5" style={{ color: '#7a9e8a' }}>
                                  {etape.description}
                                </p>
                              )}
                            </div>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>

                  {/* Documents requis */}
                  <div>
                    <h4 className="text-xs font-semibold mb-3 uppercase tracking-wider"
                      style={{ color: '#005C39' }}>
                      Documents requis ({dem.documents_requis?.length || 0})
                    </h4>
                    {dem.documents_requis?.length === 0 ? (
                      <p className="text-xs" style={{ color: '#b3d4c4' }}>Aucun document requis</p>
                    ) : (
                      <div className="space-y-2">
                        {dem.documents_requis?.map((doc, i) => (
                          <div key={i} className="flex items-center gap-2 p-2.5 rounded-lg"
                            style={{ background: '#F4F7F5' }}>
                            <CheckCircle size={13} style={{ color: '#005C39' }} />
                            <span className="text-xs" style={{ color: '#1a2e24' }}>
  {typeof doc === 'string' ? doc : doc.nom || doc.label || JSON.stringify(doc)}
</span>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>
                </div>
              </div>
            )}
          </div>
        ))}
      </div>

      {/* Modal Ajouter Étape */}
      <Modal open={showModal} onClose={() => setShowModal(false)}
        title={`Ajouter une étape — ${selectedDem?.nom}`} width="500px">
        <div className="space-y-4">
          <div className="p-3 rounded-xl text-sm" style={{ background: '#F4F7F5' }}>
            <p className="font-medium" style={{ color: '#005C39' }}>{selectedDem?.nom}</p>
            <p style={{ color: '#7a9e8a' }}>
              {selectedDem?.etapes?.length || 0} étape(s) existante(s)
            </p>
          </div>
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Titre de l'étape *
            </label>
            <input type="text" value={formEtape.titre}
              onChange={(e) => setFormEtape((f) => ({ ...f, titre: e.target.value }))}
              placeholder="Ex: Vérification des documents"
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none"
              style={{ borderColor: '#e0ede7' }} />
          </div>
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Description
            </label>
            <textarea value={formEtape.description}
              onChange={(e) => setFormEtape((f) => ({ ...f, description: e.target.value }))}
              rows={3} placeholder="Description de l'étape..."
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none resize-none"
              style={{ borderColor: '#e0ede7' }} />
          </div>
          <div>
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Ordre
            </label>
            <input type="number" value={formEtape.ordre}
              onChange={(e) => setFormEtape((f) => ({ ...f, ordre: parseInt(e.target.value) }))}
              className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none"
              style={{ borderColor: '#e0ede7' }} />
          </div>
          <div className="flex gap-3 justify-end">
            <Btn variant="secondary" onClick={() => setShowModal(false)}>Annuler</Btn>
            <BtnGold onClick={handleAjouterEtape} disabled={!formEtape.titre} icon={Plus}>
              Ajouter l'étape
            </BtnGold>
          </div>
        </div>
      </Modal>
    </PageWrapper>
  );
}