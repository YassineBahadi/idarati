import React from 'react'
import { AlertCircle, CheckCircle, Clock, XCircle, Filter, TrendingUp, Users, AlertTriangle } from 'lucide-react'

const IssuesList = ({ issues }) => {
  if (!issues || issues.length === 0) {
    return (
      <div className="bg-white rounded-xl shadow-lg p-6">
        <h2 className="text-xl font-semibold text-primary mb-4">Points de blocage</h2>
        <div className="text-center py-8 text-gray-500">
          <CheckCircle size={48} className="mx-auto text-green-500 mb-2" />
          <p>Aucun point de blocage détecté</p>
        </div>
      </div>
    )
  }

  return (
    <div className="bg-white rounded-xl shadow-lg p-6">
      <div className="flex justify-between items-center mb-6">
        <div>
          <h2 className="text-xl font-semibold text-primary">Points de blocage</h2>
          <p className="text-sm text-gray-500">Demandes bloquées par service</p>
        </div>
      </div>
      
      <div className="space-y-4">
        {issues.map((issue, index) => (
          <div key={index} className="p-4 border border-gray-100 rounded-lg hover:shadow-md transition-shadow">
            <div className="flex items-start space-x-3">
              <AlertTriangle className="text-secondary" size={20} />
              <div className="flex-1">
                <div className="flex justify-between items-start mb-2">
                  <h3 className="font-semibold text-gray-800">{issue.service_nom}</h3>
                  <span className="px-2 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-700">
                    {issue.nombre_blocages} bloqué(s)
                  </span>
                </div>
                <p className="text-sm text-gray-600 mb-2">
                  Blocage à l'étape : {issue.etape || 'Documents en attente'}
                </p>
                <div className="flex items-center space-x-4 text-xs text-gray-400">
                  <span className="flex items-center space-x-1">
                    <Clock size={12} />
                    <span>En attente depuis +7 jours</span>
                  </span>
                </div>
              </div>
            </div>
          </div>
        ))}
      </div>
      
      <div className="mt-4 p-3 bg-secondary/10 rounded-lg">
        <p className="text-sm text-tertiary font-medium">📊 Recommandation :</p>
        <p className="text-sm text-gray-700 mt-1">
          Simplifier les étapes de soumission de documents pour réduire les blocages.
        </p>
      </div>
    </div>
  )
}

export default IssuesList