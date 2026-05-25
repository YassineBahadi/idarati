import React from 'react'
import { AlertCircle, CheckCircle, Clock } from 'lucide-react'

const IssuesList = () => {
  const issues = [
    { id: 1, type: 'warning', message: 'Le service API répond lentement', time: 'Il y a 5 min', status: 'en cours' },
    { id: 2, type: 'error', message: 'Base de données à 85% de capacité', time: 'Il y a 15 min', status: 'critique' },
    { id: 3, type: 'info', message: 'Mise à jour planifiée ce soir', time: 'Il y a 1 heure', status: 'planifié' },
    { id: 4, type: 'success', message: 'Problème de cache résolu', time: 'Il y a 2 heures', status: 'résolu' },
  ]

  const getIcon = (type) => {
    switch(type) {
      case 'warning': return <AlertCircle className="text-secondary" size={20} />
      case 'error': return <AlertCircle className="text-red-500" size={20} />
      case 'success': return <CheckCircle className="text-green-500" size={20} />
      default: return <Clock className="text-primary" size={20} />
    }
  }

  const getStatusColor = (status) => {
    switch(status) {
      case 'critique': return 'bg-red-100 text-red-700'
      case 'en cours': return 'bg-secondary bg-opacity-20 text-secondary'
      case 'résolu': return 'bg-green-100 text-green-700'
      default: return 'bg-neutral text-primary'
    }
  }

  return (
    <div className="bg-white rounded-xl shadow-lg p-6">
      <h2 className="text-xl font-semibold text-primary mb-4">Problèmes identifiés</h2>
      <div className="space-y-4">
        {issues.map((issue) => (
          <div key={issue.id} className="flex items-start space-x-3 p-3 hover:bg-neutral rounded-lg transition-colors">
            {getIcon(issue.type)}
            <div className="flex-1">
              <p className="font-medium text-gray-800">{issue.message}</p>
              <div className="flex items-center space-x-3 mt-1">
                <span className="text-xs text-gray-500">{issue.time}</span>
                <span className={`text-xs px-2 py-1 rounded-full ${getStatusColor(issue.status)}`}>
                  {issue.status}
                </span>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}

export default IssuesList