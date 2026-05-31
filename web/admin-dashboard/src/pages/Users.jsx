import React, { useState, useEffect } from 'react'
import UsersList from '../components/Users/UsersList'
import UserModal from '../components/Users/UserModal'
import RolesManager from '../components/Users/RolesManager'
import { Plus, Shield, RefreshCw, UserPlus, Filter, Download, Users as UsersIcon } from 'lucide-react'
import { adminAPI } from '../utils/api'

const Users = () => {
  const [showUserModal, setShowUserModal] = useState(false)
  const [showRolesModal, setShowRolesModal] = useState(false)
  const [selectedUser, setSelectedUser] = useState(null)
  const [users, setUsers] = useState([])
  const [loading, setLoading] = useState(true)
  const [lastUpdate, setLastUpdate] = useState(new Date())
  const [userType, setUserType] = useState('agent')

  const fetchUsers = async () => {
    try {
      setLoading(true)
      const data = await adminAPI.getUsers()
      setUsers(data || [])
      setLastUpdate(new Date())
    } catch (error) {
      console.error('Erreur chargement utilisateurs:', error)
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    fetchUsers()
  }, [])

  const handleUserSaved = async () => {
    await fetchUsers()
    setShowUserModal(false)
    setSelectedUser(null)
  }

  const handleDeleteUser = async (userId) => {
    if (window.confirm('Êtes-vous sûr de vouloir supprimer cet utilisateur ?')) {
      try {
        await adminAPI.deleteUser(userId)
        await fetchUsers()
      } catch (error) {
        console.error('Erreur suppression:', error)
        alert('Erreur lors de la suppression')
      }
    }
  }

  const handleUpdateRole = async (userId, role) => {
    try {
      await adminAPI.updateUserRole(userId, role)
      await fetchUsers()
    } catch (error) {
      console.error('Erreur mise à jour rôle:', error)
    }
  }

  const openAddAgentModal = () => {
    setUserType('agent')
    setSelectedUser(null)
    setShowUserModal(true)
  }

  // ✅ Filtrage correct des rôles
  const citoyens = users.filter(u => u.role === 'CITOYEN')
  const agents = users.filter(u => u.role === 'ADMIN_METIER' || u.role === 'AGENT_CIN' || u.role === 'AGENT_PASSEPORT' || u.role === 'AGENT_ETAT_CIVIL')
  const admins = users.filter(u => u.role === 'ADMIN_GLOBAL')

  return (
    <div>
      <div className="mb-6">
        <h1 className="text-2xl md:text-3xl font-bold text-primary">Gestion des utilisateurs</h1>
        <p className="text-gray-500 text-sm mt-1">Gérer les agents métier et consulter les citoyens</p>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-4 mb-6">
        <div className="flex flex-col sm:flex-row justify-between items-center gap-4">
          <div className="flex flex-wrap gap-3 w-full sm:w-auto">
            <button
              onClick={() => setShowRolesModal(true)}
              className="inline-flex items-center gap-2 px-4 py-2 bg-secondary/10 text-secondary rounded-lg hover:bg-secondary hover:text-white transition-all duration-200 text-sm font-medium"
            >
              <Shield size={18} />
              <span>Gérer les rôles</span>
            </button>
            <button
              onClick={fetchUsers}
              className="inline-flex items-center gap-2 px-4 py-2 bg-neutral text-gray-600 rounded-lg hover:bg-gray-200 transition-all duration-200 text-sm font-medium"
            >
              <RefreshCw size={18} className={loading ? 'animate-spin' : ''} />
              <span>Actualiser</span>
              {!loading && <span className="text-xs text-gray-400 ml-1">({lastUpdate.toLocaleTimeString()})</span>}
            </button>
          </div>

          <div className="flex gap-3 w-full sm:w-auto">
            <button
              onClick={openAddAgentModal}
              className="inline-flex items-center gap-2 px-5 py-2 bg-primary text-white rounded-lg hover:bg-primary/90 transition-all duration-200 text-sm font-medium shadow-sm"
            >
              <UserPlus size={18} />
              <span>Ajouter un agent métier</span>
            </button>
          </div>
        </div>
      </div>

      <div className="bg-blue-50 border-l-4 border-blue-500 rounded-lg p-4 mb-6">
        <div className="flex items-start gap-3">
          <UsersIcon size={18} className="text-blue-500 mt-0.5" />
          <div>
            <p className="text-sm font-medium text-blue-800">À propos des citoyens</p>
            <p className="text-xs text-blue-600">
              Les citoyens créent leur propre compte via l'application mobile. 
              Vous pouvez uniquement consulter, modifier ou supprimer leurs comptes ici.
            </p>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6">
        <div className="bg-gradient-to-br from-blue-50 to-white rounded-xl p-4 border border-blue-100">
          <p className="text-2xl font-bold text-blue-600">{citoyens.length}</p>
          <p className="text-xs text-gray-500">Citoyens inscrits</p>
          <p className="text-xs text-green-600 mt-1">✓ Auto-inscription</p>
        </div>
        <div className="bg-gradient-to-br from-green-50 to-white rounded-xl p-4 border border-green-100">
          <p className="text-2xl font-bold text-green-600">{agents.length}</p>
          <p className="text-xs text-gray-500">Agents métier</p>
          <p className="text-xs text-secondary mt-1">✎ Créés par admin</p>
        </div>
        <div className="bg-gradient-to-br from-purple-50 to-white rounded-xl p-4 border border-purple-100">
          <p className="text-2xl font-bold text-purple-600">{admins.length}</p>
          <p className="text-xs text-gray-500">Administrateurs</p>
        </div>
        <div className="bg-gradient-to-br from-gray-50 to-white rounded-xl p-4 border border-gray-200">
          <p className="text-2xl font-bold text-gray-700">{users.length}</p>
          <p className="text-xs text-gray-500">Total utilisateurs</p>
        </div>
      </div>
      
      <UsersList 
        users={users}
        loading={loading}
        onEdit={(user) => {
          setSelectedUser(user)
          setUserType(user.role === 'CITOYEN' ? 'citoyen' : 'agent')
          setShowUserModal(true)
        }}
        onDelete={handleDeleteUser}
        onUpdateRole={handleUpdateRole}
        canAddCitizen={false}
      />
      
      {showUserModal && (
        <UserModal
          user={selectedUser}
          userType={userType}
          onClose={() => {
            setShowUserModal(false)
            setSelectedUser(null)
          }}
          onSave={handleUserSaved}
        />
      )}
      
      {showRolesModal && (
        <RolesManager onClose={() => setShowRolesModal(false)} />
      )}
    </div>
  )
}

export default Users