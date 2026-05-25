import React, { useState, useEffect } from 'react'
import { Edit2, Trash2, UserCheck, UserX, Shield, Mail, Phone } from 'lucide-react'

const UsersList = ({ onEdit }) => {
  const [users, setUsers] = useState([])
  const [searchTerm, setSearchTerm] = useState('')
  const [filterRole, setFilterRole] = useState('all')

  // Données mockées
  useEffect(() => {
    const mockUsers = [
      { id: 1, name: 'Ahmed Benali', email: 'ahmed@email.com', phone: '0612345678', role: 'citoyen', status: 'actif', createdAt: '2024-01-15' },
      { id: 2, name: 'Fatima Zahra', email: 'fatima@email.com', phone: '0623456789', role: 'citoyen', status: 'actif', createdAt: '2024-01-20' },
      { id: 3, name: 'Karim El Mansouri', email: 'karim@email.com', phone: '0634567890', role: 'agent_cin', status: 'actif', createdAt: '2024-01-25' },
      { id: 4, name: 'Nadia Tazi', email: 'nadia@email.com', phone: '0645678901', role: 'agent_passeport', status: 'inactif', createdAt: '2024-02-01' },
      { id: 5, name: 'Mohamed Amine', email: 'mohamed@email.com', phone: '0656789012', role: 'agent_etat_civil', status: 'actif', createdAt: '2024-02-05' },
    ]
    setUsers(mockUsers)
  }, [])

  const handleDelete = (userId, userName) => {
    if (window.confirm(`Êtes-vous sûr de vouloir supprimer l'utilisateur "${userName}" ?`)) {
      setUsers(users.filter(u => u.id !== userId))
    }
  }

  const getRoleLabel = (role) => {
    const roles = {
      citoyen: 'Citoyen',
      agent_cin: 'Agent CIN',
      agent_passeport: 'Agent Passeport',
      agent_etat_civil: 'Agent État civil',
      admin: 'Administrateur'
    }
    return roles[role] || role
  }

  const getRoleColor = (role) => {
    const colors = {
      citoyen: 'bg-blue-100 text-blue-700',
      agent_cin: 'bg-green-100 text-green-700',
      agent_passeport: 'bg-purple-100 text-purple-700',
      agent_etat_civil: 'bg-orange-100 text-orange-700',
      admin: 'bg-red-100 text-red-700'
    }
    return colors[role] || 'bg-gray-100 text-gray-700'
  }

  const filteredUsers = users.filter(user => {
    const matchesSearch = user.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
                         user.email.toLowerCase().includes(searchTerm.toLowerCase())
    const matchesRole = filterRole === 'all' || user.role === filterRole
    return matchesSearch && matchesRole
  })

  return (
    <div className="bg-white rounded-xl shadow-lg overflow-hidden">
      <div className="p-4 border-b border-gray-200 bg-neutral">
        <div className="flex flex-col sm:flex-row gap-4">
          <div className="flex-1">
            <input
              type="text"
              placeholder="Rechercher par nom ou email..."
              className="input-field"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          <select
            className="input-field w-full sm:w-48"
            value={filterRole}
            onChange={(e) => setFilterRole(e.target.value)}
          >
            <option value="all">Tous les rôles</option>
            <option value="citoyen">Citoyens</option>
            <option value="agent_cin">Agents CIN</option>
            <option value="agent_passeport">Agents Passeport</option>
            <option value="agent_etat_civil">Agents État civil</option>
          </select>
        </div>
      </div>
      
      <div className="overflow-x-auto">
        <table className="w-full">
          <thead className="bg-primary text-white">
            <tr>
              <th className="px-6 py-3 text-left">Utilisateur</th>
              <th className="px-6 py-3 text-left">Contact</th>
              <th className="px-6 py-3 text-left">Rôle</th>
              <th className="px-6 py-3 text-left">Statut</th>
              <th className="px-6 py-3 text-left">Date inscription</th>
              <th className="px-6 py-3 text-left">Actions</th>
            </tr>
          </thead>
          <tbody>
            {filteredUsers.map((user) => (
              <tr key={user.id} className="border-b border-gray-200 hover:bg-neutral transition-colors">
                <td className="px-6 py-4">
                  <div className="font-medium text-gray-900">{user.name}</div>
                </td>
                <td className="px-6 py-4">
                  <div className="flex flex-col space-y-1">
                    <div className="flex items-center space-x-1 text-sm text-gray-600">
                      <Mail size={14} />
                      <span>{user.email}</span>
                    </div>
                    <div className="flex items-center space-x-1 text-sm text-gray-600">
                      <Phone size={14} />
                      <span>{user.phone}</span>
                    </div>
                  </div>
                </td>
                <td className="px-6 py-4">
                  <span className={`px-2 py-1 rounded-full text-xs font-medium ${getRoleColor(user.role)}`}>
                    {getRoleLabel(user.role)}
                  </span>
                </td>
                <td className="px-6 py-4">
                  {user.status === 'actif' ? (
                    <span className="flex items-center space-x-1 text-green-600">
                      <UserCheck size={16} />
                      <span>Actif</span>
                    </span>
                  ) : (
                    <span className="flex items-center space-x-1 text-red-600">
                      <UserX size={16} />
                      <span>Inactif</span>
                    </span>
                  )}
                </td>
                <td className="px-6 py-4 text-sm text-gray-600">
                  {new Date(user.createdAt).toLocaleDateString('fr-FR')}
                </td>
                <td className="px-6 py-4">
                  <div className="flex space-x-2">
                    <button
                      onClick={() => onEdit(user)}
                      className="p-2 hover:bg-neutral rounded-lg transition-colors"
                      title="Modifier"
                    >
                      <Edit2 size={18} className="text-secondary" />
                    </button>
                    <button
                      onClick={() => handleDelete(user.id, user.name)}
                      className="p-2 hover:bg-neutral rounded-lg transition-colors"
                      title="Supprimer"
                    >
                      <Trash2 size={18} className="text-red-500" />
                    </button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      
      {filteredUsers.length === 0 && (
        <div className="text-center py-8 text-gray-500">
          Aucun utilisateur trouvé
        </div>
      )}
    </div>
  )
}

export default UsersList