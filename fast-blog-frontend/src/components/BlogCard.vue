<template>
  <div class="blog-card">
    <h3><router-link :to="`/blogs/${blog.id}`">{{ blog.title }}</router-link></h3>
    <p class="blog-meta">By {{ blog.owner?.email }} | {{ formatDate(blog.created_at) }}</p>
    <p class="blog-content">{{ blog.content.substring(0, 150) }}...</p>
    <router-link :to="`/blogs/${blog.id}`" class="read-more">Read More →</router-link>
  </div>
</template>

<script setup>
defineProps({
  blog: {
    type: Object,
    required: true
  }
})

const formatDate = (dateString) => {
  return new Date(dateString).toLocaleDateString()
}
</script>

<style scoped>
.blog-card {
  background: white;
  padding: 1.5rem;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  transition: transform 0.3s, box-shadow 0.3s;
  margin-bottom: 1.5rem;
}

.blog-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
}

.blog-card h3 {
  margin-bottom: 0.5rem;
}

.blog-card a {
  color: #0066cc;
  text-decoration: none;
}

.blog-card a:hover {
  text-decoration: underline;
}

.blog-meta {
  font-size: 0.9rem;
  color: #666;
  margin-bottom: 1rem;
}

.blog-content {
  color: #555;
  line-height: 1.6;
  margin-bottom: 1rem;
}

.read-more {
  color: #0066cc;
  font-weight: 500;
  text-decoration: none;
  transition: color 0.3s;
}

.read-more:hover {
  color: #0052a3;
}
</style>
