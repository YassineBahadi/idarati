import React from 'react'
import StatisticsCards from '../components/Analytics/StatisticsCards'
import UsageChart from '../components/Analytics/UsageChart'
import IssuesList from '../components/Analytics/IssuesList'
import UserBehavior from '../components/Analytics/UserBehavior'

const Analytics = () => {
  return (
    <div>
      <div className="mb-8">
        <h1 className="text-3xl font-bold text-primary">Supervision & Analyse</h1>
        <p className="text-gray-600 mt-1">Analyser l'utilisation du système et identifier les blocages</p>
      </div>
      
      <StatisticsCards />
      
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mt-6">
        <UsageChart />
        <IssuesList />
      </div>
      
      <div className="mt-6">
        <UserBehavior />
      </div>
    </div>
  )
}

export default Analytics