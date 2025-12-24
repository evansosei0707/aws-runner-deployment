<template>
  <div class="page-container">
    <div v-if="loading" class="loading">Loading blog...</div>
    <div v-else-if="error" class="error">{{ error }}</div>
    <div v-else class="blog-detail">
      <h1>{{ blog.title }}</h1>
      <p class="blog-meta">By {{ blog.owner?.email }} | {{ formatDate(blog.created_at) }}</p>
      <div v-if="isOwner" class="blog-actions">
        <router-link :to="`/blogs/${blog.id}/edit`" class="btn btn-edit">Edit</router-link>
        <button @click="deleteBlog" class="btn btn-delete">Delete</button>
      </div>
      <div class="blog-content">{{ blog.content }}</div>
      <router-link to="/blogs" class="back-link">← Back to Blogs</router-link>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { blogAPI, authAPI } from '../api/index'

const route = useRoute()
const router = useRouter()
const blog = ref({})
const loading = ref(true)
const error = ref(null)
const currentUser = ref(null)

const isOwner = computed(() => {
  return currentUser.value && blog.value.owner?.id === currentUser.value.id
})

const formatDate = (dateString) => {
  return new Date(dateString).toLocaleDateString()
}

const deleteBlog = async () => {
  if (confirm('Are you sure you want to delete this blog?')) {
    try {
      await blogAPI.deleteBlog(blog.value.id)
      router.push({ name: 'BlogList' })
    } catch (err) {
      error.value = 'Failed to delete blog'
      console.error(err)
    }
  }
}

onMounted(async () => {
  try {
    const response = await blogAPI.getBlogDetail(route.params.id)
    blog.value = response.data
    // Note: In a real app, fetch current user data from a separate endpoint
    // For now, we'll assume user data is available through the token
  } catch (err) {
    error.value = 'Failed to load blog'
    console.error(err)
  } finally {
    loading.value = false
  }
})
</script>

<style scoped>
.page-container {
  max-width: 1000px;
  margin: 0 auto;
  padding: 2rem;
}

.loading,
.error {
  text-align: center;
  padding: 2rem;
  background: white;
  border-radius: 8px;
}

.error {
  color: #d32f2f;
  background-color: #ffebee;
}

.blog-detail {
  background: white;
  padding: 2rem;
  border-radius: 8px;
}

.blog-detail h1 {
  margin-bottom: 0.5rem;
  color: #333;
}

.blog-meta {
  font-size: 0.9rem;
  color: #666;
  margin-bottom: 1.5rem;
}

.blog-actions {
  display: flex;
  gap: 1rem;
  margin-bottom: 2rem;
}

.btn {
  padding: 0.5rem 1rem;
  border: none;
  border-radius: 4px;
  text-decoration: none;
  cursor: pointer;
  font-size: 0.9rem;
  transition: background-color 0.3s;
}

.btn-edit {
  background-color: #0066cc;
  color: white;
}

.btn-edit:hover {
  background-color: #0052a3;
}

.btn-delete {
  background-color: #d32f2f;
  color: white;
}

.btn-delete:hover {
  background-color: #b71c1c;
}

.blog-content {
  font-size: 1.1rem;
  line-height: 1.8;
  color: #555;
  margin: 2rem 0;
  white-space: pre-wrap;
  word-break: break-word;
}

.back-link {
  color: #0066cc;
  text-decoration: none;
  display: inline-block;
  margin-top: 1.5rem;
}

.back-link:hover {
  text-decoration: underline;
}
</style>
