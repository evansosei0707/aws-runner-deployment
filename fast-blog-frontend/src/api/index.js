import apiClient from './client'

const AUTH_TOKEN_KEY = import.meta.env.VITE_AUTH_TOKEN_KEY || 'auth_token'

export const blogAPI = {
  getBlogs() {
    return apiClient.get('/blogs')
  },
  getBlogDetail(id) {
    return apiClient.get(`/blogs/${id}`)
  },
  createBlog(data) {
    return apiClient.post('/blogs', data)
  },
  updateBlog(id, data) {
    return apiClient.put(`/blogs/${id}`, data)
  },
  deleteBlog(id) {
    return apiClient.delete(`/blogs/${id}`)
  }
}

export const authAPI = {
  login(username, password) {
    const formData = new FormData()
    formData.append('username', username)
    formData.append('password', password)
    return apiClient.post('/token', formData)
  },
  signup(data) {
    return apiClient.post('/users', data)
  },
  setToken(token) {
    localStorage.setItem(AUTH_TOKEN_KEY, token)
  },
  getToken() {
    return localStorage.getItem(AUTH_TOKEN_KEY)
  },
  clearToken() {
    localStorage.removeItem(AUTH_TOKEN_KEY)
  },
  isAuthenticated() {
    return !!localStorage.getItem(AUTH_TOKEN_KEY)
  }
}
