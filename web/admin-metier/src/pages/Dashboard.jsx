import { Calendar, Users, FileText, Bell, CheckCircle, XCircle, Clock, TrendingUp } from 'lucide-react';
import { BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer } from 'recharts';
import { statsJour, statsGraphique, rendezVous, dossiers, statutColors } from '../data/mockData';
import { StatCard, Badge, PageWrapper } from '../components/ui';
import { useNavigate } from 'react-router-dom';

const CustomTooltip = ({ active, payload, label }) => {
  if (active && payload?.length) {
    return (
      <div className="card p-3 text-xs shadow-lg">
        <p className="font-medium mb-1" style={{ color: '#005C39' }}>{label}</p>
        {payload.map((p) => (
          <p key={p.name} style={{ color: p.color }}>
            {p.name === 'dossiers' ? 'Dossiers' : 'RDV'}: <strong>{p.value}</strong>
          </p>
        ))}
      </div>
    );
  }
  return null;
};

export default function Dashboard() {
  const navigate = useNavigate();
  const prochains = rendezVous.filter((r) => r.statut === 'confirme').slice(0, 4);
  const dossiersRecents = dossiers.slice(0, 5);

  return (
    <PageWrapper>
      {/* Welcome */}
      <div
        className="rounded-2xl p-6 flex items-center justify-between"
        style={{ background: 'linear-gradient(135deg, #005C39 0%, #1B4332 100%)' }}
      >
        <div>
          <p className="text-sm mb-1" style={{ color: 'rgba(197,160,89,0.9)' }}>Bonjour 👋</p>
          <h2 className="text-xl font-semibold text-white" style={{ fontFamily: "'Playfair Display', serif" }}>
            Tableau de bord — Agence Casablanca Centre
          </h2>
          <p className="text-sm mt-1" style={{ color: 'rgba(255,255,255,0.6)' }}>
            {statsJour.rdvTotal} rendez-vous aujourd'hui · {statsJour.dossiersPendants} dossiers en attente
          </p>
        </div>
        <div
          className="hidden md:flex items-center justify-center w-16 h-16 rounded-2xl"
          style={{ background: 'rgba(197,160,89,0.2)' }}
        >
          <TrendingUp size={28} style={{ color: '#C5A059' }} />
        </div>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <StatCard icon={Calendar} label="RDV du jour" value={statsJour.rdvTotal} color="#005C39" sub="programmés" />
        <StatCard icon={CheckCircle} label="Présents" value={statsJour.rdvPresents} color="#16a34a" sub="validés" />
        <StatCard icon={XCircle} label="Absents" value={statsJour.rdvAbsents} color="#dc2626" sub="à replanifier" />
        <StatCard icon={FileText} label="Dossiers traités" value={statsJour.dossiersTraites} color="#C5A059" sub="cette semaine" />
      </div>

      {/* Chart + prochains RDV */}
      <div className="grid grid-cols-1 lg:grid-cols-5 gap-4">
        {/* Chart */}
        <div className="card p-5 lg:col-span-3">
          <div className="flex items-center justify-between mb-4">
            <h3 className="font-semibold text-sm" style={{ color: '#005C39' }}>Activité de la semaine</h3>
            <div className="flex items-center gap-4 text-xs" style={{ color: '#7a9e8a' }}>
              <span className="flex items-center gap-1.5">
                <span className="w-3 h-3 rounded-sm inline-block" style={{ background: '#005C39' }} />
                Dossiers
              </span>
              <span className="flex items-center gap-1.5">
                <span className="w-3 h-3 rounded-sm inline-block" style={{ background: '#C5A059' }} />
                RDV
              </span>
            </div>
          </div>
          <ResponsiveContainer width="100%" height={200}>
            <BarChart data={statsGraphique} barSize={10} barGap={4}>
              <XAxis dataKey="jour" tick={{ fontSize: 11, fill: '#7a9e8a' }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fontSize: 11, fill: '#7a9e8a' }} axisLine={false} tickLine={false} />
              <Tooltip content={<CustomTooltip />} cursor={{ fill: 'rgba(0,92,57,0.04)' }} />
              <Bar dataKey="dossiers" fill="#005C39" radius={[4, 4, 0, 0]} />
              <Bar dataKey="rdv" fill="#C5A059" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </div>

        {/* Prochains RDV */}
        <div className="card p-5 lg:col-span-2">
          <div className="flex items-center justify-between mb-4">
            <h3 className="font-semibold text-sm" style={{ color: '#005C39' }}>Prochains rendez-vous</h3>
            <button
              onClick={() => navigate('/rendez-vous')}
              className="text-xs font-medium transition-colors hover:underline"
              style={{ color: '#C5A059' }}
            >
              Voir tous
            </button>
          </div>
          <div className="space-y-3">
            {prochains.map((rdv) => (
              <div key={rdv.id} className="flex items-center gap-3 p-2.5 rounded-xl" style={{ background: '#F4F7F5' }}>
                <div
                  className="flex-shrink-0 w-10 h-10 rounded-lg flex items-center justify-center text-xs font-semibold"
                  style={{ background: '#005C39', color: 'white' }}
                >
                  {rdv.heure}
                </div>
                <div className="flex-1 min-w-0">
                  <p className="text-xs font-medium truncate" style={{ color: '#1a2e24' }}>{rdv.citoyen}</p>
                  <p className="text-xs truncate" style={{ color: '#7a9e8a' }}>{rdv.demarche}</p>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Dossiers récents */}
      <div className="card p-5">
        <div className="flex items-center justify-between mb-4">
          <h3 className="font-semibold text-sm" style={{ color: '#005C39' }}>Dossiers récents</h3>
          <button
            onClick={() => navigate('/dossiers')}
            className="text-xs font-medium hover:underline"
            style={{ color: '#C5A059' }}
          >
            Voir tous
          </button>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr style={{ borderBottom: '1px solid #e0ede7' }}>
                {['Citoyen', 'CIN', 'Démarche', 'Date dépôt', 'Statut'].map((h) => (
                  <th key={h} className="text-left pb-3 text-xs font-medium" style={{ color: '#7a9e8a' }}>{h}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {dossiersRecents.map((d) => (
                <tr key={d.id} className="table-row" style={{ borderBottom: '1px solid #F4F7F5' }}>
                  <td className="py-3 font-medium text-xs" style={{ color: '#1a2e24' }}>{d.citoyen}</td>
                  <td className="py-3 text-xs" style={{ color: '#7a9e8a' }}>{d.cin}</td>
                  <td className="py-3 text-xs" style={{ color: '#1a2e24' }}>{d.demarche}</td>
                  <td className="py-3 text-xs" style={{ color: '#7a9e8a' }}>{d.dateDepot}</td>
                  <td className="py-3"><Badge statut={d.statut} /></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </PageWrapper>
  );
}