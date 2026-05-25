import React, { useState, useEffect } from 'react'
import ServicesList from '../components/Services/ServicesList'
import ServiceModal from '../components/Services/ServiceModal'
import { Plus, RefreshCw, Building2, Server, Clock } from 'lucide-react'
import { adminAPI } from '../utils/api'

const Services = () => {
  const [showModal, setShowModal] = useState(false)
  const [selectedService, setSelectedService] = useState(null)
  const [services, setServices] = useState([])
  const [loading, setLoading] = useState(true)
  const [lastUpdate, setLastUpdate] = useState(new Date())

  const fetchServices = async () => {
    try {
      setLoading(true)
      const data = await adminAPI.getServices()
      setServices(data || [])
      setLastUpdate(new Date())
    } catch (error) {
      console.error('Erreur chargement services:', error)
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    fetchServices()
  }, [])

  const handleServiceSaved = async () => {
    await fetchServices()
    setShowModal(false)
    setSelectedService(null)
  }

  const handleDeleteService = async (serviceId, serviceName) => {
    if (window.confirm(`Êtes-vous sûr de vouloir supprimer le service "${serviceName}" ?`)) {
      try {
        await adminAPI.deleteService(serviceId)
        await fetchServices()
      } catch (error) {
        console.error('Erreur suppression:', error)
        alert('Erreur lors de la suppression du service')
      }
    }
  }

  return (
    <div>
      {/* Header avec description */}
      <div className="mb-6">
        <h1 className="text-2xl md:text-3xl font-bold text-primary">Gestion des services</h1>
        <p className="text-gray-500 text-sm mt-1">Gérer les services publics (CIN, Passeport, État civil...)</p>
      </div>

      {/* Barre d'actions principale */}
      <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-4 mb-6">
        <div className="flex flex-col sm:flex-row justify-between items-center gap-4">
          {/* Groupe de gauche - Informations et actualisation */}
          <div className="flex flex-wrap items-center gap-3 w-full sm:w-auto">
            <div className="flex items-center gap-2 px-3 py-1.5 bg-neutral rounded-lg">
              <Building2 size={16} className="text-secondary" />
              <span className="text-sm text-gray-600">
                {services.length} service{services.length > 1 ? 's' : ''}
              </span>
            </div>
            <button
              onClick={fetchServices}
              className="inline-flex items-center gap-2 px-4 py-2 bg-neutral text-gray-600 rounded-lg hover:bg-gray-200 transition-all duration-200 text-sm font-medium"
            >
              <RefreshCw size={18} className={loading ? 'animate-spin' : ''} />
              <span>Actualiser</span>
              {!loading && <span className="text-xs text-gray-400 ml-1">({lastUpdate.toLocaleTimeString()})</span>}
            </button>
          </div>

          {/* Groupe de droite - Bouton ajouter */}
          <div className="flex gap-3 w-full sm:w-auto">
            <button
              onClick={() => {
                setSelectedService(null)
                setShowModal(true)
              }}
              className="inline-flex items-center gap-2 px-5 py-2 bg-primary text-white rounded-lg hover:bg-primary/90 transition-all duration-200 text-sm font-medium shadow-md"
            >
              <Plus size={18} />
              <span>Ajouter un service</span>
            </button>
          </div>
        </div>
      </div>

      {/* Cartes d'information rapide */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-6">
        <div className="bg-gradient-to-br from-emerald-50 to-white rounded-xl p-4 border border-emerald-100">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-2xl font-bold text-primary">{services.length}</p>
              <p className="text-xs text-gray-500">Services actifs</p>
            </div>
            <Server size={32} className="text-primary/30" />
          </div>
        </div>
        <div className="bg-gradient-to-br from-amber-50 to-white rounded-xl p-4 border border-amber-100">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-2xl font-bold text-secondary">
                {services.filter(s => s.ville).length}
              </p>
              <p className="text-xs text-gray-500">Services localisés</p>
            </div>
            <Building2 size={32} className="text-secondary/30" />
          </div>
        </div>
        <div className="bg-gradient-to-br from-blue-50 to-white rounded-xl p-4 border border-blue-100">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-2xl font-bold text-blue-600">
                {new Set(services.map(s => s.ville)).size}
              </p>
              <p className="text-xs text-gray-500">Villes couvertes</p>
            </div>
            <Clock size={32} className="text-blue-600/30" />
          </div>
        </div>
      </div>
      
      <ServicesList 
        services={services}
        loading={loading}
        onEdit={(service) => {
          setSelectedService(service)
          setShowModal(true)
        }}
        onDelete={handleDeleteService}
      />
      
      {showModal && (
        <ServiceModal
          service={selectedService}
          onClose={() => {
            setShowModal(false)
            setSelectedService(null)
          }}
          onSave={handleServiceSaved}
        />
      )}
    </div>
  )
}

export default Services