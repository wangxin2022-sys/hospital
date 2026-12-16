<template>
  <CrudTable
    :title="role === 'DOCTOR' ? '药品库存查询' : '药品管理'"
    :description="role === 'DOCTOR' ? '  ·  仅供查看，如需调整请联系管理员' : ''"
    :readonly="role === 'DOCTOR'"
    :api="medicineApi" :columns="columns" :form-fields="formFields" />
</template>

<script setup>
import CrudTable from '../components/CrudTable.vue'
import { medicineApi } from '../api'
import { currentRole } from '../utils/auth'

const role = currentRole()

const columns = [
  { prop: 'id', label: 'ID', width: 70 },
  { prop: 'medName', label: '药品名称', width: 150 },
  { prop: 'spec', label: '规格', width: 120 },
  { prop: 'unit', label: '单位', width: 70 },
  { prop: 'price', label: '单价(元)', width: 100 },
  { prop: 'stock', label: '库存', width: 90 },
  { prop: 'category', label: '分类', width: 90 },
  { prop: 'manufacturer', label: '厂家', width: 140 },
  { prop: 'status', label: '状态', width: 80, formatter: (r) => r.status === 1 ? '启用' : '停用' }
]
const formFields = [
  { prop: 'medName', label: '药品名称', required: true },
  { prop: 'medCode', label: '药品编码' },
  { prop: 'spec', label: '规格' },
  { prop: 'unit', label: '单位' },
  { prop: 'price', label: '单价', type: 'number', default: 0 },
  { prop: 'stock', label: '库存', type: 'number', default: 0 },
  { prop: 'category', label: '分类', type: 'select', options: [{label:'西药',value:'西药'},{label:'中药',value:'中药'},{label:'外用',value:'外用'}] },
  { prop: 'manufacturer', label: '厂家' },
  { prop: 'status', label: '状态', type: 'select', default: 1, options: [{label:'启用',value:1},{label:'停用',value:0}] }
]
</script>
