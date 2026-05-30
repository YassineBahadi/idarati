import { useState, useEffect } from 'react';
import { Calendar, FileText, CheckCircle, XCircle, TrendingUp } from 'lucide-react';
import { BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer } from 'recharts';
import { StatCard, PageWrapper } from '../components/ui/index';
import { getStats, getRendezVous, getDossiers } from '../services/api';
import { useNavigate } from 'react-router-dom';

export default function Dashboard() {
  const navigate = useNavigate();
  const [stats, setStats]       = useState(null);
  const [rdvs, setRdvs]         = useState([]);
  const [dossiers, setDossiers] = useState([]);
  const [loading, setLoading]   = useState(true);

  useEffect(() => {
    const fetchAll = async () => {
      try {
        const [statsData, rdvsData, dossiersData] = await Promise.all([
          getStats(),
          getRendezVous(),
          getDossiers(),
        ]);
        setStats(statsData);
        setRdvs(Array.isArray(rdvsData) ? rdvsData : []);
        setDossiers(Array.isArray(dossiersData) ? dossiersData : []);
      } catch (err) {
        console.error('Erreur chargement dashboard:', err);
      } finally {
        setLoading(false);
      }
    };
    fetchAll();
  }, []);

  const prochains       = rdvs.filter((r) => r.statut === 'PLANIFIE').slice(0, 4);
  const dossiersRecents = dossiers.slice(0, 5);

  const chartData = [
    { statut: 'En attente', value: dossiers.filter((d) => d.statut === 'EN_ATTENTE').length },
    { statut: 'Incomplet',  value: dossiers.filter((d) => d.statut === 'DOCUMENTS_EN_ATTENTE').length },
    { statut: 'En cours',   value: dossiers.filter((d) => d.statut === 'EN_COURS').length },
    { statut: 'Approuvé',   value: dossiers.filter((d) => d.statut === 'ACCEPTEE').length },
    { statut: 'Rejeté',     value: dossiers.filter((d) => d.statut === 'REFUSEE').length },
  ];

  if (loading) {
    return (
      <PageWrapper>
        <div className="flex items-center justify-center py-20">
          <div className="text-center">
            <div className="w-10 h-10 rounded-full border-4 animate-spin mx-auto mb-4"
              style={{ borderColor: '#005C39', borderTopColor: 'transparent' }} />
            <p className="text-sm" style={{ color: '#7a9e8a' }}>Chargement...</p>
          </div>
        </div>
      </PageWrapper>
    );
  }

  return (
    <PageWrapper>

      {/* Welcome */}
      <div className="rounded-2xl p-6 flex items-center justify-between"
        style={{ background: 'linear-gradient(135deg, #005C39 0%, #1B4332 100%)' }}>
        <div>
          <p className="text-sm mb-1" style={{ color: 'rgba(197,160,89,0.9)' }}>Bonjour 👋</p>
          <h2 className="text-xl font-semibold text-white"
            style={{ fontFamily: "'Playfair Display', serif" }}>
            Tableau de bord — Agence Casablanca Centre
          </h2>
          <p className="text-sm mt-1" style={{ color: 'rgba(255,255,255,0.6)' }}>
            {stats?.rdv_total || 0} rendez-vous aujourd'hui · {stats?.dossiers_en_attente || 0} dossiers en attente
          </p>
        </div>
        <div className="hidden md:flex items-center justify-center w-16 h-16 rounded-2xl"
          style={{ background: 'rgba(197,160,89,0.2)' }}>
          <TrendingUp size={28} style={{ color: '#C5A059' }} />
        </div>
      </div>

      {/* Stats Cards */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <StatCard icon={Calendar} label="RDV du jour"
          value={stats?.rdv_total || 0} color="#005C39" sub="programmés" />
        <StatCard icon={CheckCircle} label="Présents"
          value={stats?.rdv_presents || 0} color="#16a34a" sub="validés" />
        <StatCard icon={XCircle} label="Absents"
          value={stats?.rdv_absents || 0} color="#dc2626" sub="à replanifier" />
        <StatCard icon={FileText} label="Dossiers traités"
          value={stats?.dossiers_traites || 0} color="#C5A059" sub="total" />
      </div>

      {/* Graphique + RDV */}
      <div className="grid grid-cols-1 lg:grid-cols-5 gap-4">

        {/* Graphique */}
        <div className="card p-5 lg:col-span-3">
          <h3 className="font-semibold text-sm mb-4" style={{ color: '#005C39' }}>
            Activité — Dossiers par statut
          </h3>
          <ResponsiveContainer width="100%" height={200}>
            <BarChart data={chartData} barSize={30}>
              <XAxis dataKey="statut"
                tick={{ fontSize: 10, fill: '#7a9e8a' }}
                axisLine={false} tickLine={false} />
              <YAxis
                tick={{ fontSize: 11, fill: '#7a9e8a' }}
                axisLine={false} tickLine={false} />
              <Tooltip />
              <Bar dataKey="value" fill="#005C39" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </div>

        {/* Prochains RDV */}
        <div className="card p-5 lg:col-span-2">
          <div className="flex items-center justify-between mb-4">
            <h3 className="font-semibold text-sm" style={{ color: '#005C39' }}>
              Prochains rendez-vous
            </h3>
            <button onClick={() => navigate('/rendez-vous')}
              className="text-xs font-medium hover:underline"
              style={{ color: '#C5A059' }}>
              Voir tous
            </button>
          </div>
          {prochains.length === 0 ? (
            <p className="text-sm text-center py-6" style={{ color: '#7a9e8a' }}>
              Aucun rendez-vous aujourd'hui
            </p>
          ) : (
            <div className="space-y-3">
              {prochains.map((rdv) => (
                <div key={rdv.id} className="flex items-center gap-3 p-2.5 rounded-xl"
                  style={{ background: '#F4F7F5' }}>
                  <div className="flex-shrink-0 w-10 h-10 rounded-lg flex items-center justify-center text-xs font-semibold"
                    style={{ background: '#005C39', color: 'white' }}>
                    {rdv.heure}
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-xs font-medium truncate" style={{ color: '#1a2e24' }}>
                      {rdv.citoyen}
                    </p>
                    <p className="text-xs truncate" style={{ color: '#7a9e8a' }}>
                      {rdv.demarche}
                    </p>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>

      </div>

      {/* Dossiers récents */}
      <div className="card p-5">
        <div className="flex items-center justify-between mb-4">
          <h3 className="font-semibold text-sm" style={{ color: '#005C39' }}>
            Dossiers récents
          </h3>
          <button onClick={() => navigate('/dossiers')}
            className="text-xs font-medium hover:underline"
            style={{ color: '#C5A059' }}>
            Voir tous
          </button>
        </div>
        {dossiersRecents.length === 0 ? (
          <p className="text-sm text-center py-6" style={{ color: '#7a9e8a' }}>
            Aucun dossier disponible
          </p>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr style={{ borderBottom: '1px solid #e0ede7' }}>
                  {['Citoyen', 'CIN', 'Démarche', 'Date', 'Statut'].map((h) => (
                    <th key={h} className="text-left pb-3 text-xs font-medium"
                      style={{ color: '#7a9e8a' }}>{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {dossiersRecents.map((d) => (
                  <tr key={d.id} style={{ borderBottom: '1px solid #F4F7F5' }}>
                    <td className="py-3 font-medium text-xs" style={{ color: '#1a2e24' }}>
                      {d.citoyen}
                    </td>
                    <td className="py-3 text-xs" style={{ color: '#7a9e8a' }}>{d.cin}</td>
                    <td className="py-3 text-xs" style={{ color: '#1a2e24' }}>{d.demarche}</td>
                    <td className="py-3 text-xs" style={{ color: '#7a9e8a' }}>
                      {d.date_creation ? d.date_creation.slice(0, 10) : '-'}
                    </td>
                    <td className="py-3">
                      <span className="px-2 py-0.5 rounded-full text-xs font-medium"
                        style={{
                          background: d.statut === 'ACCEPTEE'   ? '#eaf6ef' :
                                      d.statut === 'EN_ATTENTE'  ? '#fff8e1' :
                                      d.statut === 'REFUSEE'     ? '#fef0f0' : '#e8f4fd',
                          color:      d.statut === 'ACCEPTEE'   ? '#155724' :
                                      d.statut === 'EN_ATTENTE'  ? '#92630a' :
                                      d.statut === 'REFUSEE'     ? '#8b1a1a' : '#0d4c82',
                        }}>
                        {d.statut}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

    </PageWrapper>
  );
}