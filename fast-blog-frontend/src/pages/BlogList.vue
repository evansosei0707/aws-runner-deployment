<template>
  <div class="page-container">
    <h1>Blog Posts</h1>
    <div v-if="loading" class="loading">Loading blogs...</div>
    <div v-else-if="error" class="error">{{ error }}</div>
    <div v-else-if="blogs.length === 0" class="no-blogs">
      <p>No blogs yet. Be the first to write one!</p>
      <router-link v-if="isAuthenticated" to="/blogs/new" class="btn">Create Blog</router-link>
    </div>
    <div v-else>
      <BlogCard v-for="blog in blogs" :key="blog.id" :blog="blog" />
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { blogAPI } from '../api/index'
import { useAuth } from '../composables/useAuth'
import BlogCard from '../components/BlogCard.vue'

const blogs = ref([])
const loading = ref(true)
const error = ref(null)
const { isAuthenticated } = useAuth()

onMounted(async () => {
  try {
    const response = await blogAPI.getBlogs()
    blogs.value = response.data
  } catch (err) {
    error.value = 'Failed to load blogs'
    console.error(err)
  } finally {
    loading.value = false
  }
})
</script>

<style scoped>
.page-container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 2rem;
}

h1 {
  margin-bottom: 2rem;
  color: #333;
}

.loading,
.error,
.no-blogs {
  text-align: center;
  padding: 2rem;
  background: white;
  border-radius: 8px;
}

.error {
  color: #d32f2f;
  background-color: #ffebee;
}

.no-blogs p {
  color: #666;
  margin-bottom: 1.5rem;
}

.btn {
  display: inline-block;
  padding: 0.75rem 1.5rem;
  background-color: #0066cc;
  color: white;
  text-decoration: none;
  border-radius: 4px;
  transition: background-color 0.3s;
}

.btn:hover {
  background-color: #0052a3;
}
</style>
