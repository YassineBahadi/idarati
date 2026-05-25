import React, { useState } from 'react'
import { X, Plus, Edit2, Trash2, Shield, CheckCircle, Users } from 'lucide-react'

const RolesManager = ({ onClose }) => {
  const [roles, setRoles] = useState([
    { 
      id: 1, 
      name: 'Administrateur Global', 
      permissions: ['all'], 
      userCount: 1,
      description: 'Accès complet à toutes les fonctionnalités'
    },
    { 
      id: 2, 
      name: 'Agent CIN', 
      permissions: ['view_cin', 'edit_cin', 'validate_cin'], 
      userCount: 5,
      description: 'Gestion des demandes de carte d\'identité'
    },
    { 
      id: 3, 
      name: 'Agent Passeport', 
      permissions: ['view_passeport', 'edit_passeport', 'validate_passeport'], 
      userCount: 3,
      description: 'Gestion des demandes de passeport'
    },
    { 
      id: 4, 
      name: 'Agent État civil', 
      permissions: ['view_etat_civil', 'edit_etat_civil'], 
      userCount: 4,
      description: 'Gestion des actes d\'état civil'
    },
    { 
      id: 5, 
      name: 'Citoyen', 
      permissions: ['view_services', 'book_appointment', 'track_request'], 
      userCount: 2402,
      description: 'Accès aux services publics'
    },
  ])

  const [showAddRole, setShowAddRole] = useState(false)
  const [newRole, setNewRole] = useState({ name: '', description: '', permissions: [] })

  const availablePermissions = [
    { id: 'view_cin', label: 'Consulter les demandes CIN', category: 'CIN' },
    { id: 'edit_cin', label: 'Modifier les demandes CIN', category: 'CIN' },
    { id: 'validate_cin', label: 'Valider les demandes CIN', category: 'CIN' },
    { id: 'view_passeport', label: 'Consulter les demandes Passeport', category: 'Passeport' },
    { id: 'edit_passeport', label: 'Modifier les demandes Passeport', category: 'Passeport' },
    { id: 'validate_passeport', label: 'Valider les demandes Passeport', category: 'Passeport' },
    { id: 'view_etat_civil', label: 'Consulter les actes', category: 'État civil' },
    { id: 'edit_etat_civil', label: 'Modifier les actes', category: 'État civil' },
    { id: 'manage_users', label: 'Gérer les utilisateurs', category: 'Administration' },
    { id: 'manage_services', label: 'Gérer les services', category: 'Administration' },
    { id: 'view_analytics', label: 'Consulter les statistiques', category: 'Administration' },
    { id: 'view_services', label: 'Consulter les services', category: 'Citoyen' },
    { id: 'book_appointment', label: 'Prendre rendez-vous', category: 'Citoyen' },
    { id: 'track_request', label: 'Suivre les demandes', category: 'Citoyen' },
  ]

  const groupedPermissions = availablePermissions.reduce((acc, perm) => {
    if (!acc[perm.category]) acc[perm.category] = []
    acc[perm.category].push(perm)
    return acc
  }, {})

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
        description: newRole.description,
        permissions: newRole.permissions,
        userCount: 0
      }])
      setNewRole({ name: '', description: '', permissions: [] })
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

  const getPermissionLabel = (permId) => {
    const perm = availablePermissions.find(p => p.id === permId)
    return perm ? perm.label : permId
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
              <input
                type="text"
                placeholder="Description"
                className="input-field mb-3"
                value={newRole.description}
                onChange={(e) => setNewRole({...newRole, description: e.target.value})}
              />
              <div className="mb-3">
                <p className="text-sm font-medium mb-2">Permissions :</p>
                <div className="max-h-60 overflow-y-auto space-y-3">
                  {Object.entries(groupedPermissions).map(([category, perms]) => (
                    <div key={category}>
                      <p className="text-xs font-semibold text-primary mb-1">{category}</p>
                      <div className="grid grid-cols-2 gap-2 pl-2">
                        {perms.map(perm => (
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
                    <div className="flex items-center space-x-2">
                      <h3 className="text-lg font-semibold text-primary">{role.name}</h3>
                      <span className="flex items-center space-x-1 text-xs text-gray-500">
                        <Users size={12} />
                        <span>{role.userCount} utilisateur(s)</span>
                      </span>
                    </div>
                    {role.description && (
                      <p className="text-sm text-gray-500 mt-1">{role.description}</p>
                    )}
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
                      <CheckCircle size={10} />
                      <span>{getPermissionLabel(perm)}</span>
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