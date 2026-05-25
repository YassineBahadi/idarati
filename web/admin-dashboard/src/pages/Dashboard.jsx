import React from 'react'
import { Users, Server, Activity, TrendingUp, AlertCircle, CheckCircle, Clock } from 'lucide-react'

const Dashboard = () => {
  const stats = [
    { title: 'Utilisateurs total', value: '2,415', icon: Users, color: 'primary', change: '+12%', changeType: 'up' },
    { title: 'Services actifs', value: '18', icon: Server, color: 'secondary', change: '+3', changeType: 'up' },
    { title: 'Taux utilisation', value: '87%', icon: Activity, color: 'tertiary', change: '+5%', changeType: 'up' },
    { title: 'Blocages', value: '23', icon: TrendingUp, color: 'primary', change: '-8', changeType: 'down' },
  ]

  const recentActivities = [
    { id: 1, action: 'Nouveau compte créé', user: 'Ahmed Benali', time: 'Il y a 5 min', type: 'success' },
    { id: 2, action: 'Service modifié', user: 'Service CIN', time: 'Il y a 1 heure', type: 'info' },
    { id: 3, action: 'Blocage détecté', user: 'Utilisateur #2341', time: 'Il y a 2 heures', type: 'warning' },
    { id: 4, action: 'Nouvel agent ajouté', user: 'Fatima Zahra', time: 'Il y a 3 heures', type: 'success' },
  ]

  const topServices = [
    { name: 'Carte Nationale', usage: 12450, percentage: 95 },
    { name: 'Passeport', usage: 8760, percentage: 78 },
    { name: 'Permis de conduire', usage: 6540, percentage: 62 },
    { name: 'État civil', usage: 4320, percentage: 45 },
  ]

  return (
    <div>
      <div className="mb-8">
        <h1 className="text-3xl font-bold text-primary">Tableau de bord</h1>
        <p className="text-gray-600 mt-1">Bienvenue dans l'espace d'administration globale d'IDARATI</p>
      </div>
      
      {/* Stats Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        {stats.map((stat, index) => (
          <div key={index} className="bg-white rounded-xl shadow-lg p-6 hover:shadow-xl transition-shadow">
            <div className="flex items-center justify-between mb-4">
              <div className={`p-3 bg-${stat.color} bg-opacity-10 rounded-lg`}>
                <stat.icon className={`text-${stat.color}`} size={24} />
              </div>
              <span className={`text-sm font-medium ${stat.changeType === 'up' ? 'text-green-600' : 'text-red-600'}`}>
                {stat.change}
              </span>
            </div>
            <h3 className="text-2xl font-bold text-gray-800">{stat.value}</h3>
            <p className="text-gray-600 mt-1">{stat.title}</p>
          </div>
        ))}
      </div>
      
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Recent Activity */}
        <div className="bg-white rounded-xl shadow-lg p-6">
          <h2 className="text-xl font-semibold text-primary mb-4">Activité récente</h2>
          <div className="space-y-4">
            {recentActivities.map((activity) => (
              <div key={activity.id} className="flex items-center justify-between py-2 border-b border-gray-100">
                <div className="flex items-center space-x-3">
                  {activity.type === 'success' && <CheckCircle size={16} className="text-green-500" />}
                  {activity.type === 'warning' && <AlertCircle size={16} className="text-secondary" />}
                  {activity.type === 'info' && <Clock size={16} className="text-primary" />}
                  <div>
                    <p className="font-medium">{activity.action}</p>
                    <p className="text-sm text-gray-500">{activity.user}</p>
                  </div>
                </div>
                <span className="text-xs text-gray-400">{activity.time}</span>
              </div>
            ))}
          </div>
        </div>
        
        {/* Top Services */}
        <div className="bg-white rounded-xl shadow-lg p-6">
          <h2 className="text-xl font-semibold text-primary mb-4">Services les plus utilisés</h2>
          <div className="space-y-4">
            {topServices.map((service, i) => (
              <div key={i}>
                <div className="flex justify-between mb-1">
                  <span className="font-medium text-gray-700">{service.name}</span>
                  <span className="text-sm text-gray-500">{service.usage.toLocaleString()} demandes</span>
                </div>
                <div className="w-full h-2 bg-neutral rounded-full overflow-hidden">
                  <div 
                    className="h-full bg-secondary rounded-full transition-all duration-500"
                    style={{ width: `${service.percentage}%` }}
                  ></div>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Alert Section */}
      <div className="mt-6 bg-secondary/10 border-l-4 border-secondary rounded-lg p-4">
        <div className="flex items-start space-x-3">
          <AlertCircle className="text-secondary mt-0.5" size={20} />
          <div>
            <p className="font-semibold text-tertiary">⚠️ Blocages utilisateurs détectés</p>
            <p className="text-sm text-gray-700">3 démarches administratives ont un taux d'abandon élevé cette semaine. Analyse recommandée.</p>
          </div>
        </div>
      </div>
    </div>
  )
}

export default Dashboard