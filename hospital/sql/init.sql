-- ============================================================
-- 校医院管理系统 数据库初始化脚本
-- MySQL 8.x  |  字符集 utf8mb4  |  2026-12-16
-- 用法：mysql -uroot -p < init.sql  （或用 IDEA / Navicat 执行）
-- ============================================================
CREATE DATABASE IF NOT EXISTS hospital DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE hospital;

-- ---------------------------- 1. 用户表 ----------------------------
DROP TABLE IF EXISTS sys_user;
CREATE TABLE sys_user (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  username    VARCHAR(64)  NOT NULL COMMENT '登录账号（学号/工号）',
  password    VARCHAR(128) NOT NULL COMMENT '密码（示例用明文，生产必须加密）',
  real_name   VARCHAR(64)  NOT NULL COMMENT '姓名',
  role        VARCHAR(20)  NOT NULL DEFAULT 'STUDENT' COMMENT '角色：ADMIN医生STUDENT',
  phone       VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
  gender      VARCHAR(10)  DEFAULT NULL COMMENT '性别',
  dept_id     BIGINT       DEFAULT NULL COMMENT '科室ID（医生所属）',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
  create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  is_deleted  TINYINT      NOT NULL DEFAULT 0 COMMENT '逻辑删除：0否 1是',
  PRIMARY KEY (id),
  UNIQUE KEY uk_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ---------------------------- 2. 科室表 ----------------------------
DROP TABLE IF EXISTS dept;
CREATE TABLE dept (
  id          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键',
  dept_name   VARCHAR(64) NOT NULL COMMENT '科室名称',
  dept_code   VARCHAR(32) DEFAULT NULL COMMENT '科室编码',
  description VARCHAR(255) DEFAULT NULL COMMENT '科室简介',
  sort        INT         DEFAULT 0 COMMENT '排序',
  status      TINYINT     NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
  create_time DATETIME    DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  is_deleted  TINYINT     NOT NULL DEFAULT 0,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='科室表';

-- ---------------------------- 3. 医生表 ----------------------------
DROP TABLE IF EXISTS doctor;
CREATE TABLE doctor (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  user_id     BIGINT       DEFAULT NULL COMMENT '关联用户ID',
  real_name   VARCHAR(64)  NOT NULL COMMENT '医生姓名',
  dept_id     BIGINT       DEFAULT NULL COMMENT '科室ID',
  title       VARCHAR(32)  DEFAULT NULL COMMENT '职称：主任医师/副主任医师/医师',
  specialty   VARCHAR(255) DEFAULT NULL COMMENT '擅长领域',
  introduction VARCHAR(500) DEFAULT NULL COMMENT '简介',
  work_time   VARCHAR(255) DEFAULT NULL COMMENT '出诊时间',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态：1在岗 0停诊',
  create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  is_deleted  TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='医生表';

-- ---------------------------- 4. 预约挂号表 ----------------------------
DROP TABLE IF EXISTS appointment;
CREATE TABLE appointment (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  user_id     BIGINT       NOT NULL COMMENT '学生用户ID',
  doctor_id   BIGINT       NOT NULL COMMENT '医生ID',
  visit_date  DATE         NOT NULL COMMENT '就诊日期',
  period      VARCHAR(20)  NOT NULL COMMENT '时段：上午/下午',
  symptoms    VARCHAR(500) DEFAULT NULL COMMENT '症状描述',
  status      VARCHAR(20)  NOT NULL DEFAULT 'PENDING' COMMENT '状态：PENDING待接诊 FINISHED已完成 CANCELLED已取消',
  create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  is_deleted  TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_user (user_id),
  KEY idx_doctor (doctor_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约挂号表';

-- ---------------------------- 5. 就诊记录表 ----------------------------
DROP TABLE IF EXISTS medical_record;
CREATE TABLE medical_record (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  appointment_id BIGINT    DEFAULT NULL COMMENT '预约ID',
  user_id     BIGINT       NOT NULL COMMENT '学生ID',
  doctor_id   BIGINT       NOT NULL COMMENT '医生ID',
  diagnosis   VARCHAR(500) DEFAULT NULL COMMENT '诊断结果',
  advice      VARCHAR(500) DEFAULT NULL COMMENT '医嘱',
  visit_time  DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '就诊时间',
  create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  is_deleted  TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='就诊记录表';

-- ---------------------------- 6. 药品表 ----------------------------
DROP TABLE IF EXISTS medicine;
CREATE TABLE medicine (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  med_name    VARCHAR(100) NOT NULL COMMENT '药品名称',
  med_code    VARCHAR(32)  DEFAULT NULL COMMENT '药品编码',
  spec        VARCHAR(64)  DEFAULT NULL COMMENT '规格',
  unit        VARCHAR(20)  DEFAULT NULL COMMENT '单位：盒/瓶/片',
  price       DECIMAL(10,2) DEFAULT 0.00 COMMENT '单价',
  stock       INT          NOT NULL DEFAULT 0 COMMENT '库存数量',
  category    VARCHAR(32)  DEFAULT NULL COMMENT '分类：西药/中药/外用',
  manufacturer VARCHAR(100) DEFAULT NULL COMMENT '生产厂家',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
  create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  is_deleted  TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='药品表';

-- ---------------------------- 7. 处方明细表 ----------------------------
DROP TABLE IF EXISTS prescription;
CREATE TABLE prescription (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  record_id   BIGINT       NOT NULL COMMENT '就诊记录ID',
  med_id      BIGINT       NOT NULL COMMENT '药品ID',
  quantity    INT          NOT NULL DEFAULT 1 COMMENT '数量',
  usage_text  VARCHAR(255) DEFAULT NULL COMMENT '用法用量',
  create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
  is_deleted  TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_record (record_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='处方明细表';

-- ---------------------------- 8. 公告表 ----------------------------
DROP TABLE IF EXISTS notice;
CREATE TABLE notice (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  title       VARCHAR(200) NOT NULL COMMENT '标题',
  content     TEXT         COMMENT '内容',
  publisher   VARCHAR(64)  DEFAULT NULL COMMENT '发布人',
  top_flag    TINYINT      NOT NULL DEFAULT 0 COMMENT '是否置顶：1是 0否',
  status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态：1发布 0草稿',
  create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  is_deleted  TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='公告表';

-- ============================================================
-- 初始化数据
-- ============================================================
-- 科室
INSERT INTO dept (dept_name, dept_code, description, sort) VALUES
('内科',   'NK', '常见内科疾病诊断与治疗', 1),
('外科',   'WK', '外科常见疾病与伤口处理', 2),
('眼科',   'YK', '视力检查与眼部疾病', 3),
('耳鼻喉科','EBHK','耳鼻喉常见疾病', 4),
('中医科', 'ZYK', '中医调理与针灸', 5);

-- 用户：密码统一 123456（示例明文，生产必须加密）
INSERT INTO sys_user (username, password, real_name, role, phone, gender, dept_id) VALUES
('admin',   '123456', '系统管理员', 'ADMIN',   '13800000000', '男', NULL),
('d001',    '123456', '张医生',   'DOCTOR', '13800000001', '男', 1),
('d002',    '123456', '李医生',   'DOCTOR', '13800000002', '女', 2),
('d003',    '123456', '王医生',   'DOCTOR', '13800000003', '女', 3),
('20240001','123456', '张三',     'STUDENT','13900000001', '男', NULL),
('20240002','123456', '李四',     'STUDENT','13900000002', '女', NULL);

-- 医生
INSERT INTO doctor (user_id, real_name, dept_id, title, specialty, introduction, work_time) VALUES
(2, '张医生', 1, '主任医师',   '心血管、呼吸道疾病', '从事内科临床工作15年', '周一至周五 上午'),
(3, '李医生', 2, '副主任医师', '外伤处理、外科感染', '从事外科临床工作10年', '周一至周四 下午'),
(4, '王医生', 3, '医师',       '近视防控、结膜炎',   '眼科门诊医师', '周二、周四 上午');

-- 药品
INSERT INTO medicine (med_name, med_code, spec, unit, price, stock, category, manufacturer) VALUES
('感冒灵颗粒', 'M001', '10g*9袋',  '盒', 12.50, 200, '西药', '华润三九'),
('布洛芬缓释胶囊','M002','0.3g*20粒','盒', 18.00, 150, '西药', '中美史克'),
('阿莫西林胶囊', 'M003', '0.25g*24粒','盒', 15.80, 120, '西药', '联邦制药'),
('维生素C片',   'M004', '0.1g*100片','瓶', 8.00,  300, '西药', '华北制药'),
('板蓝根颗粒', 'M005', '10g*20袋', '袋', 16.50, 180, '中药', '白云山'),
('创可贴',     'M006', '100片装',  '盒', 9.90,  500, '外用', '云南白药'),
('红霉素软膏', 'M007', '1%*10g',   '支', 6.50,  250, '外用', '南昌白云');

-- 公告
INSERT INTO notice (title, content, publisher, top_flag) VALUES
('校医院2026年秋季学期就诊须知', '各位同学：本学期校医院门诊时间调整为8:00-17:30，周末正常开诊。请携带校园卡就诊。', '校医院', 1),
('关于流感疫苗接种的通知', '为做好秋冬季流感防控，校医院现提供流感疫苗接种服务，有需要的同学可前往内科登记。', '校医院', 0),
('体检报告领取通知', '2026级新生体检报告已出，请到校医院一楼大厅凭学号领取。', '校医院', 0);
