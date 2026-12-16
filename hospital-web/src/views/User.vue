<template>
  <CrudTable title="用户管理" :api="userApi" :columns="columns" :form-fields="formFields" />
</template>

<script setup>
import CrudTable from '../components/CrudTable.vue'
import { userApi } from '../api'

const columns = [
  { prop: 'id', label: 'ID', width: 70 },
  { prop: 'username', label: '账号', width: 120 },
  { prop: 'realName', label: '姓名', width: 100 },
  { prop: 'role', label: '角色', width: 100, formatter: (r) => ({ADMIN:'管理员',DOCTOR:'医生',STUDENT:'学生'}[r.role] || r.role) },
  { prop: 'phone', label: '手机号', width: 130 },
  { prop: 'gender', label: '性别', width: 70 },
  { prop: 'status', label: '状态', width: 80, formatter: (r) => r.status === 1 ? '启用' : '停用' }
]
const formFields = [
  { prop: 'username', label: '账号', required: true },
  { prop: 'password', label: '密码', default: '123456' },
  { prop: 'realName', label: '姓名', required: true },
  { prop: 'role', label: '角色', type: 'select', default: 'STUDENT', options: [{label:'学生',value:'STUDENT'},{label:'医生',value:'DOCTOR'},{label:'管理员',value:'ADMIN'}] },
  { prop: 'phone', label: '手机号' },
  { prop: 'gender', label: '性别', type: 'select', options: [{label:'男',value:'男'},{label:'女',value:'女'}] },
  { prop: 'status', label: '状态', type: 'select', default: 1, options: [{label:'启用',value:1},{label:'停用',value:0}] }
]
</script>
