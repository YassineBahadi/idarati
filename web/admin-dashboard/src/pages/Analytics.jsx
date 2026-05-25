import React, { useState, useEffect } from 'react'
import StatisticsCards from '../components/Analytics/StatisticsCards'
import UsageChart from '../components/Analytics/UsageChart'
import IssuesList from '../components/Analytics/IssuesList'
import UserBehavior from '../components/Analytics/UserBehavior'
import { adminAPI } from '../utils/api'

const Analytics = () => {
  const [dashboardStats, setDashboardStats] = useState(null)
  const [dailyUsage, setDailyUsage] = useState(null)
  const [blockagePoints, setBlockagePoints] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchAnalyticsData()
  }, [])

  const fetchAnalyticsData = async () => {
    try {
      const [stats, usage, blockages] = await Promise.all([
        adminAPI.getDashboardStats(),
        adminAPI.getDailyUsage(30),
        adminAPI.getBlockagePoints()
      ])
      setDashboardStats(stats)
      setDailyUsage(usage)
      setBlockagePoints(blockages)
    } catch (error) {
      console.error('Erreur chargement analytics:', error)
    } finally {
      setLoading(false)
    }
  }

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
        <h1 className="text-3xl font-bold text-primary">Supervision & Analyse</h1>
        <p className="text-gray-600 mt-1">Analyser l'utilisation du système et identifier les blocages</p>
      </div>
      
      <StatisticsCards stats={dashboardStats} />
      
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mt-6">
        <UsageChart data={dailyUsage} />
        <IssuesList issues={blockagePoints} />
      </div>
      
      <div className="mt-6">
        <UserBehavior />
      </div>
    </div>
  )
}

export default Analytics