const API_BASE_URL = 'http://localhost:8015'

export const adminAPI = {
  // ========== AUTHENTIFICATION ==========
  login: async (email, password) => {
    const response = await fetch(`${API_BASE_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ 
        identifiant: email,
        mot_de_passe: password 
      })
    })
    
    if (!response.ok) {
      const error = await response.json()
      throw new Error(error.detail || 'Erreur de connexion')
    }
    
    const data = await response.json()
    
    // Stocker le token et les infos
    localStorage.setItem('access_token', data.access_token)
    localStorage.setItem('user', JSON.stringify({
      id: data.user?.id,
      nom: data.user?.nom,
      prenom: data.user?.prenom,
      role: data.user?.role
    }))
    localStorage.setItem('auth', 'true')
    
    return data
  },
  
  logout: () => {
    localStorage.removeItem('access_token')
    localStorage.removeItem('user')
    localStorage.removeItem('auth')
  },
  
  getToken: () => {
    return localStorage.getItem('access_token')
  },
  
  isAuthenticated: () => {
    return localStorage.getItem('auth') === 'true'
  },
  
  // ========== UTILISATEURS ==========
  getUsers: async () => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/users`, {
      method: 'GET',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      }
    })
    
    if (!response.ok) {
      throw new Error('Erreur lors du chargement des utilisateurs')
    }
    
    return response.json()
  },
  
  getUserById: async (userId) => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/users/${userId}`, {
      method: 'GET',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      }
    })
    
    if (!response.ok) {
      throw new Error('Utilisateur non trouvé')
    }
    
    return response.json()
  },
  
  createUser: async (userData) => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/users`, {
      method: 'POST',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify(userData)
    })
    
    if (!response.ok) {
      const error = await response.json()
      throw new Error(error.detail || 'Erreur lors de la création')
    }
    
    return response.json()
  },
  
  updateUser: async (userId, userData) => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/users/${userId}`, {
      method: 'PUT',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify(userData)
    })
    
    if (!response.ok) {
      const error = await response.json()
      throw new Error(error.detail || 'Erreur lors de la modification')
    }
    
    return response.json()
  },
  
  deleteUser: async (userId) => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/users/${userId}`, {
      method: 'DELETE',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      }
    })
    
    if (!response.ok) {
      const error = await response.json()
      throw new Error(error.detail || 'Erreur lors de la suppression')
    }
    
    return response.json()
  },
  
  updateUserRole: async (userId, role) => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/users/${userId}/role`, {
      method: 'PUT',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify({ role })
    })
    
    if (!response.ok) {
      const error = await response.json()
      throw new Error(error.detail || 'Erreur lors du changement de rôle')
    }
    
    return response.json()
  },
  
  // ========== SERVICES (TABLE services) ==========
  getServices: async () => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/services`, {
      method: 'GET',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      }
    })
    
    if (!response.ok) {
      throw new Error('Erreur lors du chargement des services')
    }
    
    return response.json()
  },
  
  getServiceById: async (serviceId) => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/services/${serviceId}`, {
      method: 'GET',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      }
    })
    
    if (!response.ok) {
      throw new Error('Service non trouvé')
    }
    
    return response.json()
  },
  
  createService: async (serviceData) => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/services`, {
      method: 'POST',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify(serviceData)
    })
    
    if (!response.ok) {
      const error = await response.json()
      throw new Error(error.detail || 'Erreur lors de la création du service')
    }
    
    return response.json()
  },
  
  updateService: async (serviceId, serviceData) => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/services/${serviceId}`, {
      method: 'PUT',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify(serviceData)
    })
    
    if (!response.ok) {
      const error = await response.json()
      throw new Error(error.detail || 'Erreur lors de la modification du service')
    }
    
    return response.json()
  },
  
  deleteService: async (serviceId) => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/services/${serviceId}`, {
      method: 'DELETE',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      }
    })
    
    if (!response.ok) {
      const error = await response.json()
      throw new Error(error.detail || 'Erreur lors de la suppression du service')
    }
    
    return response.json()
  },
  
  // ========== ANALYTICS ==========
  getDashboardStats: async () => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/analytics/dashboard`, {
      method: 'GET',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      }
    })
    
    if (!response.ok) {
      throw new Error('Erreur lors du chargement des statistiques')
    }
    
    return response.json()
  },
  
  getDailyUsage: async (days = 30) => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/analytics/daily-usage?days=${days}`, {
      method: 'GET',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      }
    })
    
    if (!response.ok) {
      throw new Error('Erreur lors du chargement de l\'utilisation quotidienne')
    }
    
    return response.json()
  },
  
  getBlockagePoints: async () => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/analytics/blockage-points`, {
      method: 'GET',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      }
    })
    
    if (!response.ok) {
      throw new Error('Erreur lors du chargement des points de blocage')
    }
    
    return response.json()
  },
  
  getUserActivity: async (period = 'month') => {
    const token = localStorage.getItem('access_token')
    const response = await fetch(`${API_BASE_URL}/api/admin/analytics/user-activity?period=${period}`, {
      method: 'GET',
      headers: { 
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      }
    })
    
    if (!response.ok) {
      throw new Error('Erreur lors du chargement de l\'activité des utilisateurs')
    }
    
    return response.json()
  }
}

export default adminAPI