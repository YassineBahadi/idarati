import React, { useState } from 'react'
import { Edit2, Trash2, Server, Activity, Clock, Users, FileText, Search } from 'lucide-react'

const ServicesList = ({ services, loading, onEdit, onDelete }) => {
  const [searchTerm, setSearchTerm] = useState('')
  const [filter, setFilter] = useState('all')

  const filteredServices = services.filter(service => {
    const matchesSearch = searchTerm === '' || 
      service.nom?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      service.description?.toLowerCase().includes(searchTerm.toLowerCase())
    
    const matchesFilter = filter === 'all' || service.type === filter
    
    return matchesSearch && matchesFilter
  })

  const categories = [
    { value: 'all', label: 'Tous' },
    { value: 'cin', label: 'CIN' },
    { value: 'passeport', label: 'Passeport' },
    { value: 'permis', label: 'Permis' },
    { value: 'etat_civil', label: 'État civil' },
  ]

  if (loading) {
    return (
      <div className="bg-white rounded-xl shadow-lg p-8">
        <div className="flex justify-center">
          <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary"></div>
        </div>
      </div>
    )
  }

  if (services.length === 0) {
    return (
      <div className="bg-white rounded-xl shadow-lg p-8 text-center">
        <Server size={48} className="mx-auto text-gray-400 mb-4" />
        <p className="text-gray-500">Aucun service pour le moment</p>
        <button
          onClick={() => window.location.reload()}
          className="btn-primary mt-4"
        >
          Actualiser
        </button>
      </div>
    )
  }

  return (
    <div>
      <div className="mb-6 flex flex-col sm:flex-row gap-4">
        <div className="flex-1 relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
          <input
            type="text"
            placeholder="Rechercher un service..."
            className="w-full pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
          />
        </div>
        <div className="flex space-x-2 overflow-x-auto">
          {categories.map(cat => (
            <button
              key={cat.value}
              onClick={() => setFilter(cat.value)}
              className={`px-4 py-2 rounded-lg transition-all whitespace-nowrap ${
                filter === cat.value 
                  ? 'bg-primary text-white' 
                  : 'bg-white text-gray-600 hover:bg-neutral border border-gray-200'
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
                <div className="text-4xl">
                  {service.type === 'cin' && '🪪'}
                  {service.type === 'passeport' && '📘'}
                  {service.type === 'permis' && '🚗'}
                  {service.type === 'etat_civil' && '📄'}
                  {!service.type && '📋'}
                </div>
                <div className="flex space-x-1">
                  <button 
                    onClick={() => onEdit(service)} 
                    className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                    title="Modifier"
                  >
                    <Edit2 size={18} />
                  </button>
                  <button 
                    onClick={() => onDelete(service.id, service.nom)} 
                    className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                    title="Supprimer"
                  >
                    <Trash2 size={18} />
                  </button>
                </div>
              </div>
              <h3 className="text-xl font-bold mt-3">{service.nom}</h3>
            </div>
            
            <div className="p-5">
              <p className="text-gray-600 text-sm mb-4 line-clamp-2">{service.description || 'Aucune description'}</p>
              
              <div className="grid grid-cols-3 gap-3 mb-4">
                <div className="text-center">
                  <div className="flex items-center justify-center text-secondary mb-1">
                    <Clock size={16} />
                  </div>
                  <p className="text-xs text-gray-500">{service.etapes?.length || 0} étapes</p>
                </div>
                <div className="text-center">
                  <div className="flex items-center justify-center text-secondary mb-1">
                    <FileText size={16} />
                  </div>
                  <p className="text-xs text-gray-500">{service.documents_requis?.length || 0} documents</p>
                </div>
                <div className="text-center">
                  <div className="flex items-center justify-center text-secondary mb-1">
                    <Server size={16} />
                  </div>
                  <p className="text-xs text-gray-500">{service.administration || 'Admin générale'}</p>
                </div>
              </div>
              
              <div className="flex justify-between items-center pt-3 border-t border-gray-100">
                <div className="flex items-center space-x-2">
                  <Activity size={14} className="text-secondary" />
                  <span className="text-xs text-gray-500">
                    Frais: {service.frais || 'Gratuit'}
                  </span>
                </div>
                <span className="px-2 py-1 rounded-full text-xs font-medium bg-green-100 text-green-700">
                  Actif
                </span>
              </div>
            </div>
          </div>
        ))}
      </div>
      
      {filteredServices.length === 0 && (
        <div className="bg-white rounded-xl shadow-lg p-8 text-center text-gray-500">
          Aucun service trouvé
        </div>
      )}
    </div>
  )
}

export default ServicesList