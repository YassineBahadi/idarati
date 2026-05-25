import React, { useState, useEffect } from 'react'
import { X, User, Mail, Phone, Shield, AlertCircle, Calendar, Building2, Info } from 'lucide-react'
import { adminAPI } from '../../utils/api'

const UserModal = ({ user, userType = 'agent', onClose, onSave }) => {
  const [formData, setFormData] = useState({
    nom: '',
    prenom: '',
    cin: '',
    telephone: '',
    email: '',
    adresse: '',
    ville: '',
    role: 'AGENT_CIN',
    service_id: '',
    mot_de_passe: '',
    date_naissance: ''
  })
  const [services, setServices] = useState([])
  const [servicesLoading, setServicesLoading] = useState(true)
  const [errors, setErrors] = useState({})
  const [loading, setLoading] = useState(false)

  const isCitizenEdit = user && user.role === 'CITOYEN'
  const isAgentEdit = user && user.role !== 'CITOYEN'
  const isNewAgent = !user && userType === 'agent'

  const fetchServices = async () => {
    try {
      setServicesLoading(true)
      const data = await adminAPI.getServices()
      setServices(data || [])
      console.log('Services chargés:', data)
    } catch (error) {
      console.error('Erreur chargement services:', error)
    } finally {
      setServicesLoading(false)
    }
  }

  useEffect(() => {
    fetchServices()
    
    if (user) {
      setFormData({
        nom: user.nom || '',
        prenom: user.prenom || '',
        cin: user.cin || '',
        telephone: user.telephone || '',
        email: user.email || '',
        adresse: user.adresse || '',
        ville: user.ville || '',
        role: user.role || (userType === 'agent' ? 'AGENT_CIN' : 'CITOYEN'),
        service_id: user.service_id || '',
        mot_de_passe: '',
        date_naissance: user.date_naissance?.split('T')[0] || ''
      })
    }
  }, [user])

  const validateForm = () => {
    const newErrors = {}
    if (!formData.nom.trim()) newErrors.nom = 'Nom requis'
    if (!formData.prenom.trim()) newErrors.prenom = 'Prénom requis'
    if (!formData.cin.trim()) newErrors.cin = 'CIN requis'
    if (!formData.telephone.trim()) newErrors.telephone = 'Téléphone requis'
    if (!formData.email.trim()) newErrors.email = 'Email requis'
    if (!formData.email.includes('@')) newErrors.email = 'Email invalide'
    
    const isAgentRole = ['AGENT_CIN', 'AGENT_PASSEPORT', 'AGENT_ETAT_CIVIL', 'ADMIN_METIER'].includes(formData.role)
    if (isAgentRole && !formData.service_id) {
      newErrors.service_id = 'Veuillez sélectionner un service pour cet agent'
    }
    
    if (isNewAgent && !formData.mot_de_passe) {
      newErrors.mot_de_passe = 'Mot de passe requis'
    }
    if (isNewAgent && formData.mot_de_passe && formData.mot_de_passe.length < 4) {
      newErrors.mot_de_passe = 'Mot de passe trop court (min 4 caractères)'
    }
    
    return newErrors
  }

  const handleSubmit = async (e) => {
    e.preventDefault()
    const newErrors = validateForm()
    if (Object.keys(newErrors).length > 0) {
      setErrors(newErrors)
      return
    }

    setLoading(true)
    try {
      const submitData = {
        nom: formData.nom,
        prenom: formData.prenom,
        cin: formData.cin,
        telephone: formData.telephone,
        email: formData.email,
        adresse: formData.adresse,
        ville: formData.ville,
        role: formData.role,
        date_naissance: formData.date_naissance || null
      }
      
      const isAgentRole = ['AGENT_CIN', 'AGENT_PASSEPORT', 'AGENT_ETAT_CIVIL', 'ADMIN_METIER'].includes(formData.role)
      if (isAgentRole && formData.service_id) {
        submitData.service_id = parseInt(formData.service_id)
      }
      
      if (user) {
        await adminAPI.updateUser(user.id, submitData)
      } else {
        submitData.mot_de_passe = formData.mot_de_passe
        await adminAPI.createUser(submitData)
      }
      if (onSave) onSave()
    } catch (error) {
      console.error('Erreur sauvegarde:', error)
      alert(error.message || 'Erreur lors de la sauvegarde')
    } finally {
      setLoading(false)
    }
  }

  const roles = [
    { value: 'AGENT_CIN', label: 'Agent CIN', requiresService: true, category: 'agent' },
    { value: 'AGENT_PASSEPORT', label: 'Agent Passeport', requiresService: true, category: 'agent' },
    { value: 'AGENT_ETAT_CIVIL', label: 'Agent État civil', requiresService: true, category: 'agent' },
    { value: 'ADMIN_GLOBAL', label: 'Administrateur Global', requiresService: false, category: 'admin' },
  ]

  const availableRoles = isCitizenEdit 
    ? [{ value: 'CITOYEN', label: 'Citoyen', requiresService: false, category: 'citoyen' }]
    : roles

  const selectedRole = availableRoles.find(r => r.value === formData.role)
  const requiresService = selectedRole?.requiresService || false

  const getFilteredServices = () => {
    if (formData.role === 'AGENT_CIN') {
      const filtered = services.filter(s => s.nom?.toLowerCase().includes('cin'))
      return filtered.length > 0 ? filtered : services
    }
    if (formData.role === 'AGENT_PASSEPORT') {
      const filtered = services.filter(s => s.nom?.toLowerCase().includes('passeport') || s.nom?.toLowerCase().includes('passport'))
      return filtered.length > 0 ? filtered : services
    }
    if (formData.role === 'AGENT_ETAT_CIVIL') {
      const filtered = services.filter(s => s.nom?.toLowerCase().includes('état') || s.nom?.toLowerCase().includes('etat') || s.nom?.toLowerCase().includes('civil'))
      return filtered.length > 0 ? filtered : services
    }
    return services
  }

  const filteredServices = getFilteredServices()

  const getModalTitle = () => {
    if (isCitizenEdit) return 'Modifier un citoyen'
    if (isAgentEdit) return 'Modifier un agent'
    return 'Ajouter un agent métier'
  }

  const getModalDescription = () => {
    if (isCitizenEdit) return 'Vous pouvez modifier les informations du citoyen'
    if (isAgentEdit) return 'Modifier les informations de l\'agent'
    return 'Créer un nouvel agent métier pour gérer les démarches'
  }

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div className="bg-white rounded-xl shadow-xl max-w-md w-full max-h-[90vh] overflow-y-auto">
        <div className="flex justify-between items-center p-6 border-b border-gray-200 sticky top-0 bg-white">
          <div className="flex items-center space-x-3">
            <div className="p-2 bg-primary bg-opacity-10 rounded-lg">
              {isCitizenEdit ? <Users size={24} className="text-primary" /> : <User size={24} className="text-primary" />}
            </div>
            <div>
              <h2 className="text-2xl font-bold text-primary">{getModalTitle()}</h2>
              <p className="text-xs text-gray-500 mt-0.5">{getModalDescription()}</p>
            </div>
          </div>
          <button onClick={onClose} className="p-2 hover:bg-neutral rounded-lg transition-colors">
            <X size={24} />
          </button>
        </div>
        
        <form onSubmit={handleSubmit} className="p-6 space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="label-field">Nom <span className="text-red-500">*</span></label>
              <input
                type="text"
                className={`input-field ${errors.nom ? 'border-red-500' : ''}`}
                value={formData.nom}
                onChange={(e) => setFormData({...formData, nom: e.target.value})}
              />
              {errors.nom && <p className="text-red-500 text-xs mt-1">{errors.nom}</p>}
            </div>
            
            <div>
              <label className="label-field">Prénom <span className="text-red-500">*</span></label>
              <input
                type="text"
                className={`input-field ${errors.prenom ? 'border-red-500' : ''}`}
                value={formData.prenom}
                onChange={(e) => setFormData({...formData, prenom: e.target.value})}
              />
              {errors.prenom && <p className="text-red-500 text-xs mt-1">{errors.prenom}</p>}
            </div>
          </div>
          
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="label-field">CIN <span className="text-red-500">*</span></label>
              <input
                type="text"
                className={`input-field ${errors.cin ? 'border-red-500' : ''}`}
                value={formData.cin}
                onChange={(e) => setFormData({...formData, cin: e.target.value})}
                disabled={!!user}
              />
              {errors.cin && <p className="text-red-500 text-xs mt-1">{errors.cin}</p>}
            </div>
            
            <div>
              <label className="label-field">Téléphone <span className="text-red-500">*</span></label>
              <input
                type="tel"
                className={`input-field ${errors.telephone ? 'border-red-500' : ''}`}
                value={formData.telephone}
                onChange={(e) => setFormData({...formData, telephone: e.target.value})}
              />
              {errors.telephone && <p className="text-red-500 text-xs mt-1">{errors.telephone}</p>}
            </div>
          </div>
          
          <div>
            <label className="label-field">Email <span className="text-red-500">*</span></label>
            <div className="relative">
              <Mail className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
              <input
                type="email"
                className={`input-field pl-10 ${errors.email ? 'border-red-500' : ''}`}
                value={formData.email}
                onChange={(e) => setFormData({...formData, email: e.target.value})}
                disabled={!!user}
              />
            </div>
            {errors.email && <p className="text-red-500 text-xs mt-1">{errors.email}</p>}
          </div>
          
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="label-field">Adresse</label>
              <input
                type="text"
                className="input-field"
                value={formData.adresse}
                onChange={(e) => setFormData({...formData, adresse: e.target.value})}
              />
            </div>
            
            <div>
              <label className="label-field">Ville</label>
              <input
                type="text"
                className="input-field"
                value={formData.ville}
                onChange={(e) => setFormData({...formData, ville: e.target.value})}
              />
            </div>
          </div>
          
          <div className="grid grid-cols-2 gap-4">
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
                onChange={(e) => {
                  setFormData({...formData, role: e.target.value, service_id: ''})
                  setErrors({})
                }}
                disabled={isCitizenEdit}
              >
                {availableRoles.map(role => (
                  <option key={role.value} value={role.value}>{role.label}</option>
                ))}
              </select>
              {isCitizenEdit && (
                <p className="text-xs text-gray-400 mt-1">Le rôle d'un citoyen ne peut pas être modifié</p>
              )}
            </div>
            
            <div>
              <label className="label-field">Date de naissance</label>
              <div className="relative">
                <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
                <input
                  type="date"
                  className="input-field pl-10"
                  value={formData.date_naissance}
                  onChange={(e) => setFormData({...formData, date_naissance: e.target.value})}
                />
              </div>
            </div>
          </div>
          
          {requiresService && (
            <div>
              <label className="label-field">
                <div className="flex items-center space-x-2">
                  <Building2 size={16} />
                  <span>Service associé <span className="text-red-500">*</span></span>
                </div>
              </label>
              
              {servicesLoading ? (
                <div className="flex items-center gap-2 p-2 bg-neutral rounded-lg">
                  <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-primary"></div>
                  <span className="text-sm text-gray-500">Chargement des services...</span>
                </div>
              ) : (
                <>
                  <select
                    className={`input-field ${errors.service_id ? 'border-red-500' : ''}`}
                    value={formData.service_id}
                    onChange={(e) => setFormData({...formData, service_id: e.target.value})}
                  >
                    <option value="">-- Sélectionner un service --</option>
                    {filteredServices.map(service => (
                      <option key={service.id} value={service.id}>
                        {service.nom} {service.ville ? `(${service.ville})` : ''}
                      </option>
                    ))}
                  </select>
                  {errors.service_id && <p className="text-red-500 text-xs mt-1">{errors.service_id}</p>}
                  {filteredServices.length === 0 && !servicesLoading && (
                    <p className="text-xs text-secondary mt-1">
                      ⚠️ Aucun service disponible. Veuillez d'abord créer un service dans l'onglet "Services".
                    </p>
                  )}
                </>
              )}
            </div>
          )}
          
          {isNewAgent && (
            <div>
              <label className="label-field">Mot de passe <span className="text-red-500">*</span></label>
              <input
                type="password"
                className={`input-field ${errors.mot_de_passe ? 'border-red-500' : ''}`}
                placeholder="••••••••"
                value={formData.mot_de_passe}
                onChange={(e) => setFormData({...formData, mot_de_passe: e.target.value})}
              />
              {errors.mot_de_passe && <p className="text-red-500 text-xs mt-1">{errors.mot_de_passe}</p>}
              <p className="text-xs text-gray-400 mt-1">L'agent pourra changer son mot de passe à la première connexion</p>
            </div>
          )}
          
          {isCitizenEdit && (
            <div className="bg-blue-50 p-3 rounded-lg flex items-start space-x-2">
              <Info size={18} className="text-blue-500 mt-0.5" />
              <p className="text-xs text-blue-700">
                Ce citoyen a créé son propre compte. Vous pouvez modifier ses informations personnelles.
              </p>
            </div>
          )}
          
          {isNewAgent && (
            <div className="bg-secondary/10 p-3 rounded-lg flex items-start space-x-2">
              <AlertCircle size={18} className="text-secondary mt-0.5" />
              <p className="text-xs text-gray-700">
                L'agent recevra un email avec ses identifiants de connexion.
              </p>
            </div>
          )}
          
          <div className="flex space-x-3 pt-4">
            <button type="button" onClick={onClose} className="flex-1 btn-outline">
              Annuler
            </button>
            <button type="submit" disabled={loading} className="flex-1 btn-primary">
              {loading ? 'Enregistrement...' : (user ? 'Mettre à jour' : 'Créer l\'agent')}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}

export default UserModal