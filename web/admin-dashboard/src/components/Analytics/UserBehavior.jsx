import React from 'react'
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, PieChart, Pie, Cell } from 'recharts'
import { Users, Target, AlertCircle, TrendingUp } from 'lucide-react'

const UserBehavior = () => {
  // Données mockées (à remplacer par des données réelles de l'API)
  const deviceData = [
    { name: 'Mobile', value: 68, color: '#005C39' },
    { name: 'Tablette', value: 12, color: '#C5A059' },
    { name: 'Desktop', value: 20, color: '#1B4332' },
  ]

  const stepAbandonData = [
    { step: 'Étape 1', abandon: 5 },
    { step: 'Étape 2', abandon: 12 },
    { step: 'Étape 3', abandon: 28 },
    { step: 'Étape 4', abandon: 35 },
    { step: 'Étape 5', abandon: 20 },
  ]

  const COLORS = ['#005C39', '#C5A059', '#1B4332']

  return (
    <div className="bg-white rounded-xl shadow-lg p-6">
      <h2 className="text-xl font-semibold text-primary mb-6">Comportement utilisateur</h2>
      
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
        {/* Abandon par étape */}
        <div>
          <h3 className="font-medium text-gray-700 mb-4 flex items-center space-x-2">
            <Target size={18} className="text-secondary" />
            <span>Taux d'abandon par étape</span>
          </h3>
          <ResponsiveContainer width="100%" height={250}>
            <BarChart data={stepAbandonData} layout="vertical">
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis type="number" unit="%" />
              <YAxis type="category" dataKey="step" />
              <Tooltip formatter={(value) => `${value}%`} />
              <Bar dataKey="abandon" fill="#C5A059" radius={[0, 4, 4, 0]} />
            </BarChart>
          </ResponsiveContainer>
          <p className="text-xs text-gray-500 text-center mt-2">
            ⚠️ Fort taux d'abandon aux étapes 3 et 4
          </p>
        </div>
        
        {/* Répartition par appareil */}
        <div>
          <h3 className="font-medium text-gray-700 mb-4 flex items-center space-x-2">
            <Users size={18} className="text-secondary" />
            <span>Utilisation par appareil</span>
          </h3>
          <ResponsiveContainer width="100%" height={250}>
            <PieChart>
              <Pie
                data={deviceData}
                cx="50%"
                cy="50%"
                labelLine={false}
                label={({ name, percent }) => `${name}: ${(percent * 100).toFixed(0)}%`}
                outerRadius={80}
                fill="#8884d8"
                dataKey="value"
              >
                {deviceData.map((entry, index) => (
                  <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                ))}
              </Pie>
              <Tooltip formatter={(value) => `${value}%`} />
            </PieChart>
          </ResponsiveContainer>
          <p className="text-xs text-gray-500 text-center mt-2">
            📱 68% des utilisateurs utilisent l'application sur mobile
          </p>
        </div>
      </div>
      
      <div className="mt-6 p-3 bg-secondary/10 rounded-lg">
        <div className="flex items-start space-x-2">
          <TrendingUp size={18} className="text-secondary mt-0.5" />
          <div>
            <p className="text-sm font-semibold text-tertiary">Analyse comportementale :</p>
            <p className="text-sm text-gray-700">
              Les utilisateurs abandonnent principalement lors de l'upload des documents. 
              Simplifier ce processus pourrait réduire le taux d'abandon de 35% à 15%.
            </p>
          </div>
        </div>
      </div>
    </div>
  )
}

export default UserBehavior