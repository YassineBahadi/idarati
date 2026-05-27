import { X } from 'lucide-react';
import { statutColors } from '../../data/mockData';

// ---- BADGE STATUT ----
export function Badge({ statut, custom }) {
  if (custom) {
    return (
      <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${custom}`}>
        {statut}
      </span>
    );
  }
  const config = statutColors[statut] || { label: statut, class: 'badge-pending' };
  return (
    <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${config.class}`}>
      {config.label}
    </span>
  );
}

// ---- STAT CARD ----
export function StatCard({ icon: Icon, label, value, color, sub }) {
  return (
    <div className="card p-5 flex items-start gap-4">
      <div
        className="w-11 h-11 rounded-xl flex items-center justify-center flex-shrink-0"
        style={{ background: `${color}18` }}
      >
        <Icon size={20} style={{ color }} />
      </div>
      <div>
        <p className="text-xs font-medium mb-1" style={{ color: '#7a9e8a' }}>{label}</p>
        <p className="text-2xl font-semibold" style={{ color: '#1a2e24' }}>{value}</p>
        {sub && <p className="text-xs mt-0.5" style={{ color: '#7a9e8a' }}>{sub}</p>}
      </div>
    </div>
  );
}

// ---- BUTTON ----
export function Btn({ children, onClick, variant = 'primary', size = 'md', icon: Icon, disabled }) {
  const base = 'inline-flex items-center gap-2 font-medium rounded-xl transition-all duration-200 cursor-pointer disabled:opacity-50';
  const sizes = {
    sm: 'px-3 py-1.5 text-xs',
    md: 'px-4 py-2 text-sm',
    lg: 'px-5 py-2.5 text-sm',
  };
  const variants = {
    primary: 'text-white hover:opacity-90 active:scale-95',
    secondary: 'border hover:opacity-80 active:scale-95',
    danger: 'hover:opacity-80 active:scale-95',
    ghost: 'hover:bg-gray-50 active:scale-95',
  };
  const styles = {
    primary: { background: '#005C39', color: 'white' },
    secondary: { background: 'white', color: '#005C39', borderColor: '#e0ede7' },
    danger: { background: '#fef0f0', color: '#8b1a1a' },
    ghost: { background: 'transparent', color: '#005C39' },
  };

  return (
    <button
      onClick={onClick}
      disabled={disabled}
      className={`${base} ${sizes[size]} ${variants[variant]}`}
      style={styles[variant]}
    >
      {Icon && <Icon size={size === 'sm' ? 13 : 15} />}
      {children}
    </button>
  );
}

// ---- GOLD BUTTON ----
export function BtnGold({ children, onClick, icon: Icon, size = 'md' }) {
  const sizes = { sm: 'px-3 py-1.5 text-xs', md: 'px-4 py-2 text-sm', lg: 'px-5 py-2.5 text-sm' };
  return (
    <button
      onClick={onClick}
      className={`inline-flex items-center gap-2 font-medium rounded-xl transition-all duration-200 hover:opacity-90 active:scale-95 ${sizes[size]}`}
      style={{ background: '#C5A059', color: 'white' }}
    >
      {Icon && <Icon size={size === 'sm' ? 13 : 15} />}
      {children}
    </button>
  );
}

// ---- MODAL ----
export function Modal({ open, onClose, title, children, width = '520px' }) {
  if (!open) return null;
  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4"
      style={{ background: 'rgba(27,67,50,0.4)', backdropFilter: 'blur(4px)' }}
      onClick={(e) => e.target === e.currentTarget && onClose()}
    >
      <div
        className="card animate-fade-in w-full"
        style={{ maxWidth: width, maxHeight: '90vh', overflowY: 'auto' }}
      >
        <div className="flex items-center justify-between p-5 border-b" style={{ borderColor: '#e0ede7' }}>
          <h2 className="font-semibold text-base" style={{ color: '#005C39', fontFamily: "'Playfair Display', serif" }}>
            {title}
          </h2>
          <button onClick={onClose} className="text-gray-400 hover:text-gray-600 transition-colors">
            <X size={18} />
          </button>
        </div>
        <div className="p-5">{children}</div>
      </div>
    </div>
  );
}

// ---- PAGE WRAPPER ----
export function PageWrapper({ children }) {
  return <div className="page-enter space-y-6">{children}</div>;
}

// ---- SECTION TITLE ----
export function SectionTitle({ children, sub }) {
  return (
    <div className="mb-5">
      <h2 className="text-xl font-semibold" style={{ color: '#005C39', fontFamily: "'Playfair Display', serif" }}>
        {children}
      </h2>
      {sub && <p className="text-sm mt-0.5" style={{ color: '#7a9e8a' }}>{sub}</p>}
    </div>
  );
}

// ---- EMPTY STATE ----
export function EmptyState({ icon: Icon, message }) {
  return (
    <div className="flex flex-col items-center justify-center py-16 text-center">
      <div className="w-14 h-14 rounded-2xl flex items-center justify-center mb-4" style={{ background: '#F4F7F5' }}>
        <Icon size={24} style={{ color: '#7a9e8a' }} />
      </div>
      <p className="text-sm" style={{ color: '#7a9e8a' }}>{message}</p>
    </div>
  );
}