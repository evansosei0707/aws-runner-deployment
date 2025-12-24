import { ref, computed } from 'vue'
import { authAPI } from '../api/index'

export function useAuth() {
  const isAuthenticated = computed(() => authAPI.isAuthenticated())

  const login = async (username, password) => {
    const response = await authAPI.login(username, password)
    authAPI.setToken(response.data.access_token)
    return response.data
  }

  const signup = async (data) => {
    return await authAPI.signup(data)
  }

  const logout = () => {
    authAPI.clearToken()
  }

  return {
    isAuthenticated,
    login,
    signup,
    logout
  }
}
