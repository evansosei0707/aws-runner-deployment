<template>
  <div class="page-container">
    <div class="home-content">
      <h1>Welcome to Fast Blog 🚀</h1>
      <p class="subtitle">A simple FastAPI + Vue.js blogging platform</p>
      <p class="description">
        Start reading amazing blog posts from our community, or share your own thoughts.
      </p>
      <div class="home-actions">
        <router-link to="/blogs" class="btn btn-primary">Explore Blogs</router-link>
        <router-link v-if="!isAuthenticated" to="/signup" class="btn btn-secondary">Get Started</router-link>
        <router-link v-if="isAuthenticated" to="/blogs/new" class="btn btn-secondary">Write a Blog</router-link>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useAuth } from '../composables/useAuth'

const { isAuthenticated } = useAuth()
</script>

<style scoped>
.page-container {
  padding: 2rem;
}

.home-content {
  max-width: 800px;
  margin: 4rem auto;
  text-align: center;
}

h1 {
  font-size: 3rem;
  margin-bottom: 1rem;
  color: #333;
}

.subtitle {
  font-size: 1.5rem;
  color: #666;
  margin-bottom: 1rem;
}

.description {
  font-size: 1.1rem;
  color: #777;
  margin-bottom: 2rem;
  line-height: 1.6;
}

.home-actions {
  display: flex;
  gap: 1rem;
  justify-content: center;
}

.btn {
  padding: 0.75rem 2rem;
  border-radius: 4px;
  text-decoration: none;
  font-weight: 500;
  transition: all 0.3s;
  display: inline-block;
}

.btn-primary {
  background-color: #0066cc;
  color: white;
}

.btn-primary:hover {
  background-color: #0052a3;
}

.btn-secondary {
  background-color: #f0f0f0;
  color: #333;
  border: 2px solid #0066cc;
}

.btn-secondary:hover {
  background-color: #e6f0ff;
}
</style>
