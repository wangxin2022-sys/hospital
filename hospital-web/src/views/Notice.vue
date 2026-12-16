<template>
  <CrudTable
    :title="role === 'ADMIN' ? '公告管理' : '公告通知'"
    :description="role === 'ADMIN' ? '' : '  ·  仅可查看'"
    :readonly="role !== 'ADMIN'"
    :api="noticeApi" :columns="columns" :form-fields="formFields" />
</template>

<script setup>
import CrudTable from '../components/CrudTable.vue'
import { noticeApi } from '../api'
import { currentRole } from '../utils/auth'

const role = currentRole()

const columns = [
  { prop: 'id', label: 'ID', width: 70 },
  { prop: 'title', label: '标题' },
  { prop: 'publisher', label: '发布人', width: 110 },
  { prop: 'topFlag', label: '置顶', width: 80, formatter: (r) => r.topFlag === 1 ? '是' : '否' },
  { prop: 'createTime', label: '发布时间', width: 170 }
]
const formFields = [
  { prop: 'title', label: '标题', required: true },
  { prop: 'publisher', label: '发布人', default: '校医院' },
  { prop: 'topFlag', label: '置顶', type: 'select', default: 0, options: [{label:'是',value:1},{label:'否',value:0}] },
  { prop: 'content', label: '内容', type: 'textarea' }
]
</script>
