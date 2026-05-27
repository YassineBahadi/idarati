import { useState } from 'react';
import { BookOpen, Plus, ChevronDown, ChevronUp, Edit, Trash2, CheckCircle, FileText } from 'lucide-react';import { demarches as demarchesInit } from '../data/mockData';
import { PageWrapper, Btn, BtnGold, Modal } from '../components/ui';

const etapeVide = { ordre: 1, titre: '', description: '', duree: '' };

export default function Demarches() {
  const [demarches, setDemarches] = useState(demarchesInit);
  const [expanded, setExpanded] = useState(null);
  const [showModal, setShowModal] = useState(false);
  const [editMode, setEditMode] = useState(false);
  const [current, setCurrent] = useState(null);
  const [form, setForm] = useState({
    titre: '', description: '', delai: '', frais: '', actif: true,
    documentsRequis: [''],
    etapes: [{ ...etapeVide }],
  });
  const [successMsg, setSuccessMsg] = useState('');

  const openCreate = () => {
    setEditMode(false);
    setForm({ titre: '', description: '', delai: '', frais: '', actif: true, documentsRequis: [''], etapes: [{ ...etapeVide }] });
    setShowModal(true);
  };

  const openEdit = (dem) => {
    setEditMode(true);
    setCurrent(dem);
    setForm({
      titre: dem.titre,
      description: dem.description,
      delai: dem.delai,
      frais: dem.frais,
      actif: dem.actif,
      documentsRequis: [...dem.documentsRequis],
      etapes: dem.etapes.map((e) => ({ ...e })),
    });
    setShowModal(true);
  };

  const sauvegarder = () => {
    if (!form.titre) return;
    if (editMode) {
      setDemarches((prev) => prev.map((d) => d.id === current.id ? { ...d, ...form } : d));
      setSuccessMsg(`Démarche "${form.titre}" mise à jour.`);
    } else {
      const nouvelle = { id: `DEM${Date.now()}`, ...form };
      setDemarches((prev) => [...prev, nouvelle]);
      setSuccessMsg(`Démarche "${form.titre}" créée.`);
    }
    setShowModal(false);
    setTimeout(() => setSuccessMsg(''), 4000);
  };

  const supprimer = (id) => {
    setDemarches((prev) => prev.filter((d) => d.id !== id));
    setSuccessMsg('Démarche supprimée.');
    setTimeout(() => setSuccessMsg(''), 3000);
  };

  const toggleActif = (id) => {
    setDemarches((prev) => prev.map((d) => d.id === id ? { ...d, actif: !d.actif } : d));
  };

  // Form helpers
  const addEtape = () => {
    setForm((f) => ({
      ...f,
      etapes: [...f.etapes, { ordre: f.etapes.length + 1, titre: '', description: '', duree: '' }],
    }));
  };
  const updateEtape = (i, field, value) => {
    setForm((f) => {
      const etapes = [...f.etapes];
      etapes[i] = { ...etapes[i], [field]: value };
      return { ...f, etapes };
    });
  };
  const removeEtape = (i) => {
    setForm((f) => ({ ...f, etapes: f.etapes.filter((_, idx) => idx !== i) }));
  };
  const addDoc = () => setForm((f) => ({ ...f, documentsRequis: [...f.documentsRequis, ''] }));
  const updateDoc = (i, val) => {
    setForm((f) => {
      const docs = [...f.documentsRequis];
      docs[i] = val;
      return { ...f, documentsRequis: docs };
    });
  };
  const removeDoc = (i) => setForm((f) => ({ ...f, documentsRequis: f.documentsRequis.filter((_, idx) => idx !== i) }));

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
            Fiches démarches
          </h2>
          <p className="text-sm mt-0.5" style={{ color: '#7a9e8a' }}>
            Gérer les étapes et informations de chaque démarche administrative
          </p>
        </div>
        <BtnGold onClick={openCreate} icon={Plus}>
          Nouvelle démarche
        </BtnGold>
      </div>

      {/* Liste démarches */}
      <div className="space-y-4">
        {demarches.map((dem) => (
          <div key={dem.id} className="card overflow-hidden">
            {/* Header carte */}
            <div
              className="flex items-center justify-between p-5 cursor-pointer"
              onClick={() => setExpanded(expanded === dem.id ? null : dem.id)}
            >
              <div className="flex items-center gap-4">
                <div className="w-11 h-11 rounded-xl flex items-center justify-center flex-shrink-0"
                  style={{ background: dem.actif ? '#eaf6ef' : '#F4F7F5' }}>
                  <BookOpen size={18} style={{ color: dem.actif ? '#005C39' : '#b3d4c4' }} />
                </div>
                <div>
                  <div className="flex items-center gap-2">
                    <h3 className="font-semibold text-sm" style={{ color: '#1a2e24' }}>{dem.titre}</h3>
                    <span
                      className="px-2 py-0.5 rounded-full text-xs font-medium"
                      style={{ background: dem.actif ? '#eaf6ef' : '#F4F7F5', color: dem.actif ? '#155724' : '#7a9e8a' }}
                    >
                      {dem.actif ? 'Active' : 'Inactive'}
                    </span>
                  </div>
                  <div className="flex items-center gap-4 mt-1 text-xs" style={{ color: '#7a9e8a' }}>
                    
                    
                    <span className="flex items-center gap-1"><FileText size={11} /> {dem.etapes.length} étapes</span>
                  </div>
                </div>
              </div>

              <div className="flex items-center gap-2">
                <Btn size="sm" variant="secondary" icon={Edit} onClick={(e) => { e.stopPropagation(); openEdit(dem); }}>
                  Modifier
                </Btn>
                <button
                  onClick={(e) => { e.stopPropagation(); toggleActif(dem.id); }}
                  className="px-3 py-1.5 rounded-lg text-xs border transition-all"
                  style={{
                    background:  dem.actif ? '#fef0f0' : '#eaf6ef',
                    color:       dem.actif ? '#8b1a1a' : '#155724',
                    borderColor: dem.actif ? '#f7c1c1' : '#b3d4c4',
                  }}
                >
                  {dem.actif ? 'Désactiver' : 'Activer'}
                </button>
                {expanded === dem.id ? <ChevronUp size={16} style={{ color: '#7a9e8a' }} /> : <ChevronDown size={16} style={{ color: '#7a9e8a' }} />}
              </div>
            </div>

            {/* Contenu expandé */}
            {expanded === dem.id && (
              <div className="border-t px-5 pb-5 pt-4 animate-fade-in" style={{ borderColor: '#e0ede7' }}>
                <p className="text-sm mb-4" style={{ color: '#7a9e8a' }}>{dem.description}</p>

                <div className="grid grid-cols-1 lg:grid-cols-2 gap-5">
                  {/* Étapes */}
                  <div>
                    <h4 className="text-xs font-semibold mb-3 uppercase tracking-wider" style={{ color: '#005C39' }}>
                      Étapes de la démarche
                    </h4>
                    <div className="space-y-3">
                      {dem.etapes.map((etape, i) => (
                        <div key={i} className="flex gap-3">
                          <div className="flex-shrink-0 w-7 h-7 rounded-full flex items-center justify-center text-xs font-bold"
                            style={{ background: '#005C39', color: '#C5A059' }}>
                            {etape.ordre}
                          </div>
                          <div className="flex-1 pb-3" style={{ borderBottom: i < dem.etapes.length - 1 ? '1px dashed #e0ede7' : 'none' }}>
                            <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>{etape.titre}</p>
                            <p className="text-xs mt-0.5" style={{ color: '#7a9e8a' }}>{etape.description}</p>
                            <span className="inline-flex items-center gap-1 mt-1 text-xs px-2 py-0.5 rounded"
  style={{ background: '#F4F7F5', color: '#7a9e8a' }}>
  {etape.duree}
</span>
                          </div>
                        </div>
                      ))}
                    </div>
                  </div>

                  {/* Documents requis */}
                  <div>
                    <h4 className="text-xs font-semibold mb-3 uppercase tracking-wider" style={{ color: '#005C39' }}>
                      Documents requis
                    </h4>
                    <div className="space-y-2">
                      {dem.documentsRequis.map((doc, i) => (
                        <div key={i} className="flex items-center gap-2 p-2.5 rounded-lg"
                          style={{ background: '#F4F7F5' }}>
                          <CheckCircle size={13} style={{ color: '#005C39' }} />
                          <span className="text-xs" style={{ color: '#1a2e24' }}>{doc}</span>
                        </div>
                      ))}
                    </div>
                  </div>
                </div>

                <div className="flex justify-end mt-4 pt-4 border-t" style={{ borderColor: '#e0ede7' }}>
                  <Btn variant="danger" size="sm" icon={Trash2} onClick={() => supprimer(dem.id)}>
                    Supprimer
                  </Btn>
                </div>
              </div>
            )}
          </div>
        ))}
      </div>

      {/* Modal création/édition */}
      <Modal
        open={showModal}
        onClose={() => setShowModal(false)}
        title={editMode ? `Modifier — ${form.titre}` : 'Nouvelle démarche'}
        width="640px"
      >
        <div className="space-y-5">
          {/* Infos générales */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div className="sm:col-span-2">
              <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>Titre *</label>
              <input type="text" value={form.titre}
                onChange={(e) => setForm((f) => ({ ...f, titre: e.target.value }))}
                placeholder="Ex: Renouvellement CIN"
                className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none"
                style={{ borderColor: '#e0ede7' }}
              />
            </div>
            <div className="sm:col-span-2">
              <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>Description</label>
              <textarea value={form.description}
                onChange={(e) => setForm((f) => ({ ...f, description: e.target.value }))}
                rows={2} placeholder="Description de la démarche..."
                className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none resize-none"
                style={{ borderColor: '#e0ede7' }}
              />
            </div>
            <div>
              <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>Délai</label>
              <input type="text" value={form.delai}
                onChange={(e) => setForm((f) => ({ ...f, delai: e.target.value }))}
                placeholder="Ex: 10 jours ouvrés"
                className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none"
                style={{ borderColor: '#e0ede7' }}
              />
            </div>
            <div>
              <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>Frais</label>
              <input type="text" value={form.frais}
                onChange={(e) => setForm((f) => ({ ...f, frais: e.target.value }))}
                placeholder="Ex: Gratuit ou 150 MAD"
                className="w-full text-sm px-3 py-2.5 rounded-xl border outline-none"
                style={{ borderColor: '#e0ede7' }}
              />
            </div>
          </div>

          {/* Étapes */}
          <div>
            <div className="flex items-center justify-between mb-2">
              <label className="text-xs font-semibold" style={{ color: '#005C39' }}>ÉTAPES</label>
              <Btn size="sm" variant="ghost" icon={Plus} onClick={addEtape}>Ajouter</Btn>
            </div>
            <div className="space-y-3">
              {form.etapes.map((etape, i) => (
                <div key={i} className="p-3 rounded-xl" style={{ background: '#F4F7F5', border: '1px solid #e0ede7' }}>
                  <div className="flex items-center gap-2 mb-2">
                    <span className="w-6 h-6 rounded-full flex items-center justify-center text-xs font-bold flex-shrink-0"
                      style={{ background: '#005C39', color: '#C5A059' }}>
                      {i + 1}
                    </span>
                    <input type="text" value={etape.titre}
                      onChange={(e) => updateEtape(i, 'titre', e.target.value)}
                      placeholder="Titre de l'étape"
                      className="flex-1 text-xs px-2 py-1.5 rounded-lg border outline-none bg-white"
                      style={{ borderColor: '#e0ede7' }}
                    />
                    <input type="text" value={etape.duree}
                      onChange={(e) => updateEtape(i, 'duree', e.target.value)}
                      placeholder="Durée"
                      className="w-24 text-xs px-2 py-1.5 rounded-lg border outline-none bg-white"
                      style={{ borderColor: '#e0ede7' }}
                    />
                    <button onClick={() => removeEtape(i)} className="text-red-300 hover:text-red-500">
                      <Trash2 size={13} />
                    </button>
                  </div>
                  <textarea value={etape.description}
                    onChange={(e) => updateEtape(i, 'description', e.target.value)}
                    rows={2} placeholder="Description de l'étape..."
                    className="w-full text-xs px-2 py-1.5 rounded-lg border outline-none resize-none bg-white"
                    style={{ borderColor: '#e0ede7' }}
                  />
                </div>
              ))}
            </div>
          </div>

          {/* Documents requis */}
          <div>
            <div className="flex items-center justify-between mb-2">
              <label className="text-xs font-semibold" style={{ color: '#005C39' }}>DOCUMENTS REQUIS</label>
              <Btn size="sm" variant="ghost" icon={Plus} onClick={addDoc}>Ajouter</Btn>
            </div>
            <div className="space-y-2">
              {form.documentsRequis.map((doc, i) => (
                <div key={i} className="flex items-center gap-2">
                  <input type="text" value={doc}
                    onChange={(e) => updateDoc(i, e.target.value)}
                    placeholder="Nom du document requis"
                    className="flex-1 text-xs px-3 py-2 rounded-lg border outline-none"
                    style={{ borderColor: '#e0ede7' }}
                  />
                  <button onClick={() => removeDoc(i)} className="text-red-300 hover:text-red-500">
                    <Trash2 size={13} />
                  </button>
                </div>
              ))}
            </div>
          </div>

          <div className="flex gap-3 justify-end pt-2">
            <Btn variant="secondary" onClick={() => setShowModal(false)}>Annuler</Btn>
            <BtnGold onClick={sauvegarder} disabled={!form.titre} icon={CheckCircle}>
              {editMode ? 'Enregistrer' : 'Créer la démarche'}
            </BtnGold>
          </div>
        </div>
      </Modal>
    </PageWrapper>
  );
}