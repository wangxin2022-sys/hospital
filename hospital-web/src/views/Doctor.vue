<template>
  <CrudTable title="医生管理" :api="doctorApi" :columns="columns" :form-fields="formFields" />
</template>

<script setup>
import CrudTable from '../components/CrudTable.vue'
import { doctorApi, deptApi } from '../api'
import { ref, onMounted } from 'vue'

const deptOptions = ref([])
onMounted(async () => {
  const data = await deptApi.list({ current: 1, size: 100 })
  deptOptions.value = data.records.map(d => ({ label: d.deptName, value: d.id }))
})

const columns = [
  { prop: 'id', label: 'ID', width: 70 },
  { prop: 'realName', label: '姓名', width: 100 },
  { prop: 'deptName', label: '科室', width: 110, formatter: (r) => deptOptions.value.find(d => d.value === r.deptId)?.label || '-' },
  { prop: 'title', label: '职称', width: 120 },
  { prop: 'specialty', label: '擅长' },
  { prop: 'workTime', label: '出诊时间', width: 150 },
  { prop: 'status', label: '状态', width: 90, formatter: (r) => r.status === 1 ? '在岗' : '停诊' }
]
const formFields = [
  { prop: 'realName', label: '姓名', required: true },
  { prop: 'deptId', label: '科室', type: 'select', options: deptOptions, required: true },
  { prop: 'title', label: '职称', type: 'select', options: [{label:'主任医师',value:'主任医师'},{label:'副主任医师',value:'副主任医师'},{label:'医师',value:'医师'}] },
  { prop: 'specialty', label: '擅长' },
  { prop: 'workTime', label: '出诊时间' },
  { prop: 'introduction', label: '简介', type: 'textarea' },
  { prop: 'status', label: '状态', type: 'select', default: 1, options: [{label:'在岗',value:1},{label:'停诊',value:0}] }
]
</script>
