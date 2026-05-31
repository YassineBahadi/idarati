import React, { useState } from 'react'
import { Edit2, Trash2, Mail, Phone, Search, Filter, ChevronDown, UserCheck, UserX, Building2 } from 'lucide-react'

const UsersList = ({ users, loading, onEdit, onDelete, onUpdateRole }) => {
  const [searchTerm, setSearchTerm] = useState('')
  const [filterRole, setFilterRole] = useState('all')
  const [showFilters, setShowFilters] = useState(false)

  const getRoleLabel = (role) => {
    const roles = {
      'CITOYEN': 'Citoyen',
      'ADMIN_METIER': 'Agent Métier',
      'AGENT_CIN': 'Agent CIN',
      'AGENT_PASSEPORT': 'Agent Passeport',
      'AGENT_ETAT_CIVIL': 'Agent État civil',
      'ADMIN_GLOBAL': 'Admin Global'
    }
    return roles[role] || role
  }

  const getRoleColor = (role) => {
    const colors = {
      'CITOYEN': 'bg-blue-100 text-blue-700',
      'ADMIN_METIER': 'bg-green-100 text-green-700',
      'AGENT_CIN': 'bg-green-100 text-green-700',
      'AGENT_PASSEPORT': 'bg-purple-100 text-purple-700',
      'AGENT_ETAT_CIVIL': 'bg-orange-100 text-orange-700',
      'ADMIN_GLOBAL': 'bg-red-100 text-red-700'
    }
    return colors[role] || 'bg-gray-100 text-gray-700'
  }

  const filteredUsers = users.filter(user => {
    const matchesSearch = searchTerm === '' || 
      user.nom?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      user.prenom?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      user.email?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      user.cin?.toLowerCase().includes(searchTerm.toLowerCase())
    
    const matchesRole = filterRole === 'all' || user.role === filterRole
    
    return matchesSearch && matchesRole
  })

  const roleOptions = [
    { value: 'all', label: 'Tous les rôles' },
    { value: 'CITOYEN', label: 'Citoyens' },
    { value: 'ADMIN_METIER', label: 'Agents Métier' },
    { value: 'AGENT_CIN', label: 'Agents CIN' },
    { value: 'AGENT_PASSEPORT', label: 'Agents Passeport' },
    { value: 'AGENT_ETAT_CIVIL', label: 'Agents État civil' },
    { value: 'ADMIN_GLOBAL', label: 'Admins Global' },
  ]

  if (loading) {
    return (
      <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-8">
        <div className="flex flex-col items-center justify-center gap-3">
          <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary"></div>
          <p className="text-gray-500 text-sm">Chargement des utilisateurs...</p>
        </div>
      </div>
    )
  }

  return (
    <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
      {/* Barre de recherche et filtres */}
      <div className="p-4 border-b border-gray-100 bg-neutral/30">
        <div className="flex flex-col md:flex-row gap-3">
          <div className="flex-1 relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input
              type="text"
              placeholder="Rechercher par nom, prénom, email ou CIN..."
              className="w-full pl-10 pr-4 py-2.5 bg-white border border-gray-200 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent text-sm"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          
          <div className="relative">
            <button
              onClick={() => setShowFilters(!showFilters)}
              className="flex items-center gap-2 px-4 py-2.5 bg-white border border-gray-200 rounded-lg text-sm font-medium text-gray-700 hover:bg-gray-50 transition-colors"
            >
              <Filter size={16} />
              <span>Filtrer</span>
              {filterRole !== 'all' && (
                <span className="ml-1 px-1.5 py-0.5 bg-primary text-white text-xs rounded-full">
                  1
                </span>
              )}
              <ChevronDown size={14} className={`transition-transform ${showFilters ? 'rotate-180' : ''}`} />
            </button>
            
            {showFilters && (
              <div className="absolute right-0 mt-2 w-56 bg-white rounded-lg shadow-lg border border-gray-200 z-10">
                <div className="p-2">
                  {roleOptions.map(option => (
                    <button
                      key={option.value}
                      onClick={() => {
                        setFilterRole(option.value)
                        setShowFilters(false)
                      }}
                      className={`w-full text-left px-3 py-2 rounded-lg text-sm transition-colors ${
                        filterRole === option.value
                          ? 'bg-primary/10 text-primary font-medium'
                          : 'text-gray-700 hover:bg-neutral'
                      }`}
                    >
                      {option.label}
                    </button>
                  ))}
                </div>
              </div>
            )}
          </div>
        </div>
        
        {/* Résultat de recherche */}
        <div className="mt-3 text-xs text-gray-500">
          {filteredUsers.length} utilisateur{filteredUsers.length > 1 ? 's' : ''} trouvé{filteredUsers.length > 1 ? 's' : ''}
          {searchTerm && ` pour "${searchTerm}"`}
          {filterRole !== 'all' && ` • Filtre: ${roleOptions.find(r => r.value === filterRole)?.label}`}
        </div>
      </div>
      
      {/* Tableau responsive */}
      <div className="overflow-x-auto">
        <table className="w-full">
          <thead className="bg-primary text-white">
            <tr>
              <th className="px-5 py-3 text-left text-xs font-semibold uppercase tracking-wider">Utilisateur</th>
              <th className="px-5 py-3 text-left text-xs font-semibold uppercase tracking-wider">Contact</th>
              <th className="px-5 py-3 text-left text-xs font-semibold uppercase tracking-wider">CIN</th>
              <th className="px-5 py-3 text-left text-xs font-semibold uppercase tracking-wider">Rôle</th>
              <th className="px-5 py-3 text-left text-xs font-semibold uppercase tracking-wider">Service</th>
              <th className="px-5 py-3 text-center text-xs font-semibold uppercase tracking-wider w-24">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-gray-100">
            {filteredUsers.map((user) => (
              <tr key={user.id} className="hover:bg-neutral/30 transition-colors">
                <td className="px-5 py-3">
                  <div className="font-medium text-gray-900">{user.nom} {user.prenom}</div>
                  <div className="text-xs text-gray-400">ID: {user.id}</div>
                </td>
                <td className="px-5 py-3">
                  <div className="flex flex-col space-y-0.5">
                    <div className="flex items-center gap-1 text-xs text-gray-600">
                      <Mail size={12} className="text-gray-400" />
                      <span className="truncate max-w-[150px]">{user.email}</span>
                    </div>
                    <div className="flex items-center gap-1 text-xs text-gray-600">
                      <Phone size={12} className="text-gray-400" />
                      <span>{user.telephone}</span>
                    </div>
                  </div>
                </td>
                <td className="px-5 py-3">
                  <span className="font-mono text-sm text-gray-700">{user.cin}</span>
                </td>
                <td className="px-5 py-3">
                  <select
                    value={user.role}
                    onChange={(e) => onUpdateRole(user.id, e.target.value)}
                    className={`px-2 py-1 rounded-full text-xs font-medium border-0 focus:ring-2 focus:ring-primary cursor-pointer ${getRoleColor(user.role)}`}
                  >
                    <option value="CITOYEN">Citoyen</option>
                    <option value="ADMIN_METIER">Agent Métier</option>
                    <option value="AGENT_CIN">Agent CIN</option>
                    <option value="AGENT_PASSEPORT">Agent Passeport</option>
                    <option value="AGENT_ETAT_CIVIL">Agent État civil</option>
                    <option value="ADMIN_GLOBAL">Admin Global</option>
                  </select>
                </td>
                <td className="px-5 py-3">
                  {user.service_nom ? (
                    <span className="inline-flex items-center gap-1 px-2 py-1 bg-neutral rounded-lg text-xs">
                      <Building2 size={10} className="text-secondary" />
                      {user.service_nom}
                    </span>
                  ) : (
                    <span className="text-xs text-gray-400">-</span>
                  )}
                </td>
                <td className="px-5 py-3">
                  <div className="flex items-center justify-center gap-2">
                    <button
                      onClick={() => onEdit(user)}
                      className="p-1.5 hover:bg-neutral rounded-lg transition-colors"
                      title="Modifier"
                    >
                      <Edit2 size={16} className="text-secondary" />
                    </button>
                    <button
                      onClick={() => onDelete(user.id)}
                      className="p-1.5 hover:bg-red-50 rounded-lg transition-colors"
                      title="Supprimer"
                    >
                      <Trash2 size={16} className="text-red-400 hover:text-red-600" />
                    </button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      
      {filteredUsers.length === 0 && (
        <div className="text-center py-12">
          <div className="inline-flex items-center justify-center w-16 h-16 bg-neutral rounded-full mb-4">
            <Search size={28} className="text-gray-400" />
          </div>
          <p className="text-gray-500 font-medium">Aucun utilisateur trouvé</p>
          <p className="text-sm text-gray-400 mt-1">Essayez de modifier vos critères de recherche</p>
        </div>
      )}
    </div>
  )
}

export default UsersList