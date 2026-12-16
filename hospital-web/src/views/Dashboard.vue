<template>
  <div>
    <!-- ============ 管理员看板 ============ -->
    <div v-if="role === 'ADMIN'">
      <div class="page-head">
        <div>
          <span class="tech-title">医院运营总览</span>
          <p class="sub-title">全院数据实时统计 · 更新于 {{ updateTime }}</p>
        </div>
        <el-button :icon="Refresh" :loading="loading" @click="loadAdmin">刷新</el-button>
      </div>

      <el-row :gutter="16" class="mb">
        <el-col :xs="12" :sm="8" :lg="4" v-for="card in adminCards" :key="card.key">
          <div class="stat-card" :style="{ '--accent': card.color }">
            <div class="stat-icon"><el-icon :size="22"><component :is="card.icon" /></el-icon></div>
            <div class="stat-value mono-num">{{ stats[card.key] ?? '-' }}</div>
            <div class="stat-label">{{ card.label }}</div>
          </div>
        </el-col>
      </el-row>

      <el-row :gutter="16" class="mb">
        <el-col :span="16">
          <el-card>
            <template #header><span class="tech-title">近 14 天预约趋势</span></template>
            <div ref="trendRef" class="chart-lg"></div>
          </el-card>
        </el-col>
        <el-col :span="8">
          <el-card>
            <template #header><span class="tech-title">科室预约分布</span></template>
            <div ref="deptRef" class="chart-lg"></div>
          </el-card>
        </el-col>
      </el-row>

      <el-row :gutter="16" class="mb">
        <el-col :span="8">
          <el-card>
            <template #header><span class="tech-title">药品库存预警</span></template>
            <div class="list-item" v-for="med in stats.lowStockMedicines || []" :key="med.id">
              <el-icon color="#e6a23c"><WarningFilled /></el-icon>
              <span class="list-name">{{ med.medName }}</span>
              <el-tag type="warning" size="small">仅剩 {{ med.stock }}</el-tag>
            </div>
            <el-empty v-if="!stats.lowStockMedicines?.length" description="库存充足" :image-size="60" />
          </el-card>
        </el-col>
        <el-col :span="8">
          <el-card>
            <template #header><span class="tech-title">最新公告</span></template>
            <div class="list-item" v-for="n in stats.notices || []" :key="n.id">
              <el-tag v-if="n.topFlag" type="danger" size="small">置顶</el-tag>
              <span class="list-name">{{ n.title }}</span>
            </div>
          </el-card>
        </el-col>
        <el-col :span="8">
          <el-card>
            <template #header><span class="tech-title">最近预约</span></template>
            <div class="list-item" v-for="a in stats.recentAppointments || []" :key="a.id">
              <span class="list-name">{{ a.studentName }} → {{ a.doctorName }}</span>
              <el-tag :type="statusType(a.status)" size="small">{{ statusText(a.status) }}</el-tag>
            </div>
          </el-card>
        </el-col>
      </el-row>
    </div>

    <!-- ============ 医生工作台 ============ -->
    <div v-else-if="role === 'DOCTOR'">
      <div class="page-head">
        <div>
          <span class="tech-title">医生工作台</span>
          <p class="sub-title">欢迎回来，{{ user?.realName }} 医生 · 以下是您的接诊情况</p>
        </div>
        <el-button type="primary" :icon="Refresh" :loading="loading" @click="loadDoctor">刷新数据</el-button>
      </div>

      <el-row :gutter="16" class="mb">
        <el-col :xs="12" :sm="6" v-for="card in doctorCards" :key="card.key">
          <div class="stat-card" :style="{ '--accent': card.color }">
            <div class="stat-icon"><el-icon :size="22"><component :is="card.icon" /></el-icon></div>
            <div class="stat-value mono-num">{{ doctorStats[card.key] ?? '-' }}</div>
            <div class="stat-label">{{ card.label }}</div>
          </div>
        </el-col>
      </el-row>

      <el-row :gutter="16">
        <el-col :span="16">
          <el-card>
            <template #header>
              <div class="card-head">
                <span class="tech-title">我的待接诊</span>
                <el-button link type="primary" @click="$router.push('/appointment')">查看全部 →</el-button>
              </div>
            </template>
            <el-table :data="doctorStats.pendingList || []" size="small" border>
              <el-table-column prop="studentName" label="学生" width="100" />
              <el-table-column prop="visitDate" label="就诊日期" width="115" />
              <el-table-column prop="period" label="时段" width="70" />
              <el-table-column prop="symptoms" label="症状描述" show-overflow-tooltip />
              <el-table-column label="操作" width="100">
                <template #default="{ row }">
                  <el-button link type="primary" size="small" @click="goRecord(row)">接诊</el-button>
                </template>
              </el-table-column>
            </el-table>
            <el-empty v-if="!doctorStats.pendingList?.length" description="暂无待接诊预约" :image-size="70" />
          </el-card>

          <el-card class="mt">
            <template #header>
              <div class="card-head">
                <span class="tech-title">我的就诊记录</span>
                <el-button link type="primary" @click="$router.push('/record')">查看全部 →</el-button>
              </div>
            </template>
            <el-table :data="doctorStats.recentRecords || []" size="small" border>
              <el-table-column prop="studentName" label="学生" width="100" />
              <el-table-column prop="diagnosis" label="诊断" show-overflow-tooltip />
              <el-table-column prop="visitTime" label="就诊时间" width="165" />
            </el-table>
            <el-empty v-if="!doctorStats.recentRecords?.length" description="暂无就诊记录" :image-size="70" />
          </el-card>
        </el-col>

        <el-col :span="8">
          <el-card>
            <template #header><span class="tech-title">公告通知</span></template>
            <div class="list-item" v-for="n in doctorStats.notices || []" :key="n.id">
              <el-tag v-if="n.topFlag" type="danger" size="small">置顶</el-tag>
              <span class="list-name">{{ n.title }}</span>
            </div>
          </el-card>
          <el-card class="mt">
            <template #header><span class="tech-title">快捷入口</span></template>
            <div class="quick-btns">
              <el-button type="primary" plain @click="$router.push('/appointment')">处理预约</el-button>
              <el-button type="success" plain @click="$router.push('/record')">书写病历</el-button>
              <el-button type="warning" plain @click="$router.push('/medicine')">查询药品</el-button>
            </div>
          </el-card>
        </el-col>
      </el-row>
    </div>

    <!-- ============ 学生端 ============ -->
    <div v-else>
      <div class="page-head">
        <div>
          <span class="tech-title">我的健康首页</span>
          <p class="sub-title">你好，{{ user?.realName }} 同学 · 健康服务，从这里开始</p>
        </div>
        <el-button type="primary" @click="$router.push('/appointment')">我要挂号</el-button>
      </div>

      <el-row :gutter="16" class="mb">
        <el-col :xs="12" :sm="6" v-for="card in studentCards" :key="card.key">
          <div class="stat-card" :style="{ '--accent': card.color }">
            <div class="stat-icon"><el-icon :size="22"><component :is="card.icon" /></el-icon></div>
            <div class="stat-value mono-num">{{ studentStats[card.key] ?? '-' }}</div>
            <div class="stat-label">{{ card.label }}</div>
          </div>
        </el-col>
      </el-row>

      <el-row :gutter="16">
        <el-col :span="16">
          <el-card>
            <template #header>
              <div class="card-head">
                <span class="tech-title">我的预约</span>
                <el-button link type="primary" @click="$router.push('/appointment')">查看全部 →</el-button>
              </div>
            </template>
            <el-table :data="studentStats.appointments || []" size="small" border>
              <el-table-column prop="doctorName" label="医生" width="110" />
              <el-table-column prop="visitDate" label="就诊日期" width="115" />
              <el-table-column prop="period" label="时段" width="70" />
              <el-table-column prop="symptoms" label="症状" show-overflow-tooltip />
              <el-table-column prop="status" label="状态" width="95">
                <template #default="{ row }">
                  <el-tag :type="statusType(row.status)" size="small">{{ statusText(row.status) }}</el-tag>
                </template>
              </el-table-column>
            </el-table>
            <el-empty v-if="!studentStats.appointments?.length" description="还没有预约记录，点击右上角「我要挂号」" :image-size="70" />
          </el-card>

          <el-card class="mt">
            <template #header><span class="tech-title">我的就诊记录</span></template>
            <el-table :data="studentStats.records || []" size="small" border>
              <el-table-column prop="doctorName" label="医生" width="110" />
              <el-table-column prop="diagnosis" label="诊断结果" show-overflow-tooltip />
              <el-table-column prop="advice" label="医嘱" show-overflow-tooltip />
              <el-table-column prop="visitTime" label="就诊时间" width="165" />
            </el-table>
            <el-empty v-if="!studentStats.records?.length" description="暂无就诊记录" :image-size="70" />
          </el-card>
        </el-col>

        <el-col :span="8">
          <el-card>
            <template #header><span class="tech-title">就诊公告</span></template>
            <div class="list-item" v-for="n in studentStats.noticeList || []" :key="n.id">
              <el-tag v-if="n.topFlag" type="danger" size="small">置顶</el-tag>
              <span class="list-name">{{ n.title }}</span>
            </div>
          </el-card>
          <el-card class="mt notice-tip">
            <template #header><span class="tech-title">就诊提示</span></template>
            <ul class="tip-list">
              <li>就诊请携带校园卡，按预约时段提前 10 分钟到达</li>
              <li>如需取消预约，请在预约页面操作</li>
              <li>药品库存与价格可在医生端查询</li>
            </ul>
          </el-card>
        </el-col>
      </el-row>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, onUnmounted, nextTick } from 'vue'
import { useRouter } from 'vue-router'
import { Refresh } from '@element-plus/icons-vue'
import * as echarts from 'echarts/core'
import { LineChart, PieChart } from 'echarts/charts'
import { TooltipComponent, GridComponent, LegendComponent } from 'echarts/components'
import { CanvasRenderer } from 'echarts/renderers'
import { getStats, appointmentApi, recordApi, noticeApi, doctorApi, userApi } from '../api'
import { currentUser, currentRole, doctorIdOf } from '../utils/auth'

echarts.use([LineChart, PieChart, TooltipComponent, GridComponent, LegendComponent, CanvasRenderer])

const router = useRouter()
const user = currentUser()
const role = currentRole()
const loading = ref(false)
const updateTime = ref('')
const stats = ref({})
const doctorStats = reactive({})
const studentStats = reactive({})
const trendRef = ref()
const deptRef = ref()
let charts = []
let resizeHandler = null

const statusText = s => ({ PENDING: '待接诊', FINISHED: '已完成', CANCELLED: '已取消' }[s] || s)
const statusType = s => ({ PENDING: 'warning', FINISHED: 'success', CANCELLED: 'info' }[s] || 'info')

const adminCards = [
  { key: 'userCount', label: '注册用户', icon: 'User', color: '#1d4ed8' },
  { key: 'doctorCount', label: '在岗医生', icon: 'UserFilled', color: '#2563eb' },
  { key: 'appointmentCount', label: '预约总数', icon: 'Calendar', color: '#7c3aed' },
  { key: 'recordCount', label: '就诊记录', icon: 'Document', color: '#0891b2' },
  { key: 'medicineCount', label: '药品种类', icon: 'Box', color: '#059669' },
  { key: 'lowStockCount', label: '库存预警', icon: 'Warning', color: '#dc2626' }
]
const doctorCards = [
  { key: 'pendingCount', label: '待接诊', icon: 'Clock', color: '#d97706' },
  { key: 'todayCount', label: '今日预约', icon: 'Calendar', color: '#1d4ed8' },
  { key: 'finishedCount', label: '已完成', icon: 'CircleCheck', color: '#059669' },
  { key: 'recordCount', label: '我的病历', icon: 'Document', color: '#7c3aed' }
]
const studentCards = [
  { key: 'total', label: '我的预约', icon: 'Calendar', color: '#1d4ed8' },
  { key: 'pending', label: '待接诊', icon: 'Clock', color: '#d97706' },
  { key: 'finished', label: '已完成就诊', icon: 'CircleCheck', color: '#059669' },
  { key: 'notices', label: '未读公告', icon: 'Bell', color: '#7c3aed' }
]

const axisBase = {
  axisLine: { lineStyle: { color: '#e8ecf2' } },
  axisTick: { show: false },
  axisLabel: { color: '#909399', fontSize: 11 }
}
const splitLine = { lineStyle: { color: '#f0f2f5' } }

const renderCharts = () => {
  charts.forEach(c => c.dispose())
  charts = []
  if (trendRef.value) {
    const c = echarts.init(trendRef.value)
    const trend = stats.value.appointmentTrend || []
    c.setOption({
      tooltip: { trigger: 'axis', backgroundColor: '#fff', borderColor: '#e8ecf2', textStyle: { color: '#303133' } },
      grid: { left: 36, right: 14, top: 24, bottom: 26 },
      xAxis: { type: 'category', data: trend.map(t => t.date), boundaryGap: false, ...axisBase },
      yAxis: { type: 'value', minInterval: 1, ...axisBase, splitLine },
      series: [{
        type: 'line', smooth: true, symbol: 'circle', symbolSize: 5,
        data: trend.map(t => t.count),
        lineStyle: { width: 2, color: '#1d4ed8' },
        itemStyle: { color: '#1d4ed8' },
        areaStyle: {
          color: { type: 'linear', x: 0, y: 0, x2: 0, y2: 1,
            colorStops: [{ offset: 0, color: 'rgba(29,78,216,.25)' }, { offset: 1, color: 'rgba(29,78,216,0)' }] }
        }
      }]
    })
    charts.push(c)
  }
  if (deptRef.value) {
    const c = echarts.init(deptRef.value)
    const palette = ['#1d4ed8', '#3b82f6', '#60a5fa', '#7c3aed', '#0891b2', '#059669', '#f59e0b']
    c.setOption({
      tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)', backgroundColor: '#fff', borderColor: '#e8ecf2', textStyle: { color: '#303133' } },
      legend: { bottom: 0, textStyle: { color: '#606266', fontSize: 11 }, itemWidth: 10, itemHeight: 10 },
      series: [{
        type: 'pie', radius: ['40%', '65%'], center: ['50%', '43%'],
        label: { show: false },
        itemStyle: { borderColor: '#fff', borderWidth: 2 },
        data: (stats.value.deptDistribution || []).map((d, i) => ({ ...d, itemStyle: { color: palette[i % palette.length] } }))
      }]
    })
    charts.push(c)
  }
}

const loadAdmin = async () => {
  loading.value = true
  try {
    stats.value = await getStats()
    updateTime.value = new Date().toLocaleTimeString('zh-CN', { hour12: false })
    await nextTick()
    renderCharts()
  } finally { loading.value = false }
}

const goRecord = (row) => router.push({ path: '/record', query: { appointmentId: row.id, userId: row.userId, doctorId: row.doctorId } })

const loadDoctor = async () => {
  loading.value = true
  try {
    const did = await doctorIdOf(doctorApi)
    const today = new Date().toLocaleDateString('sv-SE')
    const [apps, recs, notices] = await Promise.all([
      appointmentApi.list({ current: 1, size: 200, doctorId: did }),
      recordApi.list({ current: 1, size: 200, doctorId: did }),
      noticeApi.list({ current: 1, size: 100 })
    ])
    const myApps = apps.records
    const myRecs = recs.records
    const userMap = {}
    ;(await userApi.list({ current: 1, size: 300 })).records.forEach(u => { userMap[u.id] = u.realName })
    doctorStats.pendingCount = myApps.filter(a => a.status === 'PENDING').length
    doctorStats.todayCount = myApps.filter(a => a.visitDate === today).length
    doctorStats.finishedCount = myApps.filter(a => a.status === 'FINISHED').length
    doctorStats.recordCount = recs.total
    doctorStats.pendingList = myApps.filter(a => a.status === 'PENDING').slice(0, 6)
      .map(a => ({ ...a, studentName: userMap[a.userId] || '-' }))
    doctorStats.recentRecords = myRecs.slice(0, 6)
      .map(r => ({ ...r, studentName: userMap[r.userId] || '-' }))
    doctorStats.notices = notices.records.filter(n => n.status === 1).slice(0, 5)
  } finally { loading.value = false }
}

const loadStudent = async () => {
  loading.value = true
  try {
    const uid = user?.id
    const [apps, recs, notices, docs] = await Promise.all([
      appointmentApi.list({ current: 1, size: 200, userId: uid }),
      recordApi.list({ current: 1, size: 200, userId: uid }),
      noticeApi.list({ current: 1, size: 100 }),
      doctorApi.list({ current: 1, size: 200 })
    ])
    const docMap = {}
    docs.records.forEach(d => { docMap[d.id] = d.realName })
    const myApps = apps.records
    studentStats.total = apps.total
    studentStats.pending = myApps.filter(a => a.status === 'PENDING').length
    studentStats.finished = recs.total
    studentStats.notices = notices.records.filter(n => n.status === 1).length
    studentStats.appointments = myApps.slice(0, 6).map(a => ({ ...a, doctorName: docMap[a.doctorId] || '-' }))
    studentStats.records = recs.records.slice(0, 6).map(r => ({ ...r, doctorName: docMap[r.doctorId] || '-' }))
    studentStats.noticeList = notices.records.filter(n => n.status === 1).slice(0, 5)
  } finally { loading.value = false }
}

onMounted(() => {
  if (role === 'ADMIN') loadAdmin()
  else if (role === 'DOCTOR') loadDoctor()
  else loadStudent()
  resizeHandler = () => charts.forEach(c => c.resize())
  window.addEventListener('resize', resizeHandler)
})
onUnmounted(() => {
  window.removeEventListener('resize', resizeHandler)
  charts.forEach(c => c.dispose())
})
</script>

<style scoped>
.page-head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; }
.sub-title { font-size: 13px; color: #909399; margin: 6px 0 0; }
.mb { margin-bottom: 16px; }
.mt { margin-top: 16px; }
.card-head { display: flex; align-items: center; justify-content: space-between; }
.chart-lg { height: 280px; }

/* 指标卡：白底 + 彩色图标 */
.stat-card {
  background: #fff;
  border: 1px solid #e8ecf2;
  border-radius: 8px;
  padding: 18px;
  display: flex;
  align-items: center;
  gap: 14px;
  box-shadow: 0 2px 12px rgba(0,0,0,.04);
  transition: transform .2s, box-shadow .2s;
}
.stat-card:hover { transform: translateY(-2px); box-shadow: 0 6px 18px rgba(0,0,0,.08); }
.stat-icon {
  width: 48px; height: 48px; border-radius: 10px; flex-shrink: 0;
  display: flex; align-items: center; justify-content: center;
  color: var(--accent);
  background: color-mix(in srgb, var(--accent) 10%, #fff);
}
.stat-value { font-size: 26px; font-weight: 700; color: #1f2937; line-height: 1.1; }
.stat-label { font-size: 12px; color: #909399; margin-top: 4px; }

/* 列表项 */
.list-item {
  display: flex; align-items: center; gap: 8px;
  padding: 10px 0;
  border-bottom: 1px dashed #ebeef5;
  font-size: 13px;
}
.list-item:last-child { border-bottom: none; }
.list-name { flex: 1; color: #303133; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.quick-btns { display: flex; flex-direction: column; gap: 10px; }
.quick-btns .el-button { margin: 0; }
.tip-list { margin: 0; padding-left: 18px; line-height: 2; font-size: 12px; color: #606266; }
</style>
