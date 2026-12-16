<template>
  <div>
    <el-card>
      <template #header>
        <div class="header">
          <div>
            <span class="page-title">{{ pageTitle }}</span>
            <span class="page-desc">{{ pageDesc }}</span>
          </div>
          <el-button v-if="role !== 'STUDENT'" type="primary" @click="openAdd">新增就诊记录</el-button>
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
        <el-table-column prop="diagnosis" label="诊断结果" show-overflow-tooltip />
        <el-table-column prop="advice" label="医嘱" show-overflow-tooltip />
        <el-table-column prop="visitTime" label="就诊时间" width="170" />
        <el-table-column label="操作" width="150" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openPrescription(row)">查看处方</el-button>
            <el-button v-if="role !== 'STUDENT'" link type="danger" size="small" @click="doDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <div class="pagination">
        <el-pagination v-model:current-page="current" v-model:page-size="size"
          :page-sizes="[10,20,50]" layout="total, sizes, prev, pager, next"
          :total="total" @size-change="load" @current-change="load" />
      </div>
    </el-card>

    <!-- 新增就诊记录（医生/管理员） -->
    <el-dialog v-model="dialogVisible" title="新增就诊记录" width="520px">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="90px">
        <el-form-item label="学生" prop="userId">
          <el-select v-model="form.userId" filterable style="width:100%">
            <el-option v-for="u in students" :key="u.id" :label="`${u.realName} (${u.username})`" :value="u.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="医生" prop="doctorId">
          <el-select v-model="form.doctorId" style="width:100%">
            <el-option v-for="d in doctors" :key="d.id" :label="`${d.realName} - ${d.title}`" :value="d.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="诊断结果">
          <el-input v-model="form.diagnosis" type="textarea" :rows="3" placeholder="请输入诊断结果" />
        </el-form-item>
        <el-form-item label="医嘱">
          <el-input v-model="form.advice" type="textarea" :rows="2" placeholder="请输入医嘱" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="saving" @click="handleSave">确定</el-button>
      </template>
    </el-dialog>

    <!-- 处方明细 -->
    <el-dialog v-model="presDialog" title="处方明细" width="700px">
      <el-table :data="presList" border size="small">
        <el-table-column prop="id" label="ID" width="60" />
        <el-table-column label="药品" width="160">
          <template #default="{ row }">{{ medName(row.medId) }}</template>
        </el-table-column>
        <el-table-column prop="quantity" label="数量" width="80" />
        <el-table-column prop="usageText" label="用法用量" />
        <el-table-column v-if="role !== 'STUDENT'" label="操作" width="80">
          <template #default="{ row }">
            <el-button link type="danger" size="small" @click="delPres(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <div v-if="role !== 'STUDENT'" class="add-pres">
        <el-select v-model="newPres.medId" placeholder="选择药品" filterable style="width:200px">
          <el-option v-for="m in medicines" :key="m.id" :label="m.medName" :value="m.id" />
        </el-select>
        <el-input-number v-model="newPres.quantity" :min="1" :max="99" style="width:120px;margin:0 8px" />
        <el-input v-model="newPres.usageText" placeholder="用法用量" style="width:180px" />
        <el-button type="primary" @click="addPres">添加</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { recordApi, prescriptionApi, userApi, doctorApi, medicineApi } from '../api'
import { currentUser, currentRole } from '../utils/auth'

const user = currentUser()
const role = currentRole()
const route = useRoute()

const pageTitle = computed(() => ({ ADMIN: '就诊记录', DOCTOR: '我的患者病历', STUDENT: '我的就诊记录' }[role] || '就诊记录'))
const pageDesc = computed(() => ({
  ADMIN: '  ·  全部就诊记录',
  DOCTOR: '  ·  仅显示您接诊的记录',
  STUDENT: '  ·  仅显示您本人的就诊记录'
}[role] || ''))

const list = ref([]), total = ref(0), current = ref(1), size = ref(10)
const loading = ref(false), dialogVisible = ref(false), saving = ref(false)
const students = ref([]), doctors = ref([]), medicines = ref([]), doctorId = ref(null)
const formRef = ref()
const form = reactive({ userId: null, doctorId: null, diagnosis: '', advice: '' })
const rules = {
  userId: [{ required: true, message: '请选择学生', trigger: 'change' }],
  doctorId: [{ required: true, message: '请选择医生', trigger: 'change' }]
}

const load = async () => {
  loading.value = true
  try {
    const params = { current: current.value, size: size.value }
    if (role === 'DOCTOR' && doctorId.value) params.doctorId = doctorId.value
    if (role === 'STUDENT') params.userId = user?.id
    const data = await recordApi.list(params)
    list.value = data.records; total.value = data.total
  } finally { loading.value = false }
}
const loadRefs = async () => {
  const [u, d, m] = await Promise.all([
    userApi.list({ current: 1, size: 300 }),
    doctorApi.list({ current: 1, size: 200 }),
    medicineApi.list({ current: 1, size: 200 })
  ])
  students.value = u.records.filter(x => x.role === 'STUDENT')
  doctors.value = d.records
  medicines.value = m.records
  if (role === 'DOCTOR') doctorId.value = d.records.find(x => x.userId === user?.id)?.id || null
}
const userName = (id) => students.value.find(x => x.id === id)?.realName || '-'
const doctorName = (id) => doctors.value.find(x => x.id === id)?.realName || '-'
const medName = (id) => medicines.value.find(x => x.id === id)?.medName || '-'

const openAdd = () => {
  const q = route.query
  Object.assign(form, {
    userId: q.userId ? Number(q.userId) : null,
    doctorId: q.doctorId ? Number(q.doctorId) : (role === 'DOCTOR' ? doctorId.value : null),
    diagnosis: '', advice: ''
  })
  dialogVisible.value = true
}
const handleSave = () => {
  formRef.value.validate(async valid => {
    if (!valid) return
    saving.value = true
    try {
      await recordApi.save(form)
      ElMessage.success('保存成功'); dialogVisible.value = false; load()
    } finally { saving.value = false }
  })
}
const doDelete = (row) => {
  ElMessageBox.confirm('确定删除该记录吗？', '提示', { type: 'warning' })
    .then(async () => { await recordApi.delete(row.id); ElMessage.success('删除成功'); load() }).catch(() => {})
}

// 处方
const presDialog = ref(false), presList = ref([]), currentRecordId = ref(null)
const newPres = reactive({ medId: null, quantity: 1, usageText: '' })
const openPrescription = async (row) => {
  currentRecordId.value = row.id
  presList.value = await prescriptionApi.byRecord(row.id)
  presDialog.value = true
}
const addPres = async () => {
  if (!newPres.medId) { ElMessage.warning('请选择药品'); return }
  await prescriptionApi.save({ ...newPres, recordId: currentRecordId.value })
  ElMessage.success('已添加')
  presList.value = await prescriptionApi.byRecord(currentRecordId.value)
  newPres.medId = null; newPres.quantity = 1; newPres.usageText = ''
}
const delPres = (row) => {
  ElMessageBox.confirm('确定删除该处方项吗？', '提示', { type: 'warning' })
    .then(async () => {
      await prescriptionApi.delete(row.id)
      presList.value = await prescriptionApi.byRecord(currentRecordId.value)
      ElMessage.success('已删除')
    }).catch(() => {})
}
onMounted(() => { loadRefs().then(load) })
</script>

<style scoped>
.header { display:flex; align-items:center; justify-content:space-between; }
.page-title { font-weight: 600; }
.page-desc { color: #909399; font-size: 12px; }
.pagination { display:flex; justify-content:flex-end; margin-top:16px; }
.add-pres { display:flex; align-items:center; margin-top:16px; padding-top:16px; border-top:1px solid #eee; }
</style>
