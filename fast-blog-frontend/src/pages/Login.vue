<template>
  <div class="page-container">
    <div class="login-form-wrapper">
      <h1>Login</h1>
      <form @submit.prevent="handleLogin">
        <div v-if="error" class="error">{{ error }}</div>
        <div class="form-group">
          <label for="username">Email</label>
          <input v-model="credentials.username" type="email" id="username" required />
        </div>
        <div class="form-group">
          <label for="password">Password</label>
          <input v-model="credentials.password" type="password" id="password" required />
        </div>
        <button type="submit" :disabled="loading" class="btn-submit">
          {{ loading ? 'Logging in...' : 'Login' }}
        </button>
      </form>
      <p class="signup-link">
        Don't have an account? <router-link to="/signup">Sign up here</router-link>
      </p>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuth } from '../composables/useAuth'

const router = useRouter()
const route = useRoute()
const { login } = useAuth()
const loading = ref(false)
const error = ref(null)
const credentials = reactive({
  username: '',
  password: ''
})

const handleLogin = async () => {
  error.value = null
  loading.value = true
  try {
    await login(credentials.username, credentials.password)
    const redirectPath = route.query.redirect || '/'
    router.push(redirectPath)
  } catch (err) {
    error.value = err.response?.data?.detail || 'Login failed. Please check your credentials.'
    console.error(err)
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.page-container {
  padding: 2rem;
}

.login-form-wrapper {
  max-width: 400px;
  margin: 2rem auto;
  background: white;
  padding: 2rem;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

h1 {
  text-align: center;
  margin-bottom: 2rem;
  color: #333;
}

form {
  display: flex;
  flex-direction: column;
}

.form-group {
  margin-bottom: 1.5rem;
}

label {
  display: block;
  margin-bottom: 0.5rem;
  font-weight: 500;
  color: #333;
}

input {
  width: 100%;
  padding: 0.75rem;
  border: 1px solid #ddd;
  border-radius: 4px;
  font-size: 1rem;
}

input:focus {
  outline: none;
  border-color: #0066cc;
  box-shadow: 0 0 0 2px rgba(0, 102, 204, 0.1);
}

.error {
  color: #d32f2f;
  background-color: #ffebee;
  padding: 0.75rem;
  border-radius: 4px;
  margin-bottom: 1.5rem;
}

.btn-submit {
  padding: 0.75rem;
  background-color: #0066cc;
  color: white;
  border: none;
  border-radius: 4px;
  font-size: 1rem;
  cursor: pointer;
  transition: background-color 0.3s;
}

.btn-submit:hover:not(:disabled) {
  background-color: #0052a3;
}

.btn-submit:disabled {
  background-color: #ccc;
  cursor: not-allowed;
}

.signup-link {
  text-align: center;
  margin-top: 1.5rem;
  color: #666;
}

.signup-link a {
  color: #0066cc;
  text-decoration: none;
}

.signup-link a:hover {
  text-decoration: underline;
}
</style>
