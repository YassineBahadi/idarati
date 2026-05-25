import React from 'react'
import { TrendingUp, Users, Activity, AlertTriangle, Calendar, Clock } from 'lucide-react'

const StatisticsCards = () => {
  const stats = [
    { 
      label: 'Utilisateurs actifs', 
      value: '1,847', 
      change: '+8%', 
      icon: Users,
      color: 'primary',
      period: 'vs mois dernier'
    },
    { 
      label: 'Demandes traitées', 
      value: '12,450', 
      change: '+15%', 
      icon: TrendingUp,
      color: 'secondary',
      period: 'ce mois'
    },
    { 
      label: 'Taux de satisfaction', 
      value: '94%', 
      change: '+3%', 
      icon: Activity,
      color: 'tertiary',
      period: 'vs mois dernier'
    },
    { 
      label: 'Blocages actifs', 
      value: '23', 
      change: '-5', 
      icon: AlertTriangle,
      color: 'secondary',
      period: 'cette semaine',
      isAlert: true
    },
  ]

  return (
    <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
      {stats.map((stat, idx) => (
        <div key={idx} className="bg-white rounded-xl shadow-lg p-6 hover:shadow-xl transition-shadow">
          <div className="flex justify-between items-start mb-3">
            <div className={`p-3 bg-${stat.color} bg-opacity-10 rounded-lg`}>
              <stat.icon className={`text-${stat.color}`} size={24} />
            </div>
            <div className="text-right">
              <span className={`text-sm font-medium ${stat.change.startsWith('+') ? 'text-green-600' : 'text-red-600'}`}>
                {stat.change}
              </span>
              <p className="text-xs text-gray-400">{stat.period}</p>
            </div>
          </div>
          <p className="text-3xl font-bold text-gray-800">{stat.value}</p>
          <p className="text-sm text-gray-500 mt-1">{stat.label}</p>
          {stat.isAlert && (
            <div className="mt-3 text-xs text-secondary">⚠️ Nécessite une attention</div>
          )}
        </div>
      ))}
    </div>
  )
}

export default StatisticsCards