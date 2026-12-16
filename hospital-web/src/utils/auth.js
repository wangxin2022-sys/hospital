// 当前登录用户（存于 sessionStorage）
export const currentUser = () => {
  try { return JSON.parse(sessionStorage.getItem('userInfo') || 'null') } catch { return null }
}

export const currentRole = () => currentUser()?.role || ''

// 医生档案：根据 user.id 关联 doctor 表拿到医生 id（用于只查自己的数据）
export const doctorIdOf = async (doctorApi) => {
  const user = currentUser()
  if (!user?.id) return null
  const data = await doctorApi.list({ current: 1, size: 200 })
  const doc = data.records.find(d => d.userId === user.id)
  return doc?.id || null
}
