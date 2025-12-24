<template>
  <nav class="navbar">
    <div class="navbar-container">
      <router-link to="/" class="navbar-brand">🚀 Fast Blog</router-link>
      <ul class="nav-menu">
        <li><router-link to="/">Home</router-link></li>
        <li><router-link to="/blogs">Blogs</router-link></li>
        <li v-if="isAuthenticated">
          <router-link to="/blogs/new">Create</router-link>
        </li>
        <li v-if="isAuthenticated">
          <button @click="handleLogout" class="logout-btn">Logout</button>
        </li>
        <li v-if="!isAuthenticated"><router-link to="/login">Login</router-link></li>
        <li v-if="!isAuthenticated"><router-link to="/signup">Signup</router-link></li>
      </ul>
    </div>
  </nav>
</template>

<script setup>
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { useAuth } from '../composables/useAuth'

const router = useRouter()
const { isAuthenticated, logout } = useAuth()

const handleLogout = () => {
  logout()
  router.push({ name: 'Login' })
}
</script>

<style scoped>
.navbar {
  background-color: #333;
  padding: 1rem 0;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
}

.navbar-container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 2rem;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.navbar-brand {
  font-size: 1.5rem;
  font-weight: bold;
  color: white;
  text-decoration: none;
}

.nav-menu {
  list-style: none;
  display: flex;
  gap: 2rem;
  align-items: center;
}

.nav-menu a {
  color: #ccc;
  text-decoration: none;
  transition: color 0.3s;
}

.nav-menu a:hover {
  color: white;
}

.logout-btn {
  background: none;
  border: none;
  color: #ccc;
  cursor: pointer;
  font-size: 1rem;
  transition: color 0.3s;
}

.logout-btn:hover {
  color: white;
}
</style>
