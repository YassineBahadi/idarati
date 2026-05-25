import React, { useState } from 'react'
import { X, Plus, Edit2, Trash2, Shield, CheckCircle, XCircle } from 'lucide-react'

const RolesManager = ({ onClose }) => {
  const [roles, setRoles] = useState([
    { id: 1, name: 'Administrateur global', permissions: ['all'], userCount: 1 },
    { id: 2, name: 'Agent CIN', permissions: ['view_cin', 'edit_cin', 'validate_cin'], userCount: 5 },
    { id: 3, name: 'Agent Passeport', permissions: ['view_passeport', 'edit_passeport', 'validate_passeport'], userCount: 3 },
    { id: 4, name: 'Agent État civil', permissions: ['view_etat_civil', 'edit_etat_civil'], userCount: 4 },
    { id: 5, name: 'Citoyen', permissions: ['view_services', 'book_appointment', 'track_request'], userCount: 2402 },
  ])

  const [showAddRole, setShowAddRole] = useState(false)
  const [newRole, setNewRole] = useState({ name: '', permissions: [] })

  const availablePermissions = [
    { id: 'view_cin', label: 'Consulter CIN' },
    { id: 'edit_cin', label: 'Modifier CIN' },
    { id: 'validate_cin', label: 'Valider CIN' },
    { id: 'view_passeport', label: 'Consulter Passeport' },
    { id: 'edit_passeport', label: 'Modifier Passeport' },
    { id: 'validate_passeport', label: 'Valider Passeport' },
    { id: 'view_etat_civil', label: 'Consulter État civil' },
    { id: 'edit_etat_civil', label: 'Modifier État civil' },
    { id: 'manage_users', label: 'Gérer utilisateurs' },
    { id: 'manage_services', label: 'Gérer services' },
    { id: 'view_analytics', label: 'Voir analytiques' },
    { id: 'all', label: 'Toutes les permissions' },
  ]

  const handleDeleteRole = (roleId, roleName) => {
    if (window.confirm(`Êtes-vous sûr de vouloir supprimer le rôle "${roleName}" ?`)) {
      setRoles(roles.filter(r => r.id !== roleId))
    }
  }

  const handleAddRole = () => {
    if (newRole.name.trim()) {
      setRoles([...roles, {
        id: roles.length + 1,
        name: newRole.name,
        permissions: newRole.permissions,
        userCount: 0
      }])
      setNewRole({ name: '', permissions: [] })
      setShowAddRole(false)
    }
  }

  const togglePermission = (permissionId) => {
    setNewRole(prev => ({
      ...prev,
      permissions: prev.permissions.includes(permissionId)
        ? prev.permissions.filter(p => p !== permissionId)
        : [...prev.permissions, permissionId]
    }))
  }

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div className="bg-white rounded-xl shadow-xl max-w-4xl w-full max-h-[85vh] overflow-y-auto">
        <div className="flex justify-between items-center p-6 border-b border-gray-200 sticky top-0 bg-white">
          <div className="flex items-center space-x-3">
            <div className="p-2 bg-primary bg-opacity-10 rounded-lg">
              <Shield className="text-primary" size={24} />
            </div>
            <div>
              <h2 className="text-2xl font-bold text-primary">Gestion des rôles</h2>
              <p className="text-sm text-gray-500">Définir les permissions des utilisateurs</p>
            </div>
          </div>
          <button onClick={onClose} className="p-2 hover:bg-neutral rounded-lg transition-colors">
            <X size={24} />
          </button>
        </div>
        
        <div className="p-6">
          <button
            onClick={() => setShowAddRole(true)}
            className="btn-primary flex items-center space-x-2 mb-6"
          >
            <Plus size={20} />
            <span>Ajouter un rôle</span>
          </button>
          
          {showAddRole && (
            <div className="mb-6 bg-neutral rounded-lg p-4 border border-gray-200">
              <h3 className="font-semibold text-primary mb-3">Nouveau rôle</h3>
              <input
                type="text"
                placeholder="Nom du rôle"
                className="input-field mb-3"
                value={newRole.name}
                onChange={(e) => setNewRole({...newRole, name: e.target.value})}
              />
              <div className="mb-3">
                <p className="text-sm font-medium mb-2">Permissions :</p>
                <div className="grid grid-cols-2 gap-2">
                  {availablePermissions.map(perm => (
                    <label key={perm.id} className="flex items-center space-x-2 text-sm">
                      <input
                        type="checkbox"
                        checked={newRole.permissions.includes(perm.id)}
                        onChange={() => togglePermission(perm.id)}
                        className="rounded text-primary"
                      />
                      <span>{perm.label}</span>
                    </label>
                  ))}
                </div>
              </div>
              <div className="flex space-x-3">
                <button onClick={handleAddRole} className="btn-primary">Créer</button>
                <button onClick={() => setShowAddRole(false)} className="btn-outline">Annuler</button>
              </div>
            </div>
          )}
          
          <div className="grid gap-4">
            {roles.map((role) => (
              <div key={role.id} className="border border-gray-200 rounded-lg p-4 hover:shadow-md transition-shadow">
                <div className="flex justify-between items-start mb-3">
                  <div>
                    <h3 className="text-lg font-semibold text-primary">{role.name}</h3>
                    <p className="text-sm text-gray-500">{role.userCount} utilisateur(s)</p>
                  </div>
                  <div className="flex space-x-2">
                    <button className="p-2 hover:bg-neutral rounded-lg transition-colors">
                      <Edit2 size={18} className="text-secondary" />
                    </button>
                    <button 
                      onClick={() => handleDeleteRole(role.id, role.name)}
                      className="p-2 hover:bg-neutral rounded-lg transition-colors"
                    >
                      <Trash2 size={18} className="text-red-500" />
                    </button>
                  </div>
                </div>
                <div className="flex flex-wrap gap-2">
                  {role.permissions.map((perm, idx) => (
                    <span key={idx} className="px-2 py-1 bg-primary/10 text-primary rounded-lg text-xs flex items-center space-x-1">
                      <CheckCircle size={12} />
                      <span>{perm === 'all' ? 'Toutes' : perm}</span>
                    </span>
                  ))}
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  )
}

export default RolesManager