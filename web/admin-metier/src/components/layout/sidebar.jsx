import logo from '../../assets/logo.png';
import { NavLink, useLocation } from 'react-router-dom';
import {
  LayoutDashboard, Calendar, UserCheck, UserX,
  FolderOpen, Bell, BookOpen, LogOut, ChevronRight
} from 'lucide-react';
import { agent } from '../../data/mockData';

const sections = [
  {
    label: 'PRINCIPAL',
    items: [
      { to: '/', icon: LayoutDashboard, label: 'Tableau de bord' },
    ],
  },
  {
    label: 'RENDEZ-VOUS',
    items: [
      { to: '/rendez-vous', icon: Calendar, label: 'Calendrier RDV' },
      { to: '/presence', icon: UserCheck, label: 'Valider présence' },
      { to: '/absences', icon: UserX, label: 'Gérer absences' },
    ],
  },
  {
    label: 'DOSSIERS',
    items: [
      { to: '/dossiers', icon: FolderOpen, label: 'Dossiers citoyens' },
    ],
  },
  {
    label: 'DÉMARCHES',
    items: [
      { to: '/demarches', icon: BookOpen, label: 'Fiches démarches' },
    ],
  },
  {
  label: 'COMMUNICATION',
  items: [
    { to: '/notifications', icon: Bell, label: 'Notifications' },
  ],
},
];

export default function Sidebar({ collapsed, setCollapsed, onLogout }) {
  const location = useLocation();

  return (
    <aside
      className="fixed top-0 left-0 h-screen flex flex-col z-50 transition-all duration-300"
      style={{
        width: collapsed ? '72px' : '256px',
        background: 'linear-gradient(180deg, #005C39 0%, #1B4332 100%)',
        boxShadow: '4px 0 24px rgba(0,92,57,0.15)',
      }}
    >
    {/* Logo */}
<div className="flex items-center justify-between px-3 py-3 border-b border-white/10">
  {!collapsed ? (
    <div className="flex flex-col">
      <img
        src={logo}
        alt="IDARATI"
        style={{
          width: '200px',
          height: 'auto',
          objectFit: 'contain',
        }}
      />
      <p className="text-xs font-medium mt-1 px-1" style={{ color: '#C5A059' }}>
        Admin Métier
      </p>
    </div>
  ) : (
    <img
      src={logo}
      alt="IDARATI"
      style={{
        width: '42px',
        height: '42px',
        objectFit: 'cover',
        objectPosition: 'left center',
      }}
    />
  )}
  <button
    onClick={() => setCollapsed(!collapsed)}
    className="ml-auto text-white/50 hover:text-white transition-colors flex-shrink-0"
  >
    <ChevronRight
      size={16}
      style={{
        transform: collapsed ? 'rotate(0deg)' : 'rotate(180deg)',
        transition: 'transform 0.3s',
      }}
    />
  </button>
</div>

      {/* Navigation */}
      <nav className="flex-1 overflow-y-auto py-4 px-2">
        {sections.map((section) => (
          <div key={section.label} className="mb-5">
            {!collapsed && (
              <p
                className="text-xs font-semibold px-3 mb-2 tracking-widest"
                style={{ color: 'rgba(197,160,89,0.6)' }}
              >
                {section.label}
              </p>
            )}
            {section.items.map((item) => {
              const Icon = item.icon;
              const isActive = location.pathname === item.to;
              return (
                <NavLink
                  key={item.to}
                  to={item.to}
                  className={`nav-link flex items-center gap-3 px-3 py-2.5 rounded-xl mb-1 text-sm font-medium ${
                    isActive ? 'active' : 'text-white/70'
                  }`}
                  title={collapsed ? item.label : ''}
                >
                  <Icon size={18} className="flex-shrink-0" />
                  {!collapsed && <span>{item.label}</span>}
                </NavLink>
              );
            })}
          </div>
        ))}
      </nav>

      {/* Agent Info */}
      <div className="p-3 border-t border-white/10">
        <div className="flex items-center gap-3 px-2 py-2">
          <div
            className="flex-shrink-0 w-9 h-9 rounded-full flex items-center justify-center text-xs font-semibold"
            style={{ background: 'rgba(197,160,89,0.25)', color: '#C5A059' }}
          >
            {agent.avatar}
          </div>
          {!collapsed && (
            <div className="animate-fade-in flex-1 min-w-0">
              <p className="text-white text-xs font-medium truncate">{agent.nom}</p>
              <p className="text-xs truncate" style={{ color: 'rgba(255,255,255,0.45)' }}>
                {agent.role}
              </p>
            </div>
          )}
          {!collapsed && (
            <button
              onClick={onLogout}
              className="text-white/30 hover:text-white/70 transition-colors"
              title="Se déconnecter"
            >
              <LogOut size={15} />
            </button>
          )}
        </div>
      </div>
    </aside>
  );
}