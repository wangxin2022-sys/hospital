# 校医院管理系统（前后端分离）

一个完整可运行的前后端分离校医院系统，**不依赖 bladeX / saber3，也不依赖公司数据库**。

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
