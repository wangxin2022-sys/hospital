<template>
  <div class="login-page">
    <div class="login-card">
      <div class="login-left">
        <div class="brand">
          <div class="brand-icon"><span class="brand-mark">医</span></div>
          <h1>校医院管理系统</h1>
          <p>CAMPUS HOSPITAL MANAGEMENT SYSTEM</p>
        </div>
        <div class="features">
          <div class="feature"><el-icon><CircleCheck /></el-icon> 预约挂号，便捷就诊</div>
          <div class="feature"><el-icon><CircleCheck /></el-icon> 电子病历，处方管理</div>
          <div class="feature"><el-icon><CircleCheck /></el-icon> 药品库存，实时掌握</div>
        </div>
        <div class="left-footer">让校园医疗更简单、更高效</div>
      </div>

      <div class="login-right">
        <div class="right-head">
          <h2>欢迎登录</h2>
          <p>请输入您的账号和密码</p>
        </div>
        <el-form ref="formRef" :model="form" :rules="rules" label-width="0" size="large">
          <el-form-item prop="username">
            <el-input v-model="form.username" placeholder="请输入账号" prefix-icon="User" />
          </el-form-item>
          <el-form-item prop="password">
            <el-input v-model="form.password" type="password" placeholder="请输入密码"
                      prefix-icon="Lock" show-password @keyup.enter="onLogin" />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" class="login-btn" :loading="loading" @click="onLogin">登 录</el-button>
          </el-form-item>
        </el-form>

        <div class="demo-title">演示账号（点击快速填入，密码均为 123456）</div>
        <div class="demo-list">
          <div class="demo-item" @click="fill('admin')">
            <el-icon><Setting /></el-icon><span>管理员</span><b>admin</b>
          </div>
          <div class="demo-item" @click="fill('d001')">
            <el-icon><UserFilled /></el-icon><span>医生</span><b>d001</b>
          </div>
          <div class="demo-item" @click="fill('20240001')">
            <el-icon><User /></el-icon><span>学生</span><b>20240001</b>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { login } from '../api'

const router = useRouter()
const formRef = ref()
const loading = ref(false)
const form = reactive({ username: 'admin', password: '123456' })
const rules = {
  username: [{ required: true, message: '请输入账号', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }]
}
const fill = (u) => { form.username = u; form.password = '123456' }

const onLogin = () => {
  formRef.value.validate(async (valid) => {
    if (!valid) return
    loading.value = true
    try {
      const data = await login(form.username, form.password)
      sessionStorage.setItem('userInfo', JSON.stringify(data.userInfo))
      ElMessage.success('登录成功')
      router.push('/')
    } finally {
      loading.value = false
    }
  })
}
</script>

<style scoped>
.login-page {
  height: 100%;
  display: flex; align-items: center; justify-content: center;
  background: linear-gradient(135deg, #1e3a8a 0%, #1d4ed8 55%, #2563eb 100%);
  padding: 30px;
}
.login-card {
  width: 860px;
  min-height: 500px;
  display: flex;
  background: #fff;
  border-radius: 14px;
  overflow: hidden;
  box-shadow: 0 24px 60px rgba(0, 0, 0, .22);
}

/* 左侧品牌区 */
.login-left {
  width: 42%;
  padding: 48px 38px;
  color: #fff;
  background: linear-gradient(160deg, #1e40af, #1d4ed8);
  display: flex;
  flex-direction: column;
}
.brand-icon {
  width: 56px; height: 56px; border-radius: 14px;
  background: rgba(255,255,255,.16);
  display: flex; align-items: center; justify-content: center;
  margin-bottom: 22px;
}
.brand-mark { font-size: 30px; font-weight: 700; color: #fff; }
.brand h1 { font-size: 26px; margin: 0 0 8px; letter-spacing: 1px; }
.brand p { font-size: 10px; letter-spacing: 2px; color: #93c5fd; margin: 0; }
.features { margin-top: 46px; display: flex; flex-direction: column; gap: 18px; }
.feature { display: flex; align-items: center; gap: 10px; font-size: 14px; color: #dbeafe; }
.feature .el-icon { color: #93c5fd; font-size: 17px; }
.left-footer { margin-top: auto; font-size: 11px; color: #93c5fd; }

/* 右侧表单区 */
.login-right { flex: 1; padding: 48px 46px; display: flex; flex-direction: column; justify-content: center; }
.right-head { margin-bottom: 24px; }
.right-head h2 { font-size: 24px; color: #1f2937; margin: 0 0 6px; }
.right-head p { font-size: 13px; color: #909399; margin: 0; }
.login-btn { width: 100%; height: 44px; font-size: 15px; letter-spacing: 2px; }
.demo-title { font-size: 12px; color: #909399; text-align: center; margin: 18px 0 12px; }
.demo-list { display: flex; flex-direction: column; gap: 8px; }
.demo-item {
  display: flex; align-items: center; gap: 9px;
  padding: 9px 13px;
  border: 1px solid #e8ecf2;
  border-radius: 6px;
  font-size: 13px; color: #606266;
  cursor: pointer; transition: all .18s;
}
.demo-item:hover { border-color: #1d4ed8; background: #f0f5ff; }
.demo-item .el-icon { color: #1d4ed8; }
.demo-item b { margin-left: auto; color: #1d4ed8; font-weight: 500; font-family: monospace; }

@media (max-width: 900px) {
  .login-left { display: none; }
  .login-card { width: 400px; }
}
</style>
