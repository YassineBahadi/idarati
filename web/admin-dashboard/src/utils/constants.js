export const API_BASE_URL = 'http://localhost:3000/api'

export const USER_ROLES = {
  ADMIN: 'Administrateur',
  MODERATOR: 'Modérateur',
  USER: 'Utilisateur'
}

export const SERVICE_STATUS = {
  ACTIVE: 'actif',
  INACTIVE: 'inactif',
  MAINTENANCE: 'maintenance'
}

export const PERMISSIONS = {
  CREATE_USER: 'create_user',
  EDIT_USER: 'edit_user',
  DELETE_USER: 'delete_user',
  MANAGE_ROLES: 'manage_roles',
  CREATE_SERVICE: 'create_service',
  EDIT_SERVICE: 'edit_service',
  DELETE_SERVICE: 'delete_service',
  VIEW_ANALYTICS: 'view_analytics'
}