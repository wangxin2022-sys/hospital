# 校医院管理系统（前后端分离）

## 系统简介

本系统是一套前后端分离的校医院管理平台。后端基于 **Java 21 + Spring Boot 3 + MyBatis-Plus** 构建，提供 RESTful 接口与统一的返回/异常封装；前端采用 **Vue 3 + Vite 5 + Element Plus + Axios**，界面为蓝白浅色风格并按角色差异化展示；数据库使用 **MySQL 8.0**，包含用户、科室、医生、预约、就诊记录、药品、处方、公告等数据表。

系统支持**管理员 / 医生 / 学生**三类角色三端分离：管理员拥有全院运营总览与基础资料管理能力；医生可查看自己的预约、接诊并书写病历与处方；学生可预约挂号、取消预约并查看本人就诊记录。核心业务覆盖预约挂号、就诊记录、处方开具、药品管理、科室与医生管理、公告管理等模块；后台首页通过 ECharts 提供预约趋势、科室分布、状态分布、库存预警等数据可视化，并配套各模块的基础增删改查管理功能。

---

## 快速开始（详细版）

本指南把快速开始展开成可逐步执行的操作说明，适用于本地开发环境。
整体启动顺序固定为：**MySQL（数据库）→ 后端（Spring Boot，IDEA 直接启动）→ 前端（Vite）**。

> 代码包解压后，后端 `hospital/` 与前端 `hospital-web/` 是**两个独立工程**，需要在两个独立的 IDEA 窗口中分别打开；仓库只需 clone 一次。下文命令默认在项目根目录执行，配置均已按本仓库实际情况填写。

---

### 第 0 步：获取代码并确认项目结构

**先获取代码**（二选一，建议下载zip）：

- **下载 ZIP**：浏览器打开仓库 `https://github.com/wangxin2022-sys/hospital`，点右上角绿色 `Code` → `Download ZIP`，下载后解压到本地工作目录；
- **git clone**：复制仓库 HTTPS 地址，在终端执行：

  ```bash
  git clone https://github.com/wangxin2022-sys/hospital.git
  ```

解压（或 clone）后得到的**最外层文件夹就是仓库根目录**，里面是三个条目：数据库脚本 `init.sql`、后端 `hospital/`、前端 `hospital-web/`：

```
hospital/                              # 仓库根目录（clone 下来的文件夹）
├── init.sql                           # 数据库脚本：建表 + 初始数据（含演示账号）
├── hospital/                          # 后端工程：Spring Boot 3.2 + MyBatis-Plus + MySQL
│   └── src/main/resources/
│       └── application.yml            # 数据库连接等配置
└── hospital-web/                      # 前端工程：Vue 3 + Vite 5 + Element Plus
```

> 注意：`hospital/` 和 `hospital-web/` 只是并排放在同一个文件夹里的**两个独立工程**，不是一个工程。用 IDEA 打开时请分别选这两个子目录，不要打开最外层根目录（详见第 2 步）。数据库脚本统一放在仓库根目录，库表结构和演示数据都在同一个脚本里。

---

### 第 1 步：安装环境（JDK 21 + Node.js 18+ + MySQL 8.x）

#### 1.1 安装 JDK 21

1. 下载 JDK 21 安装包：推荐 Eclipse Temurin 21 或 Oracle JDK 21（Windows 下 `.msi` 安装最省事）。
2. 安装时建议路径不要包含中文和空格，例如 `C:\Java\jdk-21`。
3. 配置环境变量（Windows）：
   - 新建系统变量 `JAVA_HOME` = JDK 安装目录（如 `C:\Java\jdk-21`）；
   - 在 `Path` 中新增 `%JAVA_HOME%\bin`。
4. 打开新的终端窗口验证（必须重开终端，环境变量才会生效）：

   ```bash
   java -version
   javac -version
   ```

   两处输出都应包含 `21`，例如 `java version "21.0.x"`。

> 补充说明：本指南后端用 IDEA 直接启动，不需要命令行 `mvn`，用 IDEA 自带的 Maven 即可。排查问题时若看到需要 `mvn` 命令，可安装 Maven 3.8+ 并把 `bin` 目录加入 `Path`（IDEA 自带的 Maven 不带命令行 `mvn`）。

#### 1.2 安装 Node.js 18+

1. 到 Node.js 官网下载 **18 或更高版本**的 LTS 安装包，一路默认安装即可。
2. 验证：

   ```bash
   node -v
   npm -v
   ```

   `node -v` 应显示 `v18.x.x` 或更高；`npm -v` 有正常版本号输出。

3. 可选（国内网络慢时）：切换到国内镜像加速依赖下载：

   ```bash
   npm config set registry https://registry.npmmirror.com
   ```

#### 1.3 安装 MySQL 8.x

1. 安装 MySQL 8.0（Windows 可用 MySQL Installer，选择 Server only 即可），安装过程中会设置 **root 密码**，务必记牢。
2. 确认 MySQL 服务已启动：
   - Windows：按 `Win + R` 输入 `services.msc`，找到你的 MySQL 服务（用 MySQL Installer 装的通常叫 `MySQL80`，独立安装的可能叫 `MySQL` 或自定义名），状态为"正在运行"；若未运行，右键 → 启动；
   - 或管理员终端执行 `net start 服务名`。
3. 验证能登录：

   ```bash
   mysql -uroot -p
   ```

   输入安装时设置的密码，出现 `mysql>` 提示符即成功，输入 `exit` 退出。

---

### 第 2 步：用 IDEA 打开后端并安装 Lombok 插件

#### 2.1 安装 Lombok 插件

1. 打开 IntelliJ IDEA → `File` → `Settings`（macOS 为 `IntelliJ IDEA` → `Settings`）。
2. 左侧选择 `Plugins` → 切换到 `Marketplace` 标签。
3. 搜索 `Lombok`，点击 `Install`。
4. 安装完成后按提示 `Restart IDE` 重启 IDEA。

#### 2.2 开启注解处理（关键，漏掉会编译报错）

1. `File` → `Settings` → `Build, Execution, Deployment` → `Compiler` → `Annotation Processors`。
2. 勾选 **Enable annotation processing**。
3. 点击 `Apply` / `OK` 保存。

#### 2.3 在两个独立窗口分别打开前后端

后端和前端是**两个独立工程**，请分别用两个 IDEA 窗口打开（不要打开最外层仓库根目录，否则两个工程会挤在一个项目树里）：

1. **窗口一（后端）**：`File` → `Open`，选择仓库里的 `hospital` 子目录，按提示"作为 Maven 项目打开"（Trust Project）；
2. **窗口二（前端）**：`File` → `New Window` 新开一个窗口，再 `File` → `Open` 选择 `hospital-web` 子目录。
3. 后端窗口里 `File` → `Project Structure` → `Project`：把 `SDK` 设为 JDK 21，`Language level` 设为 21 对应级别。
4. 等待后端窗口右下角 Maven 依赖下载完成（首次可能较慢）；若依赖下载失败，检查网络或给 Maven 配置国内镜像源。前端依赖在第 4.3 步用 `npm install` 安装。

> 代码只需 clone 一次：两个窗口打开的是同一份代码下的两个子目录，不需要两个仓库地址。

---

### 第 3 步：初始化数据库并修改配置

#### 3.1 关于数据库脚本

脚本在**仓库根目录的 `init.sql`**，已自带 `CREATE DATABASE IF NOT EXISTS hospital` 和 `USE hospital`，**无需手动建库**。里面包含用户、科室、医生、预约、就诊记录、药品、处方、公告共 8 张表，以及全部初始数据（含演示账号），一个脚本搞定，**不需要额外的 `sample_data.sql`**。

字符集为 `utf8mb4`，排序规则 `utf8mb4_general_ci`。库名固定为 `hospital`，需与 `application.yml` 中保持一致。

#### 3.2 导入数据库脚本

在项目根目录打开终端，执行：

```bash
mysql -uroot -p < init.sql
```

执行时输入 MySQL root 密码。因为脚本里已经 `USE hospital`，命令中不必再指定库名。导入后可用 `SHOW DATABASES;` 和 `USE hospital; SHOW TABLES;` 确认 8 张表已生成。

不想用命令行的话，可以直接用 IDEA 自带的数据库工具（内置 DataGrip 引擎）：

1. IDEA 右侧边栏打开 `Database` 面板 → `+` → `Data Source` → `MySQL`。
2. 填写 Host `localhost`、Port `3306`、User `root`、Password（你的 MySQL 密码），点击 `Test Connection`；首次若提示缺少驱动，按提示下载即可。
3. 右键数据源 → `Open Console` 打开查询控制台，把根目录 `init.sql` 的内容全部复制进去执行（脚本自带建库和 `USE`，不用先手动建库）。
4. 刷新数据库节点，确认 `hospital` 库下 8 张表已生成。

> 注意：IDEA 的 Database 面板只是**客户端**，它不能代替运行中的 MySQL 服务。后端 Java 程序是通过 `application.yml` 独立连接数据库的，所以即使 IDEA 里已经连上了，MySQL 服务也必须保持运行，否则后端启动会失败。Windows 上 MySQL 安装后一般注册为系统服务并设为自动启动，通常开机即运行，无需每次手动敲命令启动。

导入完成后可快速验证：

```sql
USE hospital;
SHOW TABLES;
```

应能看到项目所需的数据表。

#### 3.3 修改后端数据库连接配置

打开 `hospital/src/main/resources/application.yml`，仓库里的配置已按默认环境填好，一般只需按实际情况改`password`：

```yaml
server:
  port: 8080
  servlet:
    context-path: /api        # 后端所有接口都带 /api 前缀，别删

spring:
  datasource:
    driver-class-name: com.mysql.cj.jdbc.Driver
    url: jdbc:mysql://localhost:3306/hospital?useSSL=false&useUnicode=true&characterEncoding=utf-8&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true
    username: root
    password: 123456          # 改成你自己安装 MySQL 时设置的 root 密码
```

按实际情况核对三处：

- `url`：确认端口（默认 `3306`）和库名（`hospital`）；
- `username`：MySQL 用户名，默认 `root`；
- `password`：**默认是 `123456`，如果你装 MySQL 时设的 root 密码不是这个，必须改成你自己的**，否则后端启动时报数据库连接失败。

> 注意 `context-path: /api` 不要删：后端所有接口都带 `/api` 前缀，前端请求也靠它转发（见第 4.3 步）。单独在浏览器访问 `http://localhost:8080` 会 404 是正常的，接口地址形如 `http://localhost:8080/api/auth/login`。

保存文件。注意 YML 缩进必须使用空格，不要用 Tab。

---

### 第 4 步：按顺序启动服务

#### 4.1 确认 MySQL 正在运行

重复第 1.3 步的验证：`mysql -uroot -p` 能登录即没问题；或者在 IDEA 的 Database 面板里测试连接。后面的步骤都要求数据库服务保持运行。

#### 4.2 启动后端（IDEA 直接启动 Application）

不用打包 JAR，直接在 IDEA 里运行 Spring Boot 启动类即可：

1. 在第 2 步打开的 `hospital` 项目中，展开 `src/main/java/org/example/hospital`，找到启动类 `HospitalApplication.java`（带 `@SpringBootApplication` 和 `@MapperScan` 注解）。
2. 右键该启动类 → `Run 'HospitalApplication.main()'`（或点击类左侧的绿色三角 ▶）。
3. 等待 IDEA 控制台输出，出现类似 `Started HospitalApplication in x.xx seconds` 的日志，即启动成功。
4. 后端端口为 `8080`（见 `application.yml`），且所有接口带 `/api` 前缀，例如 `http://localhost:8080/api/auth/login`。
5. 启动后**保持 IDEA 的运行窗口不要关闭**（不要点停止按钮 ■）。

> 首次启动 IDEA 会自动下载依赖并编译，可能较慢；如果报 Lombok 相关错误，回到第 2.2 步检查注解处理是否开启。

#### 4.3 启动前端

后端已在 IDEA 中启动，保持 IDEA 运行；**新开一个终端窗口**启动前端，在项目根目录执行：

```bash
cd hospital-web
npm install
npm run dev
```

逐步说明：

1. `npm install`：安装前端依赖，首次安装较慢，请耐心等待；若中途失败可重试或换镜像源（见 1.2 步）。
2. `npm run dev`：启动 Vite 开发服务器。
3. 成功标志：终端输出类似

   ```
   VITE v5.x.x  ready in xxx ms
   ➜  Local:   http://localhost:5173/
   ```

   若 5173 端口被占用，Vite 会自动换到 5174 等端口，以终端实际输出的网址为准。
4. 保持该终端窗口运行。

---

### 第 5 步：浏览器打开并登录验证

1. 打开浏览器，访问 `http://localhost:5173/`（若前端换了端口，用终端实际显示的地址）。
2. 在登录页输入演示账号（密码统一为 `123456`）：

   | 角色 | 账号 | 密码 |
   |------|------|------|
   | 管理员 | `admin` | `123456` |
   | 医生 | `d001`（脚本中还有 `d002`、`d003`） | `123456` |
   | 学生 | `20240001`（脚本中还有 `20240002`） | `123456` |

   > 账号来自 `init.sql` 的初始数据，以脚本里实际存在的为准。脚本中的密码为明文演示数据，正式部署前务必修改。

3. 登录成功后应能看到系统主页/菜单，至此快速开始完成。

---

### 常见问题排查

| 现象 | 处理办法 |
|------|----------|
| `java -version` 不是 21 | 检查 `JAVA_HOME` 是否指向 JDK 21，`Path` 中是否还有其他 JDK 路径排在前面 |
| IDEA 报 Lombok 相关编译错误（找不到 getter/setter、Builder 等） | 确认插件已装、注解处理已勾选，然后 `Build` → `Rebuild Project` 重新构建 |
| 后端启动报数据库连接失败 | 检查 MySQL 服务状态、`application.yml` 的库名/用户名/密码/端口，以及数据库是否已导入 |
| 后端端口被占用 | 修改 `application.yml` 中的 `server.port`，同时把 `hospital-web/vite.config.js` 里 proxy 的 target 端口改成一致 |
| 浏览器直接访问 `http://localhost:8080` 显示 404 | 正常现象：后端设了 `context-path: /api`，接口地址要带前缀，如 `/api/auth/login`；页面请访问前端的 `http://localhost:5173` |
| 前端页面空白或接口 404 / 500 | 确认后端已成功启动；检查 `hospital-web` 中代理配置（如 `vite.config.*` 的 proxy 目标端口）与后端端口一致；查看浏览器控制台报错 |
| 用 `admin / 123456` 登录失败 | 确认已导入根目录 `init.sql`，演示账号来自脚本里的初始数据 |
| `npm install` 卡住或失败 | 换 npm 镜像源后重试，或删除 `node_modules` 与 lock 文件后重新安装 |
| IDEA 里能连上数据库，后端却报连不上 | IDEA 的 Database 工具与后端是两条独立连接；后端只认 `application.yml` 的配置，且 MySQL 服务必须一直运行 |

### 结束使用

- 后端：在 IDEA 运行窗口点击停止按钮（■）；
- 前端：在对应终端按 `Ctrl + C` 停止；
- MySQL：可保持运行，或在服务管理中停止你的 MySQL 服务。
