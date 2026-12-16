import axios from 'axios'
import { ElMessage } from 'element-plus'

// 统一加 /api 前缀，走 Vite 代理到后端 8080
const request = axios.create({
  baseURL: '/api',
  timeout: 10000
})

request.interceptors.response.use(
  res => {
    const data = res.data
    if (data.code === 200) {
      return data.data
    }
    ElMessage.error(data.message || '请求失败')
    return Promise.reject(data)
  },
  err => {
    ElMessage.error('网络异常：' + err.message)
    return Promise.reject(err)
  }
)

export default request
