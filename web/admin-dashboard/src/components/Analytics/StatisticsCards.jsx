import React from 'react'
import { TrendingUp, Users, Activity, AlertTriangle } from 'lucide-react'

const StatisticsCards = ({ stats }) => {
  if (!stats) return null

  const cards = [
    { 
      label: 'Utilisateurs total', 
      value: stats.total_users, 
      icon: Users,
      color: 'primary'
    },
    { 
      label: 'Demandes totales', 
      value: stats.total_demandes, 
      icon: Activity,
      color: 'secondary'
    },
    { 
      label: 'Services actifs', 
      value: stats.total_services, 
      icon: TrendingUp,
      color: 'tertiary'
    },
    { 
      label: 'Taux d\'utilisation', 
      value: `${stats.taux_utilisation}%`, 
      icon: AlertTriangle,
      color: 'secondary'
    },
  ]

  return (
    <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
      {cards.map((card, idx) => (
        <div key={idx} className="bg-white rounded-xl shadow-lg p-6">
          <div className={`p-3 bg-${card.color} bg-opacity-10 rounded-lg inline-block`}>
            <card.icon className={`text-${card.color}`} size={24} />
          </div>
          <p className="text-2xl font-bold mt-4">{card.value.toLocaleString()}</p>
          <p className="text-sm text-gray-500">{card.label}</p>
        </div>
      ))}
    </div>
  )
}

export default StatisticsCards