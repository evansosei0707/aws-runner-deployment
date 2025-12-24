<template>
  <div class="page-container">
    <h1>Edit Blog Post</h1>
    <div v-if="loading" class="loading">Loading blog...</div>
    <div v-else-if="error" class="error">{{ error }}</div>
    <BlogEditor v-else :initial-data="blog" @submit="handleSubmit" @cancel="goBack" submit-label="Update" />
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { blogAPI } from '../api/index'
import BlogEditor from '../components/BlogEditor.vue'

const route = useRoute()
const router = useRouter()
const blog = ref({})
const loading = ref(true)
const error = ref(null)

const handleSubmit = async (formData) => {
  try {
    await blogAPI.updateBlog(route.params.id, formData)
    router.push({ name: 'BlogDetail', params: { id: route.params.id } })
  } catch (err) {
    alert('Failed to update blog: ' + (err.response?.data?.detail || err.message))
    console.error(err)
  }
}

const goBack = () => {
  router.back()
}

onMounted(async () => {
  try {
    const response = await blogAPI.getBlogDetail(route.params.id)
    blog.value = response.data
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
  max-width: 1200px;
  margin: 0 auto;
  padding: 2rem;
}

h1 {
  margin-bottom: 2rem;
  color: #333;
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
</style>
