import React from 'react'
import { AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Legend } from 'recharts'
import { Download, Calendar } from 'lucide-react'

const UsageChart = ({ data }) => {
  if (!data) return null

  const chartData = data.dates.map((date, index) => ({
    name: date.substring(5),
    demandes: data.demandes[index]
  }))

  return (
    <div className="bg-white rounded-xl shadow-lg p-6">
      <div className="flex justify-between items-center mb-6">
        <div>
          <h2 className="text-xl font-semibold text-primary">Évolution des demandes</h2>
          <p className="text-sm text-gray-500">Suivi de l'activité du système</p>
        </div>
        <div className="flex space-x-2">
          <button className="p-2 hover:bg-neutral rounded-lg">
            <Calendar size={18} className="text-gray-500" />
          </button>
          <button className="p-2 hover:bg-neutral rounded-lg">
            <Download size={18} className="text-gray-500" />
          </button>
        </div>
      </div>
      
      <ResponsiveContainer width="100%" height={350}>
        <AreaChart data={chartData}>
          <defs>
            <linearGradient id="colorDemandes" x1="0" y1="0" x2="0" y2="1">
              <stop offset="5%" stopColor="#005C39" stopOpacity={0.3}/>
              <stop offset="95%" stopColor="#005C39" stopOpacity={0}/>
            </linearGradient>
          </defs>
          <CartesianGrid strokeDasharray="3 3" stroke="#e0e0e0" />
          <XAxis dataKey="name" stroke="#888" />
          <YAxis stroke="#888" />
          <Tooltip 
            contentStyle={{ 
              backgroundColor: 'white', 
              borderRadius: '8px',
              border: '1px solid #e0e0e0'
            }}
          />
          <Legend />
          <Area 
            type="monotone" 
            dataKey="demandes" 
            name="Nombre de demandes"
            stroke="#005C39" 
            strokeWidth={2}
            fill="url(#colorDemandes)"
          />
        </AreaChart>
      </ResponsiveContainer>
      
      <div className="mt-4 p-3 bg-neutral rounded-lg">
        <div className="flex justify-between text-sm">
          <div>
            <span className="text-gray-500">Total demandes :</span>
            <span className="font-semibold text-primary ml-2">
              {chartData.reduce((sum, d) => sum + d.demandes, 0).toLocaleString()}
            </span>
          </div>
          <div>
            <span className="text-gray-500">Moyenne journalière :</span>
            <span className="font-semibold text-secondary ml-2">
              {Math.round(chartData.reduce((sum, d) => sum + d.demandes, 0) / chartData.length).toLocaleString()}
            </span>
          </div>
        </div>
      </div>
    </div>
  )
}

export default UsageChart