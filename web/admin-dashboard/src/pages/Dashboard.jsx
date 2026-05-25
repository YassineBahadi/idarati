import React, { useState, useEffect } from 'react'
import { Users, Server, Activity, TrendingUp, AlertCircle, CheckCircle, Clock } from 'lucide-react'
import { adminAPI } from '../utils/api'
import { useNavigate } from 'react-router-dom'

const Dashboard = () => {
  const navigate = useNavigate()
  const [stats, setStats] = useState({
    total_users: 0,
    total_citoyens: 0,
    total_agents: 0,
    total_demandes: 0,
    total_services: 0,
    taux_utilisation: 0,
    demandes_par_statut: {}
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchDashboardData()
  }, [])

  const fetchDashboardData = async () => {
    try {
      // Appel uniquement à getDashboardStats (pas getServiceUsage)
      const dashboardStats = await adminAPI.getDashboardStats()
      setStats(dashboardStats)
    } catch (error) {
      console.error('Erreur chargement dashboard:', error)
    } finally {
      setLoading(false)
    }
  }

  const statCards = [
    { title: 'Utilisateurs total', value: stats.total_users, icon: Users, color: 'primary' },
    { title: 'Citoyens', value: stats.total_citoyens, icon: Users, color: 'secondary' },
    { title: 'Demandes', value: stats.total_demandes, icon: Activity, color: 'tertiary' },
    { title: 'Services', value: stats.total_services, icon: Server, color: 'primary' },
  ]

  if (loading) {
    return (
      <div className="flex items-center justify-center h-96">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-primary"></div>
      </div>
    )
  }

  return (
    <div>
      <div className="mb-8">
        <h1 className="text-3xl font-bold text-primary">Tableau de bord</h1>
        <p className="text-gray-600 mt-1">Bienvenue dans l'espace d'administration globale d'IDARATI</p>
      </div>
      
      {/* Stats Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        {statCards.map((stat, index) => (
          <div key={index} className="bg-white rounded-xl shadow-lg p-6 hover:shadow-xl transition-shadow">
            <div className={`p-3 bg-${stat.color} bg-opacity-10 rounded-lg inline-block`}>
              <stat.icon className={`text-${stat.color}`} size={24} />
            </div>
            <p className="text-2xl font-bold mt-4">{stat.value.toLocaleString()}</p>
            <p className="text-gray-600">{stat.title}</p>
          </div>
        ))}
      </div>
      
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Services disponibles */}
        <div className="bg-white rounded-xl shadow-lg p-6">
          <h2 className="text-xl font-semibold text-primary mb-4">Services disponibles</h2>
          <div className="space-y-4">
            <div className="flex justify-between items-center py-2 border-b border-gray-100">
              <span className="text-gray-600">Nombre total de services</span>
              <span className="font-semibold text-primary text-xl">{stats.total_services}</span>
            </div>
            {stats.total_services > 0 ? (
              <div className="mt-4">
                <button 
                  onClick={() => navigate('/services')}
                  className="text-secondary text-sm hover:underline flex items-center space-x-1"
                >
                  <span>Gérer les services</span>
                  <span>→</span>
                </button>
              </div>
            ) : (
              <div className="bg-neutral p-4 rounded-lg text-center">
                <p className="text-gray-500 text-sm">Aucun service pour le moment</p>
                <button 
                  onClick={() => navigate('/services')}
                  className="btn-primary text-sm mt-2 px-4 py-1"
                >
                  Créer un service
                </button>
              </div>
            )}
          </div>
        </div>
        
        {/* Demandes par statut */}
        <div className="bg-white rounded-xl shadow-lg p-6">
          <h2 className="text-xl font-semibold text-primary mb-4">État des demandes</h2>
          <div className="space-y-3">
            {Object.entries(stats.demandes_par_statut || {}).length > 0 ? (
              Object.entries(stats.demandes_par_statut).map(([statut, count]) => (
                <div key={statut} className="flex justify-between items-center py-2 border-b border-gray-100">
                  <span className="text-gray-600">{statut.replace(/_/g, ' ')}</span>
                  <span className="font-semibold text-primary">{count.toLocaleString()}</span>
                </div>
              ))
            ) : (
              <div className="text-center py-8 text-gray-500">
                <Activity size={40} className="mx-auto mb-3 text-gray-300" />
                <p>Aucune demande pour le moment</p>
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Taux d'utilisation */}
      <div className="mt-6 bg-secondary/10 border-l-4 border-secondary rounded-lg p-4">
        <div className="flex items-start space-x-3">
          <TrendingUp className="text-secondary mt-0.5" size={20} />
          <div>
            <p className="font-semibold text-tertiary"> Taux d'utilisation global</p>
            <p className="text-sm text-gray-700">
              {stats.taux_utilisation}% des utilisateurs ont initié au moins une démarche
            </p>
            {stats.taux_utilisation < 30 && (
              <p className="text-xs text-secondary mt-2">
                ⚠️ Taux faible. Une campagne de sensibilisation pourrait être utile.
              </p>
            )}
          </div>
        </div>
      </div>

      {/* Informations supplémentaires */}
      <div className="mt-6 grid grid-cols-1 md:grid-cols-2 gap-6">
        <div className="bg-white rounded-xl shadow-lg p-6">
          <h2 className="text-lg font-semibold text-primary mb-3 flex items-center space-x-2">
            <Users size={18} className="text-secondary" />
            <span>Répartition des utilisateurs</span>
          </h2>
          <div className="space-y-3">
            <div>
              <div className="flex justify-between text-sm mb-1">
                <span>Citoyens</span>
                <span>{stats.total_citoyens} ({Math.round((stats.total_citoyens / stats.total_users) * 100)}%)</span>
              </div>
              <div className="w-full h-2 bg-neutral rounded-full overflow-hidden">
                <div 
                  className="h-full bg-primary rounded-full"
                  style={{ width: `${(stats.total_citoyens / stats.total_users) * 100}%` }}
                ></div>
              </div>
            </div>
            <div>
              <div className="flex justify-between text-sm mb-1">
                <span>Agents</span>
                <span>{stats.total_agents} ({Math.round((stats.total_agents / stats.total_users) * 100)}%)</span>
              </div>
              <div className="w-full h-2 bg-neutral rounded-full overflow-hidden">
                <div 
                  className="h-full bg-secondary rounded-full"
                  style={{ width: `${(stats.total_agents / stats.total_users) * 100}%` }}
                ></div>
              </div>
            </div>
          </div>
        </div>

        <div className="bg-white rounded-xl shadow-lg p-6">
          <h2 className="text-lg font-semibold text-primary mb-3 flex items-center space-x-2">
            <Clock size={18} className="text-secondary" />
            <span>Actions rapides</span>
          </h2>
          <div className="space-y-3">
            <button 
              onClick={() => navigate('/users')}
              className="w-full text-left px-4 py-2 bg-neutral rounded-lg hover:bg-primary/10 transition-colors"
            >
               Ajouter un utilisateur
            </button>
            <button 
              onClick={() => navigate('/services')}
              className="w-full text-left px-4 py-2 bg-neutral rounded-lg hover:bg-primary/10 transition-colors"
            >
               Ajouter un service
            </button>
            <button 
              onClick={() => navigate('/analytics')}
              className="w-full text-left px-4 py-2 bg-neutral rounded-lg hover:bg-primary/10 transition-colors"
            >
              📊 Voir les statistiques détaillées
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}

export default Dashboard