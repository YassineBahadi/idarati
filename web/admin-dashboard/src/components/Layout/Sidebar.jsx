import React from 'react'
import { NavLink, useNavigate } from 'react-router-dom'
import { LayoutDashboard, Users, Server, BarChart3, LogOut, Shield } from 'lucide-react'

const Sidebar = () => {
  const navigate = useNavigate()

  const menuItems = [
    { path: '/', icon: LayoutDashboard, label: 'Tableau de bord' },
    { path: '/users', icon: Users, label: 'Utilisateurs' },
    { path: '/services', icon: Server, label: 'Services' },
    { path: '/analytics', icon: BarChart3, label: 'Analytiques' },
  ]

  const handleLogout = () => {
    localStorage.removeItem('access_token')
    localStorage.removeItem('user')
    localStorage.removeItem('auth')
    navigate('/login')
  }

  return (
    <div className="w-64 bg-primary text-white flex flex-col shadow-xl">
      <div className="p-6 border-b border-tertiary">
        <div className="flex items-center space-x-2">
          <Shield size={32} />
          <div>
            <h1 className="text-xl font-bold">IDARATI</h1>
            <p className="text-xs text-secondary">Administration globale</p>
          </div>
        </div>
      </div>
      
      <nav className="flex-1 px-4 py-6 space-y-1">
        {menuItems.map((item) => (
          <NavLink
            key={item.path}
            to={item.path}
            className={({ isActive }) =>
              `flex items-center space-x-3 px-4 py-3 rounded-lg transition-all duration-200 ${
                isActive
                  ? 'bg-secondary text-white shadow-lg'
                  : 'hover:bg-tertiary hover:bg-opacity-50'
              }`
            }
          >
            <item.icon size={20} />
            <span className="font-medium">{item.label}</span>
          </NavLink>
        ))}
      </nav>
      
      <div className="p-4 border-t border-tertiary">
        <button
          onClick={handleLogout}
          className="flex items-center space-x-3 px-4 py-3 w-full rounded-lg hover:bg-tertiary transition-all duration-200"
        >
          <LogOut size={20} />
          <span>Déconnexion</span>
        </button>
      </div>
    </div>
  )
}

export default Sidebar