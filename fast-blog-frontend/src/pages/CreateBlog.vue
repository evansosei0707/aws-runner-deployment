<template>
  <div class="page-container">
    <h1>Create New Blog Post</h1>
    <BlogEditor @submit="handleSubmit" @cancel="goBack" submit-label="Publish" />
  </div>
</template>

<script setup>
import { useRouter } from 'vue-router'
import { blogAPI } from '../api/index'
import BlogEditor from '../components/BlogEditor.vue'

const router = useRouter()

const handleSubmit = async (formData) => {
  try {
    await blogAPI.createBlog(formData)
    router.push({ name: 'BlogList' })
  } catch (err) {
    alert('Failed to create blog: ' + (err.response?.data?.detail || err.message))
    console.error(err)
  }
}

const goBack = () => {
  router.back()
}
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
</style>
