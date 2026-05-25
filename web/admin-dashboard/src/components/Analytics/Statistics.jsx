import React from 'react'
import { TrendingUp, Users, Server, Clock } from 'lucide-react'

const Statistics = () => {
  const stats = [
    { label: 'Utilisateurs actifs', value: '892', icon: Users, trend: '+8%' },
    { label: 'Services en ligne', value: '42', icon: Server, trend: '+2%' },
    { label: 'Requêtes/jour', value: '15.2K', icon: TrendingUp, trend: '+15%' },
    { label: 'Temps moyen', value: '2.4s', icon: Clock, trend: '-0.3s' },
  ]

  return (
    <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
      {stats.map((stat, idx) => (
        <div key={idx} className="bg-white rounded-xl shadow-lg p-6">
          <div className="flex justify-between items-start mb-3">
            <div className="p-2 bg-primary bg-opacity-10 rounded-lg">
              <stat.icon className="text-primary" size={20} />
            </div>
            <span className={`text-sm font-medium ${
              stat.trend.startsWith('+') ? 'text-green-600' : 'text-red-600'
            }`}>
              {stat.trend}
            </span>
          </div>
          <p className="text-2xl font-bold text-primary">{stat.value}</p>
          <p className="text-sm text-gray-600 mt-1">{stat.label}</p>
        </div>
      ))}
    </div>
  )
}

export default Statistics