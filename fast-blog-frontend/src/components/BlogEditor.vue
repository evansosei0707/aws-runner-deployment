<template>
  <form @submit.prevent="submitForm" class="form-container">
    <div class="form-group">
      <label for="title">Title</label>
      <input v-model="form.title" type="text" id="title" required />
    </div>
    <div class="form-group">
      <label for="content">Content</label>
      <textarea v-model="form.content" id="content" rows="10" required></textarea>
    </div>
    <button type="submit" class="btn-submit">{{ submitLabel }}</button>
    <button type="button" @click="$emit('cancel')" class="btn-cancel">Cancel</button>
  </form>
</template>

<script setup>
import { reactive } from 'vue'

const props = defineProps({
  initialData: {
    type: Object,
    default: () => ({ title: '', content: '' })
  },
  submitLabel: {
    type: String,
    default: 'Submit'
  }
})

const emit = defineEmits(['submit', 'cancel'])

const form = reactive({
  title: props.initialData?.title || '',
  content: props.initialData?.content || ''
})

const submitForm = () => {
  emit('submit', { ...form })
}
</script>

<style scoped>
.form-container {
  background: white;
  padding: 2rem;
  border-radius: 8px;
  max-width: 800px;
  margin: 0 auto;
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

input,
textarea {
  width: 100%;
  padding: 0.75rem;
  border: 1px solid #ddd;
  border-radius: 4px;
  font-family: inherit;
  font-size: 1rem;
}

input:focus,
textarea:focus {
  outline: none;
  border-color: #0066cc;
  box-shadow: 0 0 0 2px rgba(0, 102, 204, 0.1);
}

.btn-submit,
.btn-cancel {
  padding: 0.75rem 1.5rem;
  margin-right: 1rem;
  border: none;
  border-radius: 4px;
  font-size: 1rem;
  cursor: pointer;
  transition: background-color 0.3s;
}

.btn-submit {
  background-color: #0066cc;
  color: white;
}

.btn-submit:hover {
  background-color: #0052a3;
}

.btn-cancel {
  background-color: #ddd;
  color: #333;
}

.btn-cancel:hover {
  background-color: #bbb;
}
</style>
