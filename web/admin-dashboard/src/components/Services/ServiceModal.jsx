import React, { useState, useEffect } from 'react'
import { X, Plus, Trash2, GripVertical, AlertCircle } from 'lucide-react'
import { adminAPI } from '../../utils/api'

const ServiceModal = ({ service, onClose, onSave }) => {
  const [formData, setFormData] = useState({
    nom: '',
    description: '',
    type: 'cin',
    frais: '',
    administration: '',
    delai_traitement: 7,
    service_id: null,
    etapes: [],
    documents_requis: []
  })
  const [newStep, setNewStep] = useState('')
  const [newDoc, setNewDoc] = useState('')
  const [loading, setLoading] = useState(false)
  const [errors, setErrors] = useState({})

  useEffect(() => {
    if (service) {
      setFormData({
        nom: service.nom || '',
        description: service.description || '',
        type: service.type || 'cin',
        frais: service.frais || '',
        administration: service.administration || '',
        delai_traitement: service.delai_traitement || 7,
        service_id: service.service_id || null,
        etapes: service.etapes || [],
        documents_requis: service.documents_requis || []
      })
    }
  }, [service])

  const validateForm = () => {
    const newErrors = {}
    if (!formData.nom.trim()) newErrors.nom = 'Nom du service requis'
    if (formData.etapes.length === 0) newErrors.etapes = 'Au moins une étape requise'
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
      if (service) {
        await adminAPI.updateService(service.id, formData)
      } else {
        await adminAPI.createService(formData)
      }
      if (onSave) onSave()
    } catch (error) {
      console.error('Erreur sauvegarde:', error)
      alert(error.message || 'Erreur lors de la sauvegarde du service')
    } finally {
      setLoading(false)
    }
  }

  const addStep = () => {
    if (newStep.trim()) {
      setFormData({
        ...formData,
        etapes: [...formData.etapes, { 
          id: Date.now(), 
          ordre: formData.etapes.length + 1,
          titre: newStep, 
          description: '' 
        }]
      })
      setNewStep('')
    }
  }

  const removeStep = (stepId) => {
    const newEtapes = formData.etapes.filter(s => s.id !== stepId)
    newEtapes.forEach((step, idx) => { step.ordre = idx + 1 })
    setFormData({...formData, etapes: newEtapes})
  }

  const updateStepTitle = (stepId, newTitle) => {
    setFormData({
      ...formData,
      etapes: formData.etapes.map(step => 
        step.id === stepId ? { ...step, titre: newTitle } : step
      )
    })
  }

  const addDocument = () => {
    if (newDoc.trim()) {
      setFormData({
        ...formData,
        documents_requis: [...formData.documents_requis, { 
          id: Date.now(), 
          nom: newDoc, 
          ordre: formData.documents_requis.length + 1,
          required: true 
        }]
      })
      setNewDoc('')
    }
  }

  const removeDocument = (docId) => {
    const newDocs = formData.documents_requis.filter(d => d.id !== docId)
    newDocs.forEach((doc, idx) => { doc.ordre = idx + 1 })
    setFormData({...formData, documents_requis: newDocs})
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
          <button onClick={onClose} className="p-2 hover:bg-neutral rounded-lg transition-colors">
            <X size={24} />
          </button>
        </div>
        
        <form onSubmit={handleSubmit} className="p-6 space-y-6">
          <div className="space-y-4">
            <h3 className="font-semibold text-primary border-b pb-2">Informations générales</h3>
            
            <div>
              <label className="label-field">Nom du service <span className="text-red-500">*</span></label>
              <input
                type="text"
                required
                className={`input-field ${errors.nom ? 'border-red-500' : ''}`}
                placeholder="Ex: Carte d'Identité Nationale"
                value={formData.nom}
                onChange={(e) => setFormData({...formData, nom: e.target.value})}
              />
              {errors.nom && <p className="text-red-500 text-xs mt-1">{errors.nom}</p>}
            </div>
            
            <div>
              <label className="label-field">Description</label>
              <textarea
                rows="3"
                className="input-field"
                placeholder="Description détaillée du service..."
                value={formData.description}
                onChange={(e) => setFormData({...formData, description: e.target.value})}
              />
            </div>
            
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="label-field">Catégorie</label>
                <select
                  className="input-field"
                  value={formData.type}
                  onChange={(e) => setFormData({...formData, type: e.target.value})}
                >
                  {categories.map(cat => (
                    <option key={cat.value} value={cat.value}>{cat.label}</option>
                  ))}
                </select>
              </div>
              
              <div>
                <label className="label-field">Frais</label>
                <input
                  type="text"
                  className="input-field"
                  placeholder="Ex: 200 MAD"
                  value={formData.frais}
                  onChange={(e) => setFormData({...formData, frais: e.target.value})}
                />
              </div>
            </div>
            
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="label-field">Administration responsable</label>
                <input
                  type="text"
                  className="input-field"
                  placeholder="Ex: Wilaya, Commune..."
                  value={formData.administration}
                  onChange={(e) => setFormData({...formData, administration: e.target.value})}
                />
              </div>
              
              <div>
                <label className="label-field">Délai traitement (jours)</label>
                <input
                  type="number"
                  className="input-field"
                  value={formData.delai_traitement}
                  onChange={(e) => setFormData({...formData, delai_traitement: parseInt(e.target.value)})}
                />
              </div>
            </div>
          </div>
          
          <div className="space-y-4">
            <h3 className="font-semibold text-primary border-b pb-2">
              Étapes de la démarche <span className="text-red-500 text-sm">*</span>
            </h3>
            
            <div className="space-y-2">
              {formData.etapes.map((step, index) => (
                <div key={step.id} className="flex items-center space-x-2 p-2 bg-neutral rounded-lg">
                  <GripVertical size={16} className="text-gray-400" />
                  <span className="text-sm font-medium text-primary w-8">{step.ordre}</span>
                  <input
                    type="text"
                    className="flex-1 px-2 py-1 bg-white border border-gray-200 rounded focus:outline-none focus:ring-2 focus:ring-primary"
                    value={step.titre}
                    onChange={(e) => updateStepTitle(step.id, e.target.value)}
                    placeholder="Nom de l'étape"
                  />
                  <button
                    type="button"
                    onClick={() => removeStep(step.id)}
                    className="p-1 hover:bg-gray-200 rounded transition-colors"
                  >
                    <Trash2 size={16} className="text-red-500" />
                  </button>
                </div>
              ))}
            </div>
            
            <div className="flex space-x-2">
              <input
                type="text"
                placeholder="Nouvelle étape (ex: Préparer les documents)"
                className="input-field flex-1"
                value={newStep}
                onChange={(e) => setNewStep(e.target.value)}
                onKeyPress={(e) => e.key === 'Enter' && addStep()}
              />
              <button type="button" onClick={addStep} className="btn-secondary">
                <Plus size={20} />
              </button>
            </div>
            {errors.etapes && <p className="text-red-500 text-xs">{errors.etapes}</p>}
          </div>
          
          <div className="space-y-4">
            <h3 className="font-semibold text-primary border-b pb-2">Documents requis</h3>
            
            <div className="space-y-2">
              {formData.documents_requis.map((doc) => (
                <div key={doc.id} className="flex items-center justify-between p-2 bg-neutral rounded-lg">
                  <span className="text-sm">{doc.nom}</span>
                  <button
                    type="button"
                    onClick={() => removeDocument(doc.id)}
                    className="p-1 hover:bg-gray-200 rounded transition-colors"
                  >
                    <Trash2 size={16} className="text-red-500" />
                  </button>
                </div>
              ))}
            </div>
            
            <div className="flex space-x-2">
              <input
                type="text"
                placeholder="Nouveau document (ex: Photo d'identité)"
                className="input-field flex-1"
                value={newDoc}
                onChange={(e) => setNewDoc(e.target.value)}
                onKeyPress={(e) => e.key === 'Enter' && addDocument()}
              />
              <button type="button" onClick={addDocument} className="btn-secondary">
                <Plus size={20} />
              </button>
            </div>
          </div>
          
          <div className="bg-secondary/10 p-3 rounded-lg flex items-start space-x-2">
            <AlertCircle size={18} className="text-secondary mt-0.5" />
            <p className="text-xs text-gray-700">
              Le service sera visible par tous les citoyens immédiatement après création.
            </p>
          </div>
          
          <div className="flex space-x-3 pt-4">
            <button type="button" onClick={onClose} className="flex-1 btn-outline">
              Annuler
            </button>
            <button type="submit" disabled={loading} className="flex-1 btn-primary">
              {loading ? 'Enregistrement...' : (service ? 'Mettre à jour' : 'Créer le service')}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}

export default ServiceModal