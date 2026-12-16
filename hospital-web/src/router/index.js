import { createRouter, createWebHistory } from 'vue-router'
import Layout from '../layout/index.vue'

// roles: 允许访问的角色；ADMIN 管理员 / DOCTOR 医生 / STUDENT 学生
const routes = [
  {
    path: '/login',
    component: () => import('../views/Login.vue'),
    meta: { title: '登录' }
  },
  {
    path: '/',
    component: Layout,
    redirect: '/dashboard',
    children: [
      { path: 'dashboard', component: () => import('../views/Dashboard.vue'), meta: { title: '首页', icon: 'House', roles: ['ADMIN', 'DOCTOR', 'STUDENT'] } },

      // ---- 管理员：系统管理模块 ----
      { path: 'doctor',  component: () => import('../views/Doctor.vue'),  meta: { title: '医生管理', icon: 'UserFilled', roles: ['ADMIN'] } },
      { path: 'dept',    component: () => import('../views/Dept.vue'),    meta: { title: '科室管理', icon: 'OfficeBuilding', roles: ['ADMIN'] } },
      { path: 'user',    component: () => import('../views/User.vue'),    meta: { title: '用户管理', icon: 'User', roles: ['ADMIN'] } },

      // ---- 管理员 / 医生 / 学生：业务模块 ----
      { path: 'appointment', component: () => import('../views/Appointment.vue'), meta: { title: '预约挂号', icon: 'Calendar', roles: ['ADMIN', 'DOCTOR', 'STUDENT'] } },
      { path: 'record',      component: () => import('../views/Record.vue'),      meta: { title: '就诊记录', icon: 'Document', roles: ['ADMIN', 'DOCTOR', 'STUDENT'] } },
      { path: 'medicine',    component: () => import('../views/Medicine.vue'),    meta: { title: '药品管理', icon: 'Box', roles: ['ADMIN', 'DOCTOR'] } },
      { path: 'notice',      component: () => import('../views/Notice.vue'),      meta: { title: '公告管理', icon: 'Bell', roles: ['ADMIN', 'DOCTOR', 'STUDENT'] } }
    ]
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

const roleOf = () => {
  try { return JSON.parse(sessionStorage.getItem('userInfo') || 'null')?.role } catch { return null }
}

// 登录守卫 + 角色权限校验
router.beforeEach((to, from, next) => {
  const userInfo = sessionStorage.getItem('userInfo')
  if (to.path !== '/login' && !userInfo) {
    next('/login')
  } else if (to.path === '/login' && userInfo) {
    next('/')
  } else if (to.meta.roles && !to.meta.roles.includes(roleOf())) {
    next('/dashboard')   // 越权访问回到首页
  } else {
    next()
  }
})

export default router
