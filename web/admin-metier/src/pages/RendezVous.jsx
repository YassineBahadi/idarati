import { useState, useEffect } from 'react';
import { Calendar, Phone, Search, Filter } from 'lucide-react';
import { Badge, PageWrapper, Btn } from '../components/ui/index';
import { getRendezVous, validerPresence } from '../services/api';
import { useNavigate } from 'react-router-dom';

export default function RendezVous() {
  const [rdvs, setRdvs]           = useState([]);
  const [search, setSearch]       = useState('');
  const [filterStatut, setFilterStatut] = useState('tous');
  const [loading, setLoading]     = useState(true);
  const navigate = useNavigate();

  useEffect(() => {
    const fetchRdvs = async () => {
      try {
        const data = await getRendezVous();
        setRdvs(Array.isArray(data) ? data : []);
      } catch (err) {
        console.error('Erreur:', err);
      } finally {
        setLoading(false);
      }
    };
    fetchRdvs();
  }, []);

  const filtered = rdvs.filter((r) => {
    const matchSearch =
      r.citoyen?.toLowerCase().includes(search.toLowerCase()) ||
      r.cin?.toLowerCase().includes(search.toLowerCase()) ||
      r.demarche?.toLowerCase().includes(search.toLowerCase());
    const matchStatut = filterStatut === 'tous' || r.statut === filterStatut;
    return matchSearch && matchStatut;
  });

  const heures = [...new Set(rdvs.map((r) => r.heure))].sort();

  const countByStatut = (s) => rdvs.filter((r) => r.statut === s).length;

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
      <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
        {[
          { label: 'Total RDV', value: rdvs.length, color: '#005C39', bg: '#eaf6ef' },
          { label: 'Planifiés', value: countByStatut('PLANIFIE'), color: '#0d4c82', bg: '#e8f4fd' },
          { label: 'Terminés', value: countByStatut('TERMINE'), color: '#155724', bg: '#eaf6ef' },
          { label: 'Annulés', value: countByStatut('ANNULE'), color: '#8b1a1a', bg: '#fef0f0' },
        ].map((s) => (
          <div key={s.label} className="card p-4 text-center"
            style={{ background: s.bg, border: 'none' }}>
            <p className="text-2xl font-semibold" style={{ color: s.color }}>{s.value}</p>
            <p className="text-xs mt-1" style={{ color: s.color, opacity: 0.75 }}>{s.label}</p>
          </div>
        ))}
      </div>

      <div className="card p-4 flex flex-col sm:flex-row gap-3">
        <div className="flex-1 flex items-center gap-2 px-3 py-2 rounded-xl"
          style={{ background: '#F4F7F5' }}>
          <Search size={15} style={{ color: '#7a9e8a' }} />
          <input type="text" placeholder="Rechercher..."
            value={search} onChange={(e) => setSearch(e.target.value)}
            className="bg-transparent text-sm w-full outline-none"
            style={{ color: '#1a2e24' }} />
        </div>
        <div className="flex items-center gap-2">
          <Filter size={15} style={{ color: '#7a9e8a' }} />
          <select value={filterStatut} onChange={(e) => setFilterStatut(e.target.value)}
            className="text-sm rounded-xl px-3 py-2 outline-none border"
            style={{ borderColor: '#e0ede7', color: '#005C39', background: 'white' }}>
            <option value="tous">Tous les statuts</option>
            <option value="PLANIFIE">Planifié</option>
            <option value="TERMINE">Terminé</option>
            <option value="ANNULE">Annulé</option>
          </select>
        </div>
      </div>

      {rdvs.length === 0 ? (
        <div className="card p-12 text-center">
          <Calendar size={32} className="mx-auto mb-3" style={{ color: '#b3d4c4' }} />
          <p className="text-sm" style={{ color: '#7a9e8a' }}>Aucun rendez-vous aujourd'hui</p>
          <p className="text-xs mt-1" style={{ color: '#b3d4c4' }}>
            Les rendez-vous apparaîtront ici quand les citoyens prendront des RDV
          </p>
        </div>
      ) : (
        <div className="space-y-4">
          {heures.map((heure) => {
            const rdvsHeure = filtered.filter((r) => r.heure === heure);
            if (rdvsHeure.length === 0) return null;
            return (
              <div key={heure}>
                <div className="flex items-center gap-3 mb-3">
                  <div className="flex items-center gap-2 px-3 py-1 rounded-lg text-xs font-semibold"
                    style={{ background: '#1B4332', color: '#C5A059' }}>
                    <Calendar size={12} />{heure}
                  </div>
                  <div className="flex-1 h-px" style={{ background: '#e0ede7' }} />
                </div>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                  {rdvsHeure.map((rdv) => (
                    <div key={rdv.id} className="card p-4 flex items-center gap-4">
                      <div className="flex-shrink-0 w-11 h-11 rounded-xl flex items-center justify-center text-xs font-semibold"
                        style={{ background: '#e0ede7', color: '#005C39' }}>
                        {rdv.citoyen?.split(' ').map((n) => n[0]).join('').slice(0, 2)}
                      </div>
                      <div className="flex-1 min-w-0">
                        <div className="flex items-center gap-2 mb-1">
                          <p className="font-medium text-sm truncate" style={{ color: '#1a2e24' }}>
                            {rdv.citoyen}
                          </p>
                          <span className="px-2 py-0.5 rounded-full text-xs font-medium"
                            style={{
                              background: rdv.statut === 'PLANIFIE' ? '#e8f4fd' :
                                          rdv.statut === 'TERMINE' ? '#eaf6ef' : '#fef0f0',
                              color: rdv.statut === 'PLANIFIE' ? '#0d4c82' :
                                     rdv.statut === 'TERMINE' ? '#155724' : '#8b1a1a',
                            }}>
                            {rdv.statut}
                          </span>
                        </div>
                        <p className="text-xs truncate" style={{ color: '#7a9e8a' }}>{rdv.demarche}</p>
                        <div className="flex items-center gap-1 mt-1 text-xs" style={{ color: '#7a9e8a' }}>
                          <span style={{ background: '#F4F7F5', borderRadius: '6px', padding: '1px 6px' }}>
                            {rdv.cin}
                          </span>
                          <Phone size={10} className="ml-1" />
                          <span>{rdv.telephone}</span>
                        </div>
                      </div>
                      <div className="flex flex-col gap-1.5">
                        <Btn size="sm" onClick={() => navigate('/presence')}>Valider</Btn>
                        <Btn size="sm" variant="secondary"
                          onClick={() => navigate('/dossiers')}>Dossier</Btn>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            );
          })}
          {filtered.length === 0 && (
            <div className="card p-12 text-center">
              <Calendar size={32} className="mx-auto mb-3" style={{ color: '#b3d4c4' }} />
              <p className="text-sm" style={{ color: '#7a9e8a' }}>Aucun rendez-vous trouvé</p>
            </div>
          )}
        </div>
      )}
    </PageWrapper>
  );
}