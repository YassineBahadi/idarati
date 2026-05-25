import React, { useState } from 'react'
import { X, User, Mail, Phone, Shield, AlertCircle } from 'lucide-react'

const UserModal = ({ user, onClose, onSave }) => {
  const [formData, setFormData] = useState({
    name: user?.name || '',
    email: user?.email || '',
    phone: user?.phone || '',
    role: user?.role || 'citoyen',
    status: user?.status || 'actif'
  })
  const [errors, setErrors] = useState({})

  const validateForm = () => {
    const newErrors = {}
    if (!formData.name.trim()) newErrors.name = 'Nom requis'
    if (!formData.email.trim()) newErrors.email = 'Email requis'
    if (!formData.email.includes('@')) newErrors.email = 'Email invalide'
    if (!formData.phone.trim()) newErrors.phone = 'Téléphone requis'
    return newErrors
  }

  const handleSubmit = (e) => {
    e.preventDefault()
    const newErrors = validateForm()
    if (Object.keys(newErrors).length > 0) {
      setErrors(newErrors)
      return
    }
    console.log('Sauvegarder utilisateur:', formData)
    if (onSave) onSave()
  }

  const roles = [
    { value: 'citoyen', label: 'Citoyen' },
    { value: 'agent_cin', label: 'Agent CIN' },
    { value: 'agent_passeport', label: 'Agent Passeport' },
    { value: 'agent_etat_civil', label: 'Agent État civil' },
    { value: 'admin', label: 'Administrateur' }
  ]

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div className="bg-white rounded-xl shadow-xl max-w-md w-full max-h-[90vh] overflow-y-auto">
        <div className="flex justify-between items-center p-6 border-b border-gray-200 sticky top-0 bg-white">
          <div className="flex items-center space-x-3">
            <div className="p-2 bg-primary bg-opacity-10 rounded-lg">
              <User className="text-primary" size={24} />
            </div>
            <h2 className="text-2xl font-bold text-primary">
              {user ? 'Modifier l\'utilisateur' : 'Ajouter un utilisateur'}
            </h2>
          </div>
          <button onClick={onClose} className="p-2 hover:bg-neutral rounded-lg transition-colors">
            <X size={24} />
          </button>
        </div>
        
        <form onSubmit={handleSubmit} className="p-6 space-y-5">
          <div>
            <label className="label-field">
              Nom complet <span className="text-red-500">*</span>
            </label>
            <input
              type="text"
              className={`input-field ${errors.name ? 'border-red-500' : ''}`}
              placeholder="Ex: Ahmed Benali"
              value={formData.name}
              onChange={(e) => setFormData({...formData, name: e.target.value})}
            />
            {errors.name && <p className="text-red-500 text-xs mt-1">{errors.name}</p>}
          </div>
          
          <div>
            <label className="label-field">
              Email <span className="text-red-500">*</span>
            </label>
            <div className="relative">
              <Mail className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
              <input
                type="email"
                className={`input-field pl-10 ${errors.email ? 'border-red-500' : ''}`}
                placeholder="exemple@email.com"
                value={formData.email}
                onChange={(e) => setFormData({...formData, email: e.target.value})}
              />
            </div>
            {errors.email && <p className="text-red-500 text-xs mt-1">{errors.email}</p>}
          </div>
          
          <div>
            <label className="label-field">
              Téléphone <span className="text-red-500">*</span>
            </label>
            <div className="relative">
              <Phone className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
              <input
                type="tel"
                className={`input-field pl-10 ${errors.phone ? 'border-red-500' : ''}`}
                placeholder="0612345678"
                value={formData.phone}
                onChange={(e) => setFormData({...formData, phone: e.target.value})}
              />
            </div>
            {errors.phone && <p className="text-red-500 text-xs mt-1">{errors.phone}</p>}
          </div>
          
          <div>
            <label className="label-field">
              <div className="flex items-center space-x-2">
                <Shield size={16} />
                <span>Rôle</span>
              </div>
            </label>
            <select
              className="input-field"
              value={formData.role}
              onChange={(e) => setFormData({...formData, role: e.target.value})}
            >
              {roles.map(role => (
                <option key={role.value} value={role.value}>{role.label}</option>
              ))}
            </select>
          </div>
          
          <div>
            <label className="label-field">Statut</label>
            <div className="flex space-x-4">
              <label className="flex items-center space-x-2">
                <input
                  type="radio"
                  value="actif"
                  checked={formData.status === 'actif'}
                  onChange={(e) => setFormData({...formData, status: e.target.value})}
                  className="text-primary"
                />
                <span>Actif</span>
              </label>
              <label className="flex items-center space-x-2">
                <input
                  type="radio"
                  value="inactif"
                  checked={formData.status === 'inactif'}
                  onChange={(e) => setFormData({...formData, status: e.target.value})}
                  className="text-primary"
                />
                <span>Inactif</span>
              </label>
            </div>
          </div>
          
          <div className="bg-secondary/10 p-3 rounded-lg flex items-start space-x-2">
            <AlertCircle size={18} className="text-secondary mt-0.5" />
            <p className="text-xs text-gray-700">
              L'utilisateur recevra un email avec ses identifiants de connexion.
            </p>
          </div>
          
          <div className="flex space-x-3 pt-4">
            <button type="button" onClick={onClose} className="flex-1 btn-outline">
              Annuler
            </button>
            <button type="submit" className="flex-1 btn-primary">
              {user ? 'Mettre à jour' : 'Créer le compte'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}

export default UserModal