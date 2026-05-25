import React from 'react'
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, PieChart, Pie, Cell } from 'recharts'
import { Users, Target, AlertCircle } from 'lucide-react'

const UserBehavior = () => {
  const abandonmentData = [
    { name: 'CIN', taux: 32, users: 12450 },
    { name: 'Passeport', taux: 28, users: 8760 },
    { name: 'Permis', taux: 25, users: 6540 },
    { name: 'État civil', taux: 18, users: 4320 },
  ]

  const blockStepsData = [
    { step: 'Étape 1', abandon: 5 },
    { step: 'Étape 2', abandon: 12 },
    { step: 'Étape 3', abandon: 28 },
    { step: 'Étape 4', abandon: 35 },
    { step: 'Étape 5', abandon: 20 },
  ]

  const deviceData = [
    { name: 'Mobile', value: 68, color: '#005C39' },
    { name: 'Tablette', value: 12, color: '#C5A059' },
    { name: 'Desktop', value: 20, color: '#1B4332' },
  ]

  const COLORS = ['#005C39', '#C5A059', '#1B4332']

  return (
    <div className="bg-white rounded-xl shadow-lg p-6">
      <h2 className="text-xl font-semibold text-primary mb-6">Comportement utilisateur</h2>
      
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
        {/* Abandon par service */}
        <div>
          <h3 className="font-medium text-gray-700 mb-4 flex items-center space-x-2">
            <Target size={18} className="text-secondary" />
            <span>Taux d'abandon par service</span>
          </h3>
          <ResponsiveContainer width="100%" height={250}>
            <BarChart data={abandonmentData}>
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis dataKey="name" />
              <YAxis unit="%" />
              <Tooltip />
              <Bar dataKey="taux" fill="#C5A059" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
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
              <Tooltip />
            </PieChart>
          </ResponsiveContainer>
        </div>
      </div>
      
      {/* Points de blocage */}
      <div className="mt-6">
        <h3 className="font-medium text-gray-700 mb-4 flex items-center space-x-2">
          <AlertCircle size={18} className="text-secondary" />
          <span>Points de blocage par étape</span>
        </h3>
        <ResponsiveContainer width="100%" height={250}>
          <BarChart data={blockStepsData} layout="vertical">
            <CartesianGrid strokeDasharray="3 3" />
            <XAxis type="number" unit="%" />
            <YAxis type="category" dataKey="step" />
            <Tooltip />
            <Bar dataKey="abandon" fill="#005C39" radius={[0, 4, 4, 0]} />
          </BarChart>
        </ResponsiveContainer>
      </div>
      
      <div className="mt-4 p-3 bg-secondary/10 rounded-lg">
        <p className="text-sm text-tertiary font-medium">📊 Recommandation :</p>
        <p className="text-sm text-gray-700 mt-1">
          Le service CIN présente le plus haut taux d'abandon (32%). Une simplification des étapes 3 et 4 est recommandée.
        </p>
      </div>
    </div>
  )
}

export default UserBehavior