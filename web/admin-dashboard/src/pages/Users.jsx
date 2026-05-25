import React, { useState } from 'react'
import UsersList from '../components/Users/UsersList'
import UserModal from '../components/Users/UserModal'
import RolesManager from '../components/Users/RolesManager'
import { Plus, Shield } from 'lucide-react'

const Users = () => {
  const [showUserModal, setShowUserModal] = useState(false)
  const [showRolesModal, setShowRolesModal] = useState(false)
  const [selectedUser, setSelectedUser] = useState(null)
  const [refreshKey, setRefreshKey] = useState(0)

  const handleUserSaved = () => {
    setRefreshKey(prev => prev + 1)
    setShowUserModal(false)
    setSelectedUser(null)
  }

  return (
    <div>
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-primary">Gestion des utilisateurs</h1>
          <p className="text-gray-600 mt-1">Gérer les citoyens, agents et leurs permissions</p>
        </div>
        <div className="space-x-3">
          <button
            onClick={() => setShowRolesModal(true)}
            className="btn-secondary flex items-center space-x-2"
          >
            <Shield size={20} />
            <span>Gérer les rôles</span>
          </button>
          <button
            onClick={() => {
              setSelectedUser(null)
              setShowUserModal(true)
            }}
            className="btn-primary flex items-center space-x-2"
          >
            <Plus size={20} />
            <span>Ajouter un utilisateur</span>
          </button>
        </div>
      </div>
      
      <UsersList 
        key={refreshKey}
        onEdit={(user) => {
          setSelectedUser(user)
          setShowUserModal(true)
        }} 
      />
      
      {showUserModal && (
        <UserModal
          user={selectedUser}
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