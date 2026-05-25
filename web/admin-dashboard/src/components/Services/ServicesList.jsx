import React, { useState, useEffect } from 'react'
import { Edit2, Trash2, Server, Activity, Clock, Users, FileText } from 'lucide-react'

const ServicesList = ({ onEdit }) => {
  const [services, setServices] = useState([])
  const [filter, setFilter] = useState('all')

  useEffect(() => {
    const mockServices = [
      { 
        id: 1, 
        name: 'Carte d\'Identité Nationale', 
        description: 'Demande, renouvellement ou duplicata de CIN',
        category: 'cin',
        status: 'actif', 
        steps: 4,
        documents: 5,
        demandes: 12450,
        icon: '🪪'
      },
      { 
        id: 2, 
        name: 'Passeport', 
        description: 'Demande de passeport biométrique',
        category: 'passeport',
        status: 'actif', 
        steps: 5,
        documents: 6,
        demandes: 8760,
        icon: '📘'
      },
      { 
        id: 3, 
        name: 'Permis de conduire', 
        description: 'Renouvellement et duplicata',
        category: 'permis',
        status: 'actif', 
        steps: 4,
        documents: 4,
        demandes: 6540,
        icon: '🚗'
      },
      { 
        id: 4, 
        name: 'Acte de naissance', 
        description: 'Copie intégrale ou extrait',
        category: 'etat_civil',
        status: 'actif', 
        steps: 3,
        documents: 3,
        demandes: 4320,
        icon: '📄'
      },
      { 
        id: 5, 
        name: 'Certificat de résidence', 
        description: 'Attestation de domicile',
        category: 'etat_civil',
        status: 'inactif', 
        steps: 3,
        documents: 2,
        demandes: 2100,
        icon: '🏠'
      },
    ]
    setServices(mockServices)
  }, [])

  const handleDelete = (serviceId, serviceName) => {
    if (window.confirm(`Êtes-vous sûr de vouloir supprimer le service "${serviceName}" ?`)) {
      setServices(services.filter(s => s.id !== serviceId))
    }
  }

  const getStatusColor = (status) => {
    return status === 'actif' 
      ? 'bg-green-100 text-green-700' 
      : 'bg-red-100 text-red-700'
  }

  const filteredServices = filter === 'all' 
    ? services 
    : services.filter(s => s.category === filter)

  const categories = [
    { value: 'all', label: 'Tous' },
    { value: 'cin', label: 'CIN' },
    { value: 'passeport', label: 'Passeport' },
    { value: 'permis', label: 'Permis' },
    { value: 'etat_civil', label: 'État civil' },
  ]

  return (
    <div>
      <div className="mb-4 flex justify-between items-center">
        <div className="flex space-x-2">
          {categories.map(cat => (
            <button
              key={cat.value}
              onClick={() => setFilter(cat.value)}
              className={`px-4 py-2 rounded-lg transition-all ${
                filter === cat.value 
                  ? 'bg-primary text-white' 
                  : 'bg-white text-gray-600 hover:bg-neutral'
              }`}
            >
              {cat.label}
            </button>
          ))}
        </div>
      </div>
      
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {filteredServices.map((service) => (
          <div key={service.id} className="bg-white rounded-xl shadow-lg hover:shadow-xl transition-all duration-300 overflow-hidden">
            <div className="bg-gradient-to-r from-primary to-tertiary p-4 text-white">
              <div className="flex justify-between items-start">
                <div className="text-4xl">{service.icon}</div>
                <div className="flex space-x-1">
                  <button 
                    onClick={() => onEdit(service)} 
                    className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                  >
                    <Edit2 size={18} />
                  </button>
                  <button 
                    onClick={() => handleDelete(service.id, service.name)} 
                    className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                  >
                    <Trash2 size={18} />
                  </button>
                </div>
              </div>
              <h3 className="text-xl font-bold mt-3">{service.name}</h3>
            </div>
            
            <div className="p-5">
              <p className="text-gray-600 text-sm mb-4">{service.description}</p>
              
              <div className="grid grid-cols-3 gap-3 mb-4">
                <div className="text-center">
                  <div className="flex items-center justify-center text-secondary mb-1">
                    <Clock size={16} />
                  </div>
                  <p className="text-xs text-gray-500">{service.steps} étapes</p>
                </div>
                <div className="text-center">
                  <div className="flex items-center justify-center text-secondary mb-1">
                    <FileText size={16} />
                  </div>
                  <p className="text-xs text-gray-500">{service.documents} docs</p>
                </div>
                <div className="text-center">
                  <div className="flex items-center justify-center text-secondary mb-1">
                    <Users size={16} />
                  </div>
                  <p className="text-xs text-gray-500">{service.demandes.toLocaleString()}</p>
                </div>
              </div>
              
              <div className="flex justify-between items-center pt-3 border-t border-gray-100">
                <div className="flex items-center space-x-2">
                  <Activity size={14} className="text-secondary" />
                  <span className="text-xs text-gray-500">Dernière mise à jour: aujourd'hui</span>
                </div>
                <span className={`px-2 py-1 rounded-full text-xs font-medium ${getStatusColor(service.status)}`}>
                  {service.status === 'actif' ? 'Actif' : 'Inactif'}
                </span>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}

export default ServicesList