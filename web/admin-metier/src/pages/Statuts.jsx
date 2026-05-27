import { useState } from 'react';
import { RefreshCw, CheckCircle, Save } from 'lucide-react';
import { dossiers } from '../data/mockData';
import { Badge, PageWrapper, Btn, BtnGold } from '../components/ui';

const statutOptions = [
  { value: 'en_attente', label: 'En attente', description: 'Dossier reçu, en attente de traitement' },
  { value: 'en_traitement', label: 'En traitement', description: 'L\'agent traite actuellement le dossier' },
  { value: 'incomplet', label: 'Incomplet', description: 'Documents manquants ou invalides' },
  { value: 'approuve', label: 'Approuvé', description: 'Dossier complet et validé' },
  { value: 'rejete', label: 'Rejeté', description: 'Dossier refusé (motif requis)' },
];

export default function Statuts() {
  const [rows, setRows] = useState(dossiers.map((d) => ({ ...d, newStatut: d.statut, note: d.notes || '', modified: false })));
  const [saved, setSaved] = useState([]);

  const updateRow = (id, field, value) => {
    setRows((prev) =>
      prev.map((r) => r.id === id ? { ...r, [field]: value, modified: true } : r)
    );
  };

  const saveRow = (id) => {
    const row = rows.find((r) => r.id === id);
    setSaved((prev) => [...prev, `Statut de ${row.citoyen} mis à jour : ${row.newStatut}`]);
    setRows((prev) => prev.map((r) => r.id === id ? { ...r, statut: r.newStatut, modified: false } : r));
    setTimeout(() => setSaved((prev) => prev.slice(1)), 3500);
  };

  const saveAll = () => {
    const modified = rows.filter((r) => r.modified);
    setRows((prev) => prev.map((r) => ({ ...r, statut: r.newStatut, modified: false })));
    setSaved([`${modified.length} statut(s) mis à jour avec succès.`]);
    setTimeout(() => setSaved([]), 4000);
  };

  const hasModified = rows.some((r) => r.modified);

  return (
    <PageWrapper>
      {/* Toasts */}
      <div className="space-y-2">
        {saved.map((s, i) => (
          <div key={i} className="flex items-center gap-2 p-3 rounded-xl animate-fade-in text-sm" style={{ background: '#eaf6ef', border: '1px solid #b3d4c4', color: '#005C39' }}>
            <CheckCircle size={14} /> {s}
          </div>
        ))}
      </div>

      {/* Bouton sauvegarder tout */}
      {hasModified && (
        <div
          className="flex items-center justify-between p-4 rounded-xl animate-fade-in"
          style={{ background: '#fef9ec', border: '1px solid #f7c1c1' }}
        >
          <p className="text-sm" style={{ color: '#92630a' }}>
            {rows.filter((r) => r.modified).length} modification(s) en attente
          </p>
          <BtnGold onClick={saveAll} icon={Save}>Tout enregistrer</BtnGold>
        </div>
      )}

      {/* Table statuts */}
      <div className="card p-0 overflow-hidden">
        <div className="px-5 py-4 border-b" style={{ borderColor: '#e0ede7' }}>
          <h3 className="font-semibold text-sm" style={{ color: '#005C39', fontFamily: "'Playfair Display', serif" }}>
            Mise à jour des statuts de demandes
          </h3>
          <p className="text-xs mt-0.5" style={{ color: '#7a9e8a' }}>Modifiez le statut de chaque dossier et ajoutez une note si nécessaire</p>
        </div>

        <div className="divide-y" style={{ borderColor: '#F4F7F5' }}>
          {rows.map((row) => (
            <div
              key={row.id}
              className="p-5 transition-colors"
              style={{ background: row.modified ? '#fef9ec' : 'white' }}
            >
              <div className="flex flex-col lg:flex-row lg:items-start gap-4">
                {/* Info citoyen */}
                <div className="flex items-center gap-3 lg:w-64 flex-shrink-0">
                  <div
                    className="w-10 h-10 rounded-xl flex items-center justify-center text-xs font-bold flex-shrink-0"
                    style={{ background: '#e0ede7', color: '#005C39' }}
                  >
                    {row.citoyen.split(' ').map((n) => n[0]).join('').slice(0, 2)}
                  </div>
                  <div>
                    <p className="text-sm font-medium" style={{ color: '#1a2e24' }}>{row.citoyen}</p>
                    <p className="text-xs" style={{ color: '#7a9e8a' }}>{row.demarche}</p>
                    <p className="text-xs" style={{ color: '#7a9e8a' }}>{row.cin}</p>
                  </div>
                </div>

                {/* Statut actuel */}
                <div className="flex-shrink-0 flex flex-col gap-1">
                  <p className="text-xs" style={{ color: '#7a9e8a' }}>Statut actuel</p>
                  <Badge statut={row.statut} />
                </div>

                <div className="flex items-center" style={{ color: '#b3d4c4' }}>
                  <RefreshCw size={14} />
                </div>

                {/* Nouveau statut */}
                <div className="flex-1">
                  <p className="text-xs mb-1.5" style={{ color: '#7a9e8a' }}>Nouveau statut</p>
                  <div className="flex flex-wrap gap-2">
                    {statutOptions.map((opt) => (
                      <button
                        key={opt.value}
                        onClick={() => updateRow(row.id, 'newStatut', opt.value)}
                        className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-medium transition-all border"
                        style={{
                          background: row.newStatut === opt.value ? '#005C39' : 'white',
                          color: row.newStatut === opt.value ? 'white' : '#7a9e8a',
                          borderColor: row.newStatut === opt.value ? '#005C39' : '#e0ede7',
                        }}
                        title={opt.description}
                      >
                        {row.newStatut === opt.value && <CheckCircle size={11} />}
                        {opt.label}
                      </button>
                    ))}
                  </div>

                  {/* Note */}
                  <div className="mt-3">
                    <input
                      type="text"
                      placeholder="Ajouter une note (optionnel)..."
                      value={row.note}
                      onChange={(e) => updateRow(row.id, 'note', e.target.value)}
                      className="w-full text-xs px-3 py-2 rounded-lg border outline-none"
                      style={{ borderColor: '#e0ede7', color: '#1a2e24' }}
                    />
                  </div>
                </div>

                {/* Bouton save */}
                {row.modified && (
                  <div className="flex-shrink-0 animate-fade-in">
                    <Btn size="sm" onClick={() => saveRow(row.id)} icon={Save}>
                      Enregistrer
                    </Btn>
                  </div>
                )}
              </div>
            </div>
          ))}
        </div>
      </div>
    </PageWrapper>
  );
}