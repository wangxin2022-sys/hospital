# 校医院管理系统（前后端分离）

## 系统简介

本系统是一套前后端分离的校医院管理平台。后端基于 **Java 21 + Spring Boot 3 + MyBatis-Plus** 构建，提供 RESTful 接口与统一的返回/异常封装；前端采用 **Vue 3 + Vite 5 + Element Plus + Axios**，界面为蓝白浅色风格并按角色差异化展示；数据库使用 **MySQL 8.0**，包含用户、科室、医生、预约、就诊记录、药品、处方、公告等数据表。

系统支持**管理员 / 医生 / 学生**三类角色三端分离：管理员拥有全院运营总览与基础资料管理能力；医生可查看自己的预约、接诊并书写病历与处方；学生可预约挂号、取消预约并查看本人就诊记录。核心业务覆盖预约挂号、就诊记录、处方开具、药品管理、科室与医生管理、公告管理等模块；后台首页通过 ECharts 提供预约趋势、科室分布、状态分布、库存预警等数据可视化，并配套各模块的基础增删改查管理功能。

## 仓库结构

```text
hospital-system/
├── hospital/       后端：Spring Boot 3 + MyBatis-Plus + MySQL
└── hospital-web/   前端：Vue 3 + Vite 5 + Element Plus
```

## 快速开始

1. 安装 JDK 21、Node.js 18+、MySQL 8.x；
2. IDEA 打开后端需装 **Lombok 插件** 并开启注解处理；
3. 导入 `hospital/sql/init.sql`（可选 `sample_data.sql`），修改 `hospital/src/main/resources/application.yml` 的数据库连接；
4. 启动顺序：**MySQL → 后端 → 前端**；
   - 后端：`cd hospital && mvn -DskipTests package && java -jar target/hospital-1.0-SNAPSHOT.jar`
   - 前端：`cd hospital-web && npm install && npm run dev`
5. 浏览器打开 `http://localhost:5173`，演示账号 `admin / 123456`。

## 详细文档

- 完整部署（含已有 MySQL 接入、生产环境 Nginx）：[hospital/部署清单.md](hospital/部署清单.md)
- 本机启动清单：[hospital/部署启动清单.md](hospital/部署启动清单.md)
- 代码仓库分发说明（需下载的软件与插件）：[hospital/代码仓库交付说明.md](hospital/代码仓库交付说明.md)
- 后端说明：[hospital/README.md](hospital/README.md)

## 演示账号（密码均为 123456）

| 角色 | 账号 |
|---|---|
| 管理员 | `admin` |
| 医生 | `d001` ～ `d006` |
| 学生 | `20240001` ～ `20240014` |

> 正式部署前请修改默认密码，数据库脚本中的密码为明文演示数据。
