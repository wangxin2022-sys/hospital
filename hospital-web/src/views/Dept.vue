<template>
  <CrudTable title="科室管理" :api="deptApi" :columns="columns" :form-fields="formFields" />
</template>

<script setup>
import CrudTable from '../components/CrudTable.vue'
import { deptApi } from '../api'

const columns = [
  { prop: 'id', label: 'ID', width: 80 },
  { prop: 'deptName', label: '科室名称', width: 140 },
  { prop: 'deptCode', label: '编码', width: 100 },
  { prop: 'description', label: '简介' },
  { prop: 'sort', label: '排序', width: 80 },
  { prop: 'status', label: '状态', width: 90, formatter: (r) => r.status === 1 ? '启用' : '停用' }
]
const formFields = [
  { prop: 'deptName', label: '科室名称', required: true },
  { prop: 'deptCode', label: '编码' },
  { prop: 'description', label: '简介', type: 'textarea' },
  { prop: 'sort', label: '排序', type: 'number', default: 0 },
  { prop: 'status', label: '状态', type: 'select', default: 1, options: [{label:'启用',value:1},{label:'停用',value:0}] }
]
</script>
