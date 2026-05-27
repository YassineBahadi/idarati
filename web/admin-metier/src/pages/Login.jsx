import { useState } from 'react';
import { Eye, EyeOff, LogIn } from 'lucide-react';
import logo from '../assets/logo.png';

export default function Login({ onLogin }) {
  const [form, setForm]       = useState({ email: '', password: '' });
  const [showPwd, setShowPwd] = useState(false);
  const [error, setError]     = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async () => {
    if (!form.email || !form.password) {
      setError('Veuillez remplir tous les champs.');
      return;
    }
    setLoading(true);
    setError('');
    await new Promise((r) => setTimeout(r, 1200));
    if (form.email === 'admin@idarati.ma' && form.password === '1234') {
      onLogin();
    } else {
      setError('Email ou mot de passe incorrect.');
    }
    setLoading(false);
  };

  return (
    <div
      className="min-h-screen flex items-center justify-center p-4"
      style={{
        background: 'linear-gradient(135deg, #004d30 0%, #005C39 40%, #1B4332 100%)',
      }}
    >
      {/* Cercles décoratifs */}
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        <div
          className="absolute -top-32 -left-32 w-96 h-96 rounded-full opacity-15"
          style={{ background: '#C5A059' }}
        />
        <div
          className="absolute -bottom-20 -right-20 w-72 h-72 rounded-full opacity-15"
          style={{ background: '#C5A059' }}
        />
      </div>

      <div className="relative w-full max-w-md animate-fade-in">

      {/* Logo */}
<div className="flex justify-center mb-8">
  <img
    src={logo}
    alt="IDARATI"
    style={{
      width: '300px',
      height: 'auto',
      objectFit: 'contain',
    }}
  />
</div>

        {/* Card connexion */}
        <div
          className="rounded-2xl p-8"
          style={{
            background: 'rgba(255,255,255,0.97)',
            boxShadow: '0 24px 64px rgba(0,0,0,0.25)',
          }}
        >
          <div className="mb-6">
            <h2
              className="text-xl font-semibold"
              style={{ color: '#005C39', fontFamily: "'Playfair Display', serif" }}
            >
              Connexion
            </h2>
            <p className="text-xs mt-1" style={{ color: '#7a9e8a' }}>
              Espace Admin Métier
            </p>
          </div>

          {/* Erreur */}
          {error && (
            <div
              className="mb-4 p-3 rounded-xl text-xs"
              style={{ background: '#fef0f0', color: '#8b1a1a', border: '1px solid #f7c1c1' }}
            >
              {error}
            </div>
          )}

          {/* Email */}
          <div className="mb-4">
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Email professionnel
            </label>
            <input
              type="email"
              value={form.email}
              onChange={(e) => setForm((f) => ({ ...f, email: e.target.value }))}
              placeholder="admin@idarati.ma"
              className="w-full text-sm px-4 py-3 rounded-xl border outline-none transition-all"
              style={{ borderColor: '#e0ede7', color: '#1a2e24' }}
              onFocus={(e) => (e.target.style.borderColor = '#005C39')}
              onBlur={(e)  => (e.target.style.borderColor = '#e0ede7')}
              onKeyDown={(e) => e.key === 'Enter' && handleSubmit()}
            />
          </div>

          {/* Mot de passe */}
          <div className="mb-6">
            <label className="block text-xs font-medium mb-1.5" style={{ color: '#005C39' }}>
              Mot de passe
            </label>
            <div className="relative">
              <input
                type={showPwd ? 'text' : 'password'}
                value={form.password}
                onChange={(e) => setForm((f) => ({ ...f, password: e.target.value }))}
                placeholder="••••••••"
                className="w-full text-sm px-4 py-3 rounded-xl border outline-none pr-11 transition-all"
                style={{ borderColor: '#e0ede7', color: '#1a2e24' }}
                onFocus={(e) => (e.target.style.borderColor = '#005C39')}
                onBlur={(e)  => (e.target.style.borderColor = '#e0ede7')}
                onKeyDown={(e) => e.key === 'Enter' && handleSubmit()}
              />
              <button
                type="button"
                onClick={() => setShowPwd(!showPwd)}
                className="absolute right-3 top-1/2 -translate-y-1/2 transition-colors"
                style={{ color: '#7a9e8a' }}
              >
                {showPwd ? <EyeOff size={16} /> : <Eye size={16} />}
              </button>
            </div>
          </div>

          {/* Bouton connexion */}
          <button
            onClick={handleSubmit}
            disabled={loading}
            className="w-full py-3 rounded-xl text-sm font-semibold flex items-center justify-center gap-2 transition-all hover:opacity-90 active:scale-95 disabled:opacity-60"
            style={{ background: '#005C39', color: 'white' }}
          >
            {loading ? (
              <>
                <svg className="animate-spin w-4 h-4" viewBox="0 0 24 24" fill="none">
                  <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
                  <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8v8z" />
                </svg>
                Connexion en cours...
              </>
            ) : (
              <><LogIn size={16} /> Se connecter</>
            )}
          </button>
        </div>
      </div>
    </div>
  );
}