<template>
  <div>
    <el-card>
      <template #header>
        <div class="header">
          <div>
            <span class="page-title">{{ pageTitle }}</span>
            <span class="page-desc">{{ pageDesc }}</span>
          </div>
          <el-button v-if="role !== 'DOCTOR'" type="primary" @click="openAdd">
            {{ role === 'STUDENT' ? '我要预约' : '新增预约' }}
          </el-button>
        </div>
      </template>

      <el-table :data="list" v-loading="loading" border>
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column label="学生" width="110">
          <template #default="{ row }">{{ userName(row.userId) }}</template>
        </el-table-column>
        <el-table-column label="医生" width="110">
          <template #default="{ row }">{{ doctorName(row.doctorId) }}</template>
        </el-table-column>
        <el-table-column prop="visitDate" label="就诊日期" width="115" />
        <el-table-column prop="period" label="时段" width="75" />
        <el-table-column prop="symptoms" label="症状描述" show-overflow-tooltip />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="statusType(row.status)">{{ statusText(row.status) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" :width="role === 'ADMIN' ? 200 : 100" fixed="right">
          <template #default="{ row }">
            <!-- 医生：接诊（完成） -->
            <template v-if="role === 'DOCTOR'">
              <el-button v-if="row.status === 'PENDING'" link type="primary" size="small" @click="doFinish(row)">完成接诊</el-button>
              <span v-else class="no-op">—</span>
            </template>
            <!-- 学生：只能取消自己的待接诊预约 -->
            <template v-else-if="role === 'STUDENT'">
              <el-button v-if="row.status === 'PENDING'" link type="warning" size="small" @click="doCancel(row)">取消预约</el-button>
              <span v-else class="no-op">—</span>
            </template>
            <!-- 管理员：全部操作 -->
            <template v-else>
              <el-button v-if="row.status === 'PENDING'" link type="success" size="small" @click="doFinish(row)">完成</el-button>
              <el-button v-if="row.status === 'PENDING'" link type="warning" size="small" @click="doCancel(row)">取消</el-button>
              <el-button link type="danger" size="small" @click="doDelete(row)">删除</el-button>
            </template>
          </template>
        </el-table-column>
      </el-table>

      <div class="pagination">
        <el-pagination v-model:current-page="current" v-model:page-size="size"
          :page-sizes="[10,20,50]" layout="total, sizes, prev, pager, next"
          :total="total" @size-change="load" @current-change="load" />
      </div>
    </el-card>

    <!-- 新增预约弹窗 -->
    <el-dialog v-model="dialogVisible" :title="role === 'STUDENT' ? '我要预约' : '新增预约'" width="500px">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="90px">
        <el-form-item v-if="role !== 'STUDENT'" label="学生" prop="userId">
          <el-select v-model="form.userId" filterable placeholder="请选择学生" style="width:100%">
            <el-option v-for="u in students" :key="u.id" :label="`${u.realName} (${u.username})`" :value="u.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="医生" prop="doctorId">
          <el-select v-model="form.doctorId" filterable placeholder="请选择医生" style="width:100%">
            <el-option v-for="d in doctors" :key="d.id" :label="`${d.realName} - ${d.title}（${deptName(d.deptId)}）`" :value="d.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="就诊日期" prop="visitDate">
          <el-date-picker v-model="form.visitDate" type="date" value-format="YYYY-MM-DD"
            :disabled-date="disabledDate" placeholder="选择日期" style="width:100%" />
        </el-form-item>
        <el-form-item label="时段" prop="period">
          <el-select v-model="form.period" style="width:100%">
            <el-option label="上午" value="上午" />
            <el-option label="下午" value="下午" />
          </el-select>
        </el-form-item>
        <el-form-item label="症状描述">
          <el-input v-model="form.symptoms" type="textarea" :rows="3" placeholder="请简要描述您的症状" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="saving" @click="handleSave">提交预约</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { appointmentApi, userApi, doctorApi, deptApi } from '../api'
import { currentUser, currentRole } from '../utils/auth'

const user = currentUser()
const role = currentRole()

const pageTitle = computed(() => ({ ADMIN: '预约挂号', DOCTOR: '接诊管理', STUDENT: '我的预约' }[role] || '预约挂号'))
const pageDesc = computed(() => ({
  ADMIN: '  ·  全部预约记录',
  DOCTOR: '  ·  仅显示分配给您的预约',
  STUDENT: '  ·  仅显示您本人的预约'
}[role] || ''))

const list = ref([]), total = ref(0), current = ref(1), size = ref(10)
const loading = ref(false), dialogVisible = ref(false), saving = ref(false)
const students = ref([]), doctors = ref([]), depts = ref([])
const formRef = ref()
const form = reactive({ userId: null, doctorId: null, visitDate: '', period: '上午', symptoms: '' })
const rules = {
  userId: [{ required: true, message: '请选择学生', trigger: 'change' }],
  doctorId: [{ required: true, message: '请选择医生', trigger: 'change' }],
  visitDate: [{ required: true, message: '请选择日期', trigger: 'change' }]
}
const disabledDate = (d) => d.getTime() < Date.now() - 86400000

const load = async () => {
  loading.value = true
  try {
    // 按角色过滤：医生看自己的、学生看自己的、管理员看全部
    const params = { current: current.value, size: size.value }
    if (role === 'DOCTOR' && doctorId.value) params.doctorId = doctorId.value
    if (role === 'STUDENT') params.userId = user?.id
    const data = await appointmentApi.list(params)
    list.value = data.records; total.value = data.total
  } finally { loading.value = false }
}

const doctorId = ref(null)
const loadRefs = async () => {
  const [u, d, dep] = await Promise.all([
    userApi.list({ current: 1, size: 300 }),
    doctorApi.list({ current: 1, size: 200 }),
    deptApi.list({ current: 1, size: 100 })
  ])
  students.value = u.records.filter(x => x.role === 'STUDENT')
  doctors.value = d.records
  depts.value = dep.records
  if (role === 'DOCTOR') {
    doctorId.value = d.records.find(x => x.userId === user?.id)?.id || null
  }
}

const userName = (id) => students.value.find(x => x.id === id)?.realName || '-'
const doctorName = (id) => doctors.value.find(x => x.id === id)?.realName || '-'
const deptName = (id) => depts.value.find(x => x.id === id)?.deptName || ''
const statusText = (s) => ({ PENDING: '待接诊', FINISHED: '已完成', CANCELLED: '已取消' }[s] || s)
const statusType = (s) => ({ PENDING: 'warning', FINISHED: 'success', CANCELLED: 'info' }[s] || '')

const openAdd = () => {
  Object.assign(form, { userId: role === 'STUDENT' ? user?.id : null, doctorId: null, visitDate: '', period: '上午', symptoms: '' })
  dialogVisible.value = true
}
const handleSave = () => {
  formRef.value.validate(async valid => {
    if (!valid) return
    saving.value = true
    try {
      await appointmentApi.save(form)
      ElMessage.success('预约成功'); dialogVisible.value = false; load()
    } finally { saving.value = false }
  })
}
const doFinish = async (row) => { await appointmentApi.finish(row.id); ElMessage.success('已接诊'); load() }
const doCancel = async (row) => {
  await ElMessageBox.confirm('确定取消该预约吗？', '提示', { type: 'warning' })
  await appointmentApi.cancel(row.id); ElMessage.success('已取消'); load()
}
const doDelete = (row) => {
  ElMessageBox.confirm('确定删除该预约吗？', '提示', { type: 'warning' })
    .then(async () => { await appointmentApi.delete(row.id); ElMessage.success('删除成功'); load() }).catch(() => {})
}
onMounted(() => { loadRefs().then(load) })
</script>

<style scoped>
.header { display:flex; align-items:center; justify-content:space-between; }
.page-title { font-weight: 600; }
.page-desc { color: #909399; font-size: 12px; }
.pagination { display:flex; justify-content:flex-end; margin-top:16px; }
.no-op { color: #c0c4cc; }
</style>
