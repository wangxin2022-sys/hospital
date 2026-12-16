import request from '../utils/request'

// 登录
export const login = (username, password) =>
  request.post('/auth/login', null, { params: { username, password } })

// 看板
export const getStats = () => request.get('/dashboard/stats')

// 标准 CRUD 工厂：生成一个资源的 restful api
const crud = (path) => ({
  list: (params) => request.get(`/${path}/list`, { params }),
  get: (id) => request.get(`/${path}/${id}`),
  save: (data) => request.post(`/${path}`, data),
  update: (data) => request.put(`/${path}`, data),
  delete: (id) => request.delete(`/${path}/${id}`)
})

export const userApi = crud('user')
export const deptApi = crud('dept')
export const doctorApi = crud('doctor')
export const medicineApi = crud('medicine')
export const noticeApi = crud('notice')

// 预约（带自定义操作）
export const appointmentApi = {
  ...crud('appointment'),
  finish: (id) => request.put(`/appointment/finish/${id}`),
  cancel: (id) => request.put(`/appointment/cancel/${id}`)
}

// 就诊记录
export const recordApi = crud('medicalRecord')

// 处方
export const prescriptionApi = {
  byRecord: (recordId) => request.get(`/prescription/byRecord/${recordId}`),
  save: (data) => request.post('/prescription', data),
  delete: (id) => request.delete(`/prescription/${id}`)
}
