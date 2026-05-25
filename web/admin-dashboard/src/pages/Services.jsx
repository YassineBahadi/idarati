import React, { useState } from 'react'
import ServicesList from '../components/Services/ServicesList'
import ServiceModal from '../components/Services/ServiceModal'
import { Plus } from 'lucide-react'

const Services = () => {
  const [showModal, setShowModal] = useState(false)
  const [selectedService, setSelectedService] = useState(null)
  const [refreshKey, setRefreshKey] = useState(0)

  const handleServiceSaved = () => {
    setRefreshKey(prev => prev + 1)
    setShowModal(false)
    setSelectedService(null)
  }

  return (
    <div>
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-primary">Gestion des services</h1>
          <p className="text-gray-600 mt-1">Ajouter, modifier ou supprimer les démarches administratives</p>
        </div>
        <button
          onClick={() => {
            setSelectedService(null)
            setShowModal(true)
          }}
          className="btn-primary flex items-center space-x-2"
        >
          <Plus size={20} />
          <span>Ajouter un service</span>
        </button>
      </div>
      
      <ServicesList 
        key={refreshKey}
        onEdit={(service) => {
          setSelectedService(service)
          setShowModal(true)
        }} 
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