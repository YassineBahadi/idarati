import React from 'react'
import { LineChart, Line, AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Legend } from 'recharts'
import { Calendar, Download } from 'lucide-react'

const UsageChart = () => {
  const data = [
    { name: 'Sem 1', utilisations: 2400, services: 1800, blocages: 12 },
    { name: 'Sem 2', utilisations: 3200, services: 2400, blocages: 8 },
    { name: 'Sem 3', utilisations: 4100, services: 3200, blocages: 15 },
    { name: 'Sem 4', utilisations: 4800, services: 3900, blocages: 10 },
    { name: 'Sem 5', utilisations: 5200, services: 4300, blocages: 18 },
    { name: 'Sem 6', utilisations: 6100, services: 5100, blocages: 7 },
    { name: 'Sem 7', utilisations: 5800, services: 4800, blocages: 14 },
    { name: 'Sem 8', utilisations: 7200, services: 6100, blocages: 9 },
  ]

  const [period, setPeriod] = React.useState('weekly')

  return (
    <div className="bg-white rounded-xl shadow-lg p-6">
      <div className="flex justify-between items-center mb-6">
        <div>
          <h2 className="text-xl font-semibold text-primary">Évolution des utilisations</h2>
          <p className="text-sm text-gray-500">Suivi de l'activité du système</p>
        </div>
        <div className="flex space-x-2">
          <button
            onClick={() => setPeriod('weekly')}
            className={`px-3 py-1 rounded-lg text-sm transition-all ${
              period === 'weekly' ? 'bg-primary text-white' : 'bg-neutral text-gray-600'
            }`}
          >
            Hebdo
          </button>
          <button
            onClick={() => setPeriod('monthly')}
            className={`px-3 py-1 rounded-lg text-sm transition-all ${
              period === 'monthly' ? 'bg-primary text-white' : 'bg-neutral text-gray-600'
            }`}
          >
            Mensuel
          </button>
          <button className="p-2 hover:bg-neutral rounded-lg">
            <Download size={18} className="text-gray-500" />
          </button>
        </div>
      </div>
      
      <ResponsiveContainer width="100%" height={350}>
        <AreaChart data={data}>
          <defs>
            <linearGradient id="colorUtilisations" x1="0" y1="0" x2="0" y2="1">
              <stop offset="5%" stopColor="#005C39" stopOpacity={0.3}/>
              <stop offset="95%" stopColor="#005C39" stopOpacity={0}/>
            </linearGradient>
            <linearGradient id="colorServices" x1="0" y1="0" x2="0" y2="1">
              <stop offset="5%" stopColor="#C5A059" stopOpacity={0.3}/>
              <stop offset="95%" stopColor="#C5A059" stopOpacity={0}/>
            </linearGradient>
          </defs>
          <CartesianGrid strokeDasharray="3 3" stroke="#e0e0e0" />
          <XAxis dataKey="name" stroke="#888" />
          <YAxis stroke="#888" />
          <Tooltip 
            contentStyle={{ 
              backgroundColor: 'white', 
              borderRadius: '8px',
              border: '1px solid #e0e0e0',
              boxShadow: '0 4px 6px rgba(0,0,0,0.1)'
            }}
          />
          <Legend />
          <Area 
            type="monotone" 
            dataKey="utilisations" 
            name="Utilisations"
            stroke="#005C39" 
            strokeWidth={2}
            fill="url(#colorUtilisations)"
          />
          <Area 
            type="monotone" 
            dataKey="services" 
            name="Services actifs"
            stroke="#C5A059" 
            strokeWidth={2}
            fill="url(#colorServices)"
          />
        </AreaChart>
      </ResponsiveContainer>
      
      <div className="mt-4 p-3 bg-neutral rounded-lg">
        <div className="flex justify-between text-sm">
          <div>
            <span className="text-gray-500">Utilisations totales :</span>
            <span className="font-semibold text-primary ml-2">41,700</span>
          </div>
          <div>
            <span className="text-gray-500">Services actifs :</span>
            <span className="font-semibold text-secondary ml-2">33,400</span>
          </div>
          <div>
            <span className="text-gray-500">Taux croissance :</span>
            <span className="font-semibold text-green-600 ml-2">+18.5%</span>
          </div>
        </div>
      </div>
    </div>
  )
}

export default UsageChart