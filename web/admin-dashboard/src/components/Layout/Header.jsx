import React, { useState } from 'react'
import { Bell, User, Search, Menu, X } from 'lucide-react'

const Header = () => {
  const [showNotifications, setShowNotifications] = useState(false)
  const [showProfile, setShowProfile] = useState(false)

  const notifications = [
    { id: 1, message: 'Nouveau compte citoyen créé', time: 'Il y a 5 min', read: false },
    { id: 2, message: 'Service "CIN" a été modifié', time: 'Il y a 1 heure', read: false },
    { id: 3, message: 'Blocage utilisateur détecté', time: 'Il y a 2 heures', read: true },
  ]

  return (
    <header className="bg-white shadow-sm border-b border-gray-200">
      <div className="flex items-center justify-between px-6 py-4">
        <div className="flex items-center flex-1">
          <div className="relative w-96">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={20} />
            <input
              type="text"
              placeholder="Rechercher un utilisateur, un service..."
              className="w-full pl-10 pr-4 py-2 border border-gray-200 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent"
            />
          </div>
        </div>
        
        <div className="flex items-center space-x-4">
          {/* Notifications */}
          <div className="relative">
            <button
              onClick={() => setShowNotifications(!showNotifications)}
              className="relative p-2 hover:bg-neutral rounded-full transition-colors"
            >
              <Bell size={20} className="text-gray-600" />
              <span className="absolute top-1 right-1 w-2 h-2 bg-secondary rounded-full"></span>
            </button>
            
            {showNotifications && (
              <div className="absolute right-0 mt-2 w-80 bg-white rounded-lg shadow-xl border border-gray-200 z-50">
                <div className="p-3 border-b border-gray-200">
                  <h3 className="font-semibold">Notifications</h3>
                </div>
                <div className="max-h-96 overflow-y-auto">
                  {notifications.map(notif => (
                    <div key={notif.id} className={`p-3 hover:bg-neutral cursor-pointer ${!notif.read ? 'bg-primary/5' : ''}`}>
                      <p className="text-sm">{notif.message}</p>
                      <p className="text-xs text-gray-500 mt-1">{notif.time}</p>
                    </div>
                  ))}
                </div>
              </div>
            )}
          </div>
          
          {/* Profile */}
          <div className="relative">
            <button
              onClick={() => setShowProfile(!showProfile)}
              className="flex items-center space-x-3 hover:bg-neutral rounded-lg p-2 transition-colors"
            >
              <div className="w-8 h-8 bg-secondary rounded-full flex items-center justify-center">
                <User size={18} className="text-white" />
              </div>
              <div className="text-left hidden lg:block">
                <p className="text-sm font-medium">Admin Global</p>
                <p className="text-xs text-gray-500">Super administrateur</p>
              </div>
            </button>
            
            {showProfile && (
              <div className="absolute right-0 mt-2 w-64 bg-white rounded-lg shadow-xl border border-gray-200 z-50">
                <div className="p-3 border-b border-gray-200">
                  <p className="font-semibold">Administrateur global</p>
                  <p className="text-xs text-gray-500">admin@idarati.ma</p>
                </div>
                <div className="p-2">
                  <button className="w-full text-left px-3 py-2 text-sm hover:bg-neutral rounded transition-colors">
                    Mon profil
                  </button>
                  <button className="w-full text-left px-3 py-2 text-sm hover:bg-neutral rounded transition-colors">
                    Paramètres
                  </button>
                </div>
              </div>
            )}
          </div>
        </div>
      </div>
    </header>
  )
}

export default Header