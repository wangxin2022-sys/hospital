<template>
  <div>
    <el-card>
      <template #header>
        <div class="card-header">
          <div>
            <span>{{ title }}</span>
            <span v-if="description" class="table-desc">{{ description }}</span>
          </div>
          <el-button v-if="!readonly" type="primary" @click="openAdd">新增</el-button>
        </div>
      </template>

      <!-- 表格 -->
      <el-table :data="list" v-loading="loading" border stripe style="width: 100%">
        <el-table-column v-for="col in columns" :key="col.prop"
                         :prop="col.prop" :label="col.label" :width="col.width"
                         :formatter="col.formatter" show-overflow-tooltip />
        <el-table-column v-if="!readonly" label="操作" width="160" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openEdit(row)">编辑</el-button>
            <el-button link type="danger" size="small" @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <div class="pagination">
        <el-pagination
          v-model:current-page="current" v-model:page-size="size"
          :page-sizes="[10, 20, 50]" layout="total, sizes, prev, pager, next"
          :total="total" @size-change="load" @current-change="load" />
      </div>
    </el-card>

    <!-- 新增/编辑弹窗 -->
    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="520px">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="90px">
        <el-form-item v-for="f in fields" :key="f.prop" :label="f.label" :prop="f.prop">
          <!-- 下拉选择 -->
          <el-select v-if="f.type === 'select'" v-model="form[f.prop]" :placeholder="'请选择' + f.label" style="width:100%">
            <el-option v-for="opt in f.options" :key="opt.value" :label="opt.label" :value="opt.value" />
          </el-select>
          <!-- 数字输入 -->
          <el-input-number v-else-if="f.type === 'number'" v-model="form[f.prop]" :min="f.min ?? 0" style="width:100%" />
          <!-- 多行文本 -->
          <el-input v-else-if="f.type === 'textarea'" v-model="form[f.prop]" type="textarea" :rows="3" :placeholder="'请输入' + f.label" />
          <!-- 普通文本 -->
          <el-input v-else v-model="form[f.prop]" :placeholder="'请输入' + f.label" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="saving" @click="handleSave">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'

const props = defineProps({
  title: String,
  description: String,       // 标题旁的说明文字
  readonly: { type: Boolean, default: false },  // 只读模式：隐藏增删改
  api: Object,               // { list, save, update, delete }
  columns: Array,            // 表格列
  formFields: Array,         // 表单字段
  listParams: { type: Object, default: () => ({}) }
})

const list = ref([])
const total = ref(0)
const current = ref(1)
const size = ref(10)
const loading = ref(false)
const dialogVisible = ref(false)
const dialogTitle = ref('')
const saving = ref(false)
const formRef = ref()
const form = reactive({})
const editingId = ref(null)

// 把 formFields 中的 ref 类型的 options 解包成数组，支持异步加载的下拉选项
const fields = computed(() => props.formFields.map(f => {
  const o = f.options
  return { ...f, options: o && typeof o === 'object' && 'value' in o ? o.value : (o || []) }
}))

const rules = computed(() => {
  const r = {}
  props.formFields.forEach(f => {
    if (f.required) r[f.prop] = [{ required: true, message: `请输入${f.label}`, trigger: 'blur' }]
  })
  return r
})

const load = async () => {
  loading.value = true
  try {
    const data = await props.api.list({ current: current.value, size: size.value, ...props.listParams })
    list.value = data.records
    total.value = data.total
  } finally {
    loading.value = false
  }
}

const resetForm = () => {
  Object.keys(form).forEach(k => delete form[k])
  props.formFields.forEach(f => { form[f.prop] = f.default ?? '' })
}

const openAdd = () => {
  editingId.value = null
  dialogTitle.value = '新增' + props.title.replace('管理', '')
  resetForm()
  dialogVisible.value = true
}

const openEdit = (row) => {
  editingId.value = row.id
  dialogTitle.value = '编辑' + props.title.replace('管理', '')
  Object.keys(form).forEach(k => delete form[k])
  Object.assign(form, row)
  dialogVisible.value = true
}

const handleSave = () => {
  formRef.value.validate(async (valid) => {
    if (!valid) return
    saving.value = true
    try {
      if (editingId.value) {
        await props.api.update(form)
      } else {
        await props.api.save(form)
      }
      ElMessage.success('保存成功')
      dialogVisible.value = false
      load()
    } finally {
      saving.value = false
    }
  })
}

const handleDelete = (row) => {
  ElMessageBox.confirm(`确定删除「${row.name || row.medName || row.realName || row.title || row.id}」吗？`, '提示', { type: 'warning' })
    .then(async () => {
      await props.api.delete(row.id)
      ElMessage.success('删除成功')
      load()
    }).catch(() => {})
}

onMounted(load)
</script>

<style scoped>
.card-header { display: flex; align-items: center; justify-content: space-between; }
.table-desc { color: #909399; font-size: 12px; margin-left: 8px; font-weight: 400; }
.pagination { display: flex; justify-content: flex-end; margin-top: 16px; }
</style>
