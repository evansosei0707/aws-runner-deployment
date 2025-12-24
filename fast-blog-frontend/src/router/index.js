import { createRouter, createWebHistory } from 'vue-router'
import { authAPI } from '../api/index'

import Home from '../pages/Home.vue'
import BlogList from '../pages/BlogList.vue'
import BlogDetail from '../pages/BlogDetail.vue'
import CreateBlog from '../pages/CreateBlog.vue'
import EditBlog from '../pages/EditBlog.vue'
import Login from '../pages/Login.vue'
import Signup from '../pages/Signup.vue'

const routes = [
  { path: '/', name: 'Home', component: Home },
  { path: '/blogs', name: 'BlogList', component: BlogList },
  { path: '/blogs/:id', name: 'BlogDetail', component: BlogDetail },
  {
    path: '/blogs/new',
    name: 'CreateBlog',
    component: CreateBlog,
    meta: { requiresAuth: true }
  },
  {
    path: '/blogs/:id/edit',
    name: 'EditBlog',
    component: EditBlog,
    meta: { requiresAuth: true }
  },
  { path: '/login', name: 'Login', component: Login },
  { path: '/signup', name: 'Signup', component: Signup }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to, from, next) => {
  if (to.meta.requiresAuth && !authAPI.isAuthenticated()) {
    next({ name: 'Login', query: { redirect: to.fullPath } })
  } else {
    next()
  }
})

export default router
