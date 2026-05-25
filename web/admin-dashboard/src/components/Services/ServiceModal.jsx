import React, { useState } from 'react'
import { X, Plus, Trash2, GripVertical } from 'lucide-react'

const ServiceModal = ({ service, onClose, onSave }) => {
  const [formData, setFormData] = useState({
    name: service?.name || '',
    description: service?.description || '',
    category: service?.category || 'cin',
    status: service?.status || 'actif',
    steps: service?.steps || [
      { id: 1, title: 'Préparation des documents', description: 'Rassembler les documents nécessaires' },
      { id: 2, title: 'Soumission de la demande', description: 'Remplir et soumettre le formulaire' },
      { id: 3, title: 'Vérification', description: 'Vérification par l\'agent' },
      { id: 4, title: 'Finalisation', description: 'Récupération du document' },
    ],
    documents: service?.documents || [
      { id: 1, name: 'CIN', required: true },
      { id: 2, name: 'Photo d\'identité', required: true },
      { id: 3, name: 'Justificatif de domicile', required: false },
    ]
  })

  const [newStep, setNewStep] = useState('')
  const [newDoc, setNewDoc] = useState('')

  const addStep = () => {
    if (newStep.trim()) {
      setFormData({
        ...formData,
        steps: [...formData.steps, { id: Date.now(), title: newStep, description: '' }]
      })
      setNewStep('')
    }
  }

  const removeStep = (stepId) => {
    setFormData({
      ...formData,
      steps: formData.steps.filter(s => s.id !== stepId)
    })
  }

  const addDocument = () => {
    if (newDoc.trim()) {
      setFormData({
        ...formData,
        documents: [...formData.documents, { id: Date.now(), name: newDoc, required: false }]
      })
      setNewDoc('')
    }
  }

  const removeDocument = (docId) => {
    setFormData({
      ...formData,
      documents: formData.documents.filter(d => d.id !== docId)
    })
  }

  const toggleRequired = (docId) => {
    setFormData({
      ...formData,
      documents: formData.documents.map(d => 
        d.id === docId ? { ...d, required: !d.required } : d
      )
    })
  }

  const handleSubmit = (e) => {
    e.preventDefault()
    console.log('Sauvegarder service:', formData)
    if (onSave) onSave()
  }

  const categories = [
    { value: 'cin', label: 'Carte d\'Identité Nationale' },
    { value: 'passeport', label: 'Passeport' },
    { value: 'permis', label: 'Permis de conduire' },
    { value: 'etat_civil', label: 'État civil' },
  ]

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div className="bg-white rounded-xl shadow-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto">
        <div className="flex justify-between items-center p-6 border-b border-gray-200 sticky top-0 bg-white">
          <h2 className="text-2xl font-bold text-primary">
            {service ? 'Modifier le service' : 'Ajouter un service'}
          </h2>
          <button onClick={onClose} className="p-2 hover:bg-neutral rounded-lg">
            <X size={24} />
          </button>
        </div>
        
        <form onSubmit={handleSubmit} className="p-6 space-y-6">
          {/* Informations générales */}
          <div className="space-y-4">
            <h3 className="font-semibold text-primary border-b pb-2">Informations générales</h3>
            
            <div>
              <label className="label-field">Nom du service</label>
              <input
                type="text"
                required
                className="input-field"
                value={formData.name}
                onChange={(e) => setFormData({...formData, name: e.target.value})}
              />
            </div>
            
            <div>
              <label className="label-field">Description</label>
              <textarea
                rows="3"
                className="input-field"
                value={formData.description}
                onChange={(e) => setFormData({...formData, description: e.target.value})}
              />
            </div>
            
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="label-field">Catégorie</label>
                <select
                  className="input-field"
                  value={formData.category}
                  onChange={(e) => setFormData({...formData, category: e.target.value})}
                >
                  {categories.map(cat => (
                    <option key={cat.value} value={cat.value}>{cat.label}</option>
                  ))}
                </select>
              </div>
              
              <div>
                <label className="label-field">Statut</label>
                <select
                  className="input-field"
                  value={formData.status}
                  onChange={(e) => setFormData({...formData, status: e.target.value})}
                >
                  <option value="actif">Actif</option>
                  <option value="inactif">Inactif</option>
                </select>
              </div>
            </div>
          </div>
          
          {/* Étapes */}
          <div className="space-y-4">
            <h3 className="font-semibold text-primary border-b pb-2">Étapes de la démarche</h3>
            
            <div className="space-y-2">
              {formData.steps.map((step, index) => (
                <div key={step.id} className="flex items-center space-x-2 p-2 bg-neutral rounded-lg">
                  <GripVertical size={16} className="text-gray-400" />
                  <span className="text-sm font-medium text-primary w-8">{index + 1}</span>
                  <input
                    type="text"
                    className="flex-1 px-2 py-1 bg-white border border-gray-200 rounded"
                    value={step.title}
                    onChange={(e) => {
                      const newSteps = [...formData.steps]
                      newSteps[index].title = e.target.value
                      setFormData({...formData, steps: newSteps})
                    }}
                  />
                  <button
                    type="button"
                    onClick={() => removeStep(step.id)}
                    className="p-1 hover:bg-gray-200 rounded"
                  >
                    <Trash2 size={16} className="text-red-500" />
                  </button>
                </div>
              ))}
            </div>
            
            <div className="flex space-x-2">
              <input
                type="text"
                placeholder="Nouvelle étape"
                className="input-field flex-1"
                value={newStep}
                onChange={(e) => setNewStep(e.target.value)}
              />
              <button type="button" onClick={addStep} className="btn-secondary">
                <Plus size={20} />
              </button>
            </div>
          </div>
          
          {/* Documents requis */}
          <div className="space-y-4">
            <h3 className="font-semibold text-primary border-b pb-2">Documents requis</h3>
            
            <div className="space-y-2">
              {formData.documents.map((doc) => (
                <div key={doc.id} className="flex items-center justify-between p-2 bg-neutral rounded-lg">
                  <span>{doc.name}</span>
                  <div className="flex items-center space-x-3">
                    <label className="flex items-center space-x-1 text-sm">
                      <input
                        type="checkbox"
                        checked={doc.required}
                        onChange={() => toggleRequired(doc.id)}
                        className="rounded text-primary"
                      />
                      <span>Requis</span>
                    </label>
                    <button
                      type="button"
                      onClick={() => removeDocument(doc.id)}
                      className="p-1 hover:bg-gray-200 rounded"
                    >
                      <Trash2 size={16} className="text-red-500" />
                    </button>
                  </div>
                </div>
              ))}
            </div>
            
            <div className="flex space-x-2">
              <input
                type="text"
                placeholder="Nouveau document"
                className="input-field flex-1"
                value={newDoc}
                onChange={(e) => setNewDoc(e.target.value)}
              />
              <button type="button" onClick={addDocument} className="btn-secondary">
                <Plus size={20} />
              </button>
            </div>
          </div>
          
          <div className="flex space-x-3 pt-4">
            <button type="button" onClick={onClose} className="flex-1 btn-outline">
              Annuler
            </button>
            <button type="submit" className="flex-1 btn-primary">
              {service ? 'Mettre à jour' : 'Créer le service'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}

export default ServiceModal