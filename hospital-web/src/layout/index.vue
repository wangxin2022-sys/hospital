<template>
  <el-container class="layout">
    <!-- 蓝色侧边栏 -->
    <el-aside width="220px" class="aside">
      <div class="logo">
        <div class="logo-icon"><span class="logo-mark">医</span></div>
        <div>
          <div class="logo-title">校医院管理系统</div>
          <div class="logo-sub">CAMPUS HOSPITAL</div>
        </div>
      </div>

      <div class="menu-caption">{{ roleLabel }}工作台</div>
      <el-menu
        :default-active="route.path"
        router
        background-color="#1d4ed8"
        text-color="#c7d7fe"
        active-text-color="#ffffff"
        class="side-menu"
      >
        <el-menu-item v-for="m in menus" :key="m.path" :index="'/' + m.path">
          <el-icon><component :is="m.meta.icon" /></el-icon>
          <span>{{ m.meta.title }}</span>
        </el-menu-item>
      </el-menu>

      <div class="aside-bottom">
        <div class="version">校医院管理系统 v2.0</div>
      </div>
    </el-aside>

    <el-container>
      <!-- 白色顶栏 -->
      <el-header class="header">
        <div class="breadcrumb">
          <span class="crumb-home">首页</span>
          <el-icon><ArrowRight /></el-icon>
          <span class="crumb-current">{{ route.meta.title || '首页' }}</span>
        </div>
        <div class="header-right">
          <div class="date-text">{{ today }}</div>
          <span class="divider"></span>
          <div class="user-box">
            <div class="avatar"><el-icon><UserFilled /></el-icon></div>
            <div class="user-meta">
              <span class="user-name">{{ user?.realName || '用户' }}</span>
              <el-tag :type="roleTagType" size="small" effect="light">{{ roleText }}</el-tag>
            </div>
            <el-button link type="danger" size="small" @click="logout">退出登录</el-button>
          </div>
        </div>
      </el-header>

      <!-- 白色工作区 -->
      <el-main class="main">
        <router-view />
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup>
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'

const route = useRoute()
const router = useRouter()
const allMenus = router.options.routes.find(r => r.path === '/').children

const user = computed(() => {
  try { return JSON.parse(sessionStorage.getItem('userInfo') || 'null') } catch { return null }
})
const role = computed(() => user.value?.role || '')

// 按角色过滤可见菜单
const menus = computed(() => allMenus.filter(m => {
  const roles = m.meta?.roles
  return !roles || roles.includes(role.value)
}))

const roleText = computed(() => ({ ADMIN: '管理员', DOCTOR: '医生', STUDENT: '学生' }[role.value] || ''))
const roleLabel = computed(() => ({ ADMIN: '管理', DOCTOR: '医生', STUDENT: '学生' }[role.value] || '') + '工作台')
const roleTagType = computed(() => ({ ADMIN: 'danger', DOCTOR: 'success', STUDENT: 'primary' }[role.value] || 'info'))
const today = new Date().toLocaleDateString('zh-CN', { year: 'numeric', month: 'long', day: 'numeric', weekday: 'long' })

const logout = () => {
  sessionStorage.removeItem('userInfo')
  router.push('/login')
}
</script>

<style scoped>
.layout { height: 100%; }

/* ---- 蓝色侧边栏 ---- */
.aside {
  background: #1d4ed8;
  display: flex;
  flex-direction: column;
}
.logo {
  height: 64px;
  display: flex;
  align-items: center;
  gap: 11px;
  padding: 0 18px;
  background: #1e3a8a;
  flex-shrink: 0;
}
.logo-icon {
  width: 34px; height: 34px; border-radius: 8px;
  background: rgba(255,255,255,.18);
  display: flex; align-items: center; justify-content: center;
  color: #fff; flex-shrink: 0;
}
.logo-mark { font-size: 20px; font-weight: 700; line-height: 1; }
.logo-title { color: #fff; font-size: 16px; font-weight: 600; white-space: nowrap; }
.logo-sub { color: #93c5fd; font-size: 9px; letter-spacing: 1.4px; margin-top: 2px; }

.menu-caption {
  font-size: 11px; color: #93c5fd;
  padding: 18px 20px 8px;
  letter-spacing: 1px;
}
.side-menu { border-right: none !important; flex: 1; }
.side-menu :deep(.el-menu-item) { height: 46px; margin: 2px 8px; border-radius: 6px; }
.side-menu :deep(.el-menu-item:hover) { background-color: rgba(255,255,255,.12) !important; }
.side-menu :deep(.el-menu-item.is-active) {
  background-color: rgba(255,255,255,.2) !important;
  font-weight: 600;
}

.aside-bottom { padding: 14px 20px 18px; border-top: 1px solid rgba(255,255,255,.12); }
.version { font-size: 10px; color: #93c5fd; text-align: center; }

/* ---- 白色顶栏 ---- */
.header {
  height: 62px;
  display: flex; align-items: center; justify-content: space-between;
  background: #fff;
  border-bottom: 1px solid #e8ecf2;
}
.breadcrumb { display: flex; align-items: center; gap: 8px; font-size: 14px; }
.crumb-home { color: #909399; }
.crumb-current { color: #1f2937; font-weight: 600; }
.breadcrumb .el-icon { color: #c0c4cc; font-size: 12px; }
.header-right { display: flex; align-items: center; gap: 16px; }
.date-text { font-size: 12px; color: #606266; }
.divider { width: 1px; height: 24px; background: #e8ecf2; }
.user-box { display: flex; align-items: center; gap: 10px; }
.avatar {
  width: 32px; height: 32px; border-radius: 50%;
  background: #dbeafe; color: #1d4ed8;
  display: flex; align-items: center; justify-content: center;
}
.user-meta { display: flex; align-items: center; gap: 8px; }
.user-name { font-size: 13px; color: #303133; font-weight: 600; }

/* ---- 白色工作区 ---- */
.main { background: #f5f7fa; padding: 20px; }
</style>
