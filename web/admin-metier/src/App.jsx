import { useState } from 'react';
import { BrowserRouter, Routes, Route, useLocation } from 'react-router-dom';
import Sidebar from './components/layout/Sidebar';
import Topbar  from './components/layout/Topbar';
import Login         from './pages/Login';
import Dashboard     from './pages/Dashboard';
import RendezVous    from './pages/RendezVous';
import Presence      from './pages/Presence';
import Absences      from './pages/Absences';
import Dossiers      from './pages/Dossiers';
import Demarches     from './pages/Demarches';
import Notifications from './pages/Notifications';
import Corrections   from './pages/Corrections';
import { rendezVous as rdvInit } from './data/mockData';

function AppLayout({ onLogout }) {
  const [collapsed, setCollapsed]   = useState(false);
  const [rdvs, setRdvs]             = useState(rdvInit);
  const location                    = useLocation();
  const sidebarWidth                = collapsed ? 72 : 256;

  const updateRdvStatut = (id, statut) => {
    setRdvs((prev) => prev.map((r) => r.id === id ? { ...r, statut } : r));
  };

  return (
    <div className="min-h-screen" style={{ background: '#F4F7F5' }}>
      <Sidebar collapsed={collapsed} setCollapsed={setCollapsed} onLogout={onLogout} />
      <div
        className="transition-all duration-300 flex flex-col min-h-screen"
        style={{ marginLeft: sidebarWidth }}
      >
        <Topbar pathname={location.pathname} />
        <main className="flex-1 p-6">
          <Routes>
            <Route path="/"              element={<Dashboard />} />
            <Route path="/rendez-vous"   element={<RendezVous rdvs={rdvs} />} />
            <Route path="/presence"      element={<Presence rdvs={rdvs} updateRdvStatut={updateRdvStatut} />} />
            <Route path="/absences"      element={<Absences rdvs={rdvs} updateRdvStatut={updateRdvStatut} />} />
            <Route path="/dossiers"      element={<Dossiers />} />
            <Route path="/demarches"     element={<Demarches />} />
            <Route path="/notifications" element={<Notifications />} />
            <Route path="/corrections"   element={<Corrections />} />
          </Routes>
        </main>
      </div>
    </div>
  );
}

export default function App() {
  const [isLoggedIn, setIsLoggedIn] = useState(false);

  if (!isLoggedIn) {
    return <Login onLogin={() => setIsLoggedIn(true)} />;
  }

  return (
    <BrowserRouter>
      <AppLayout onLogout={() => setIsLoggedIn(false)} />
    </BrowserRouter>
  );
}