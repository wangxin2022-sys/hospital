# 校医院管理系统（前后端分离）

一个完整可运行的前后端分离项目，**完全独立**，不依赖 bladeX / saber3 / 公司数据库。

## 技术栈

| 层 | 技术 |
|---|---|
| 后端 | Java 21 + SpringBoot 3.2.12 + MyBatisPlus 3.5.7 + MySQL 8 |
| 前端 | Vue 3 + Vite 5 + Element Plus + Vue Router + Axios |
| 数据库 | 本地独立 MySQL 8.0.28（D:\VS\mysql） |

## 目录结构

```
D:\VS\
├── hospital\            ← 后端（本项目）
│   ├── pom.xml
│   ├── sql\init.sql     ← 建库 + 建表 + 初始数据
│   ├── sql\sample_data.sql ← 演示业务数据（预约/就诊/处方，可重复执行）
│   └── src\main\...
├── hospital-web\        ← 前端（兄弟目录，独立启动）
│   ├── package.json
│   └── src\...
└── mysql\               ← 本地 MySQL 免安装版
    ├── 启动MySQL.bat
    └── mysql-8.0.28-winx64\
```

## 关于"前端要不要单独开窗口"

**要。** 前后端分离 = 两个独立服务，开发时各跑各的：

| 服务 | 端口 | 启动方式 | 窗口 |
|---|---|---|---|
| MySQL | 3306 | `D:\VS\mysql\启动MySQL.bat` | 窗口1 |
| 后端 SpringBoot | 8080（前缀 /api） | IDEA 运行 `HospitalApplication` | 窗口2 |
| 前端 Vue | 5173 | `cd D:\VS\hospital-web && npm run dev` | 窗口3 |

三个窗口同时开着。访问 **http://localhost:5173** 即可（前端已配代理，`/api` 请求自动转到 8080，无需关心跨域）。

> 生产部署时，前端 `npm run build` 打包出 `dist`，用 Nginx 托管并反向代理 `/api` 到后端即可，那时才"合"到一起。

## 启动步骤（首次）

### 1. 数据库（已由我初始化好，日常只需启动服务）
- 双击 `D:\VS\mysql\启动MySQL.bat`，看到 `ready for connections` 表示 MySQL 已启动。
- 库 `hospital`、表和初始数据已在初始化时导入。若需重新导入：
  ```
  D:\VS\mysql\mysql-8.0.28-winx64\bin\mysql.exe -uroot -p123456 --default-character-set=utf8mb4 < D:\VS\hospital\sql\init.sql
  D:\VS\mysql\mysql-8.0.28-winx64\bin\mysql.exe -uroot -p123456 --default-character-set=utf8mb4 < D:\VS\hospital\sql\sample_data.sql
  ```
  第二步 `sample_data.sql` 是可选的演示业务数据（可重复执行，会重建预约/就诊/处方）。

### 2. 后端
- IDEA 打开 `D:\VS\hospital`（作为 Maven 项目）。
- 等待依赖下载完成，找到 `org.example.hospital.HospitalApplication`，右键 Run。
- 看到 `Started HospitalApplication` 即成功。接口前缀 `http://localhost:8080/api`。

### 3. 前端
```
cd D:\VS\hospital-web
npm install        # 首次执行
npm run dev
```
浏览器打开 `http://localhost:5173`。

## 演示账号与角色权限（密码统一 123456）

**三个角色登录后看到的菜单和数据完全不同**（按现实使用场景设计）：

| 角色 | 账号 | 可见菜单 | 数据与操作 |
|---|---|---|---|
| 管理员 | admin | 首页、医生管理、科室管理、用户管理、预约挂号、就诊记录、药品管理、公告管理 | 看全院数据；预约/就诊/药品/公告可增删改 |
| 医生 | d001 | 首页、预约挂号、就诊记录、药品管理、公告管理 | 只看**分配给自己的**预约和病历；可接诊、写诊断开处方；药品**只读** |
| 学生 | 20240001 | 首页、预约挂号、就诊记录、公告管理 | 只看**自己的**预约和病历；可预约、取消自己的预约；就诊记录**只读** |

- 医生工作台首页：待接诊数、今日预约、我的病历、待接诊列表（一键接诊）、公告、快捷入口
- 学生健康首页：我的预约数、待接诊、已完成就诊、公告、就诊提示（一键挂号）
- 管理员首页：全院运营总览（趋势图/科室分布/库存预警/最近预约）
- 路由守卫拦截越权访问：低角色直接访问高角色页面会退回首页

## 功能模块

- **登录**：按账号密码登录，前端 sessionStorage 保存用户信息，区分管理员/医生/学生
- **科室管理 / 医生管理**：维护科室和医生出诊信息（分页 CRUD）
- **用户管理**：学生、医生、管理员账号维护
- **预约挂号**：新增预约、完成接诊、取消、删除（状态流转 PENDING→FINISHED/CANCELLED）
- **就诊记录**：登记诊断与医嘱，可查看/添加/删除处方明细
- **药品管理**：药品库存、价格、分类维护
- **公告管理**：通知发布、置顶
- **首页看板**：按角色显示 —— 管理员看全院运营总览（趋势图/科室分布/库存预警），医生看工作台（待接诊/今日预约/我的病历），学生看健康首页（我的预约/就诊记录/公告）
- **界面风格**：清爽蓝白主题 —— 蓝色侧边栏 + 白色工作区 + Element Plus 彩色按钮（蓝/绿/橙/红），非科技暗黑风

## 当前演示数据（sample_data.sql 已导入）

| 数据 | 数量 |
|---|---|
| 用户 / 医生 / 科室 | 21 / 6 / 7 |
| 预约 / 就诊记录 / 处方 | 72 / 37 / 56 |
| 药品 / 公告 | 15 / 6 |

预约按近 21 天分布（越近越密集，趋势图呈自然上升曲线）；6 位医生均分到待接诊预约，学生张三（20240001）有 6 条预约、4 条就诊记录，便于体验三种角色。含 4 种低库存药品用于预警展示。科室已扩充儿科、皮肤科。

## 界面风格

清爽蓝白：登录页左侧蓝色品牌区 + 右侧白色表单，演示账号点击填入；主界面 `#1d4ed8` 蓝色侧边栏 + 白色顶栏 + 浅灰工作区；按钮使用 Element Plus 标准配色（蓝主/绿成功/橙警告/红危险）；管理员看板用 ECharts 按需引入绘制趋势图与分布图。

## 数据库配置

后端 `src/main/resources/application.yml`：

```yaml
url: jdbc:mysql://localhost:3306/hospital?...
username: root
password: 123456
```

如 MySQL 端口或密码不同，改这里即可。

## 常见问题

- **Rollup 原生模块被系统策略拦截**：本项目前端 `package.json` 已用 `overrides` 替换为 `@rollup/wasm-node`，纯 wasm 版绕开 `.node` 文件加载限制，无需额外操作。
- **端口被占用**：改 `application.yml` 的 `server.port` 和 `vite.config.js` 的 `server.port`（同时改 proxy target）。
- **登录报账号密码错误**：确认 init.sql 已导入、后端连的是本地 hospital 库。
