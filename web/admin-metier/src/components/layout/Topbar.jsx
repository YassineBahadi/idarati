import { Bell, Search } from 'lucide-react';
import { agent } from '../../data/mockData';

const pageTitles = {
  '/': 'Tableau de bord',
  '/rendez-vous': 'Calendrier des rendez-vous',
  '/presence': 'Validation de présence',
  '/absences': 'Gestion des absences',
  '/dossiers': 'Dossiers citoyens',
  '/documents': 'Vérification des documents',
  '/statuts': 'Mise à jour des statuts',
  '/demarches': 'Fiches démarches',
  '/notifications': 'Notifications citoyens',
  '/corrections': 'Demandes de correction',
};

export default function Topbar({ pathname }) {
  const title = pageTitles[pathname] || 'IDARATI';
  const today = new Date().toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });

  return (
    <header
      className="flex items-center justify-between px-6 py-4"
      style={{ background: 'white', borderBottom: '1px solid #e0ede7' }}
    >
      <div>
        <h1 className="text-lg font-semibold" style={{ color: '#005C39', fontFamily: "'Playfair Display', serif" }}>
          {title}
        </h1>
        <p className="text-xs capitalize mt-0.5" style={{ color: '#7a9e8a' }}>{today}</p>
      </div>

      <div className="flex items-center gap-3">
        {/* Search */}
        <div
          className="flex items-center gap-2 px-3 py-2 rounded-xl text-sm"
          style={{ background: '#F4F7F5', color: '#7a9e8a', minWidth: '200px' }}
        >
          <Search size={15} />
          <span className="text-xs">Rechercher...</span>
        </div>

        {/* Notification bell */}
        <button
          className="relative w-9 h-9 rounded-xl flex items-center justify-center transition-colors hover:bg-gray-50"
          style={{ border: '1px solid #e0ede7' }}
        >
          <Bell size={17} style={{ color: '#005C39' }} />
          <span
            className="absolute top-1.5 right-1.5 w-2 h-2 rounded-full"
            style={{ background: '#C5A059' }}
          />
        </button>

        {/* Service badge */}
        <div
          className="hidden md:flex items-center gap-2 px-3 py-1.5 rounded-xl text-xs font-medium"
          style={{ background: '#F4F7F5', color: '#005C39', border: '1px solid #e0ede7' }}
        >
          <div className="w-2 h-2 rounded-full" style={{ background: '#005C39' }} />
          {agent.service}
        </div>
      </div>
    </header>
  );
}