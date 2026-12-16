-- ============================================================
-- 校医院管理系统  演示数据补充脚本（可重复执行）
-- MySQL 8.x  |  在 init.sql 之后执行
-- 说明：业务表(预约/就诊/处方)会先清空再重新生成近三周数据；
--       基础资料(科室/用户/医生/药品/公告)采用"不存在才插入"，不会重复。
-- ============================================================
USE hospital;

-- ---------- 0. 清空业务数据，保证可重复执行 ----------
DELETE FROM prescription;
DELETE FROM medical_record;
DELETE FROM appointment;

-- ---------- 1. 扩充科室 ----------
INSERT INTO dept (dept_name, dept_code, description, sort)
SELECT t.dept_name, t.dept_code, t.description, t.sort
FROM (
  SELECT '儿科'   AS dept_name, 'EK'  AS dept_code, '儿童常见病与保健咨询' AS description, 6 AS sort UNION ALL
  SELECT '皮肤科' AS dept_name, 'PFK' AS dept_code, '皮肤过敏、湿疹与真菌感染诊治' AS description, 7 AS sort
) t
WHERE NOT EXISTS (SELECT 1 FROM dept d WHERE d.dept_name = t.dept_name);

-- ---------- 2. 扩充用户：3 名医生账号 + 12 名学生 ----------
INSERT IGNORE INTO sys_user (username, password, real_name, role, phone, gender, dept_id) VALUES
('d004','123456','赵医生','DOCTOR','13800000004','女',4),
('d005','123456','陈医生','DOCTOR','13800000005','男',5),
('d006','123456','刘医生','DOCTOR','13800000006','女',6),
('20240003','123456','王五','STUDENT','13900000003','男',NULL),
('20240004','123456','赵六','STUDENT','13900000004','女',NULL),
('20240005','123456','孙七','STUDENT','13900000005','男',NULL),
('20240006','123456','周八','STUDENT','13900000006','女',NULL),
('20240007','123456','吴九','STUDENT','13900000007','男',NULL),
('20240008','123456','郑十','STUDENT','13900000008','女',NULL),
('20240009','123456','钱多多','STUDENT','13900000009','男',NULL),
('20240010','123456','冯晴','STUDENT','13900000010','女',NULL),
('20240011','123456','陈晨','STUDENT','13900000011','男',NULL),
('20240012','123456','褚月','STUDENT','13900000012','女',NULL),
('20240013','123456','卫东','STUDENT','13900000013','男',NULL),
('20240014','123456','蒋雨','STUDENT','13900000014','女',NULL);

-- ---------- 3. 扩充医生（关联上面新增的 d004~d006） ----------
INSERT INTO doctor (user_id, real_name, dept_id, title, specialty, introduction, work_time)
SELECT t.user_id, t.real_name, t.dept_id, t.title, t.specialty, t.introduction, t.work_time
FROM (
  SELECT (SELECT id FROM sys_user WHERE username='d004') AS user_id, '赵医生' AS real_name, 4 AS dept_id,
         '医师' AS title, '小儿感冒、腹泻、生长发育咨询' AS specialty,
         '儿科门诊医师，从事儿科临床8年' AS introduction, '周一至周五 全天' AS work_time UNION ALL
  SELECT (SELECT id FROM sys_user WHERE username='d005'), '陈医生', 5,
         '副主任医师', '湿疹、荨麻疹、真菌感染',
         '皮肤科副主任医师，从事皮肤临床12年', '周一、三、五 上午' UNION ALL
  SELECT (SELECT id FROM sys_user WHERE username='d006'), '刘医生', 6,
         '医师', '鼻炎、咽喉炎、中耳炎',
         '耳鼻喉科门诊医师', '周二至周五 下午'
) t
WHERE NOT EXISTS (SELECT 1 FROM doctor d WHERE d.real_name = t.real_name)
  AND t.user_id IS NOT NULL;

-- ---------- 4. 扩充药品（含 2 种低库存用于预警展示） ----------
INSERT INTO medicine (med_name, med_code, spec, unit, price, stock, category, manufacturer)
SELECT t.med_name, t.med_code, t.spec, t.unit, t.price, t.stock, t.category, t.manufacturer
FROM (
  SELECT '连花清瘟胶囊' AS med_name,'M008' AS med_code,'0.35g*24粒' AS spec,'盒' AS unit,19.80 AS price,12 AS stock,'西药' AS category,'以岭药业' AS manufacturer UNION ALL
  SELECT '氯雷他定片','M009','10mg*12片','盒',22.00,8,'西药','拜耳医药' UNION ALL
  SELECT '蒙脱石散','M010','3g*10袋','盒',14.50,6,'西药','博福-益普生' UNION ALL
  SELECT '硝酸甘油片','M011','0.5mg*100片','瓶',28.00,4,'西药','华北制药' UNION ALL
  SELECT '风寒感冒颗粒','M012','8g*10袋','袋',11.00,90,'中药','云南白药' UNION ALL
  SELECT '逍遥丸','M013','200丸','瓶',16.80,75,'中药','九芝堂' UNION ALL
  SELECT '碘伏消毒液','M014','100ml','瓶',7.50,5,'外用','利尔康' UNION ALL
  SELECT '医用外科口罩','M015','50只装','包',15.00,320,'外用','振德医疗'
) t
WHERE NOT EXISTS (SELECT 1 FROM medicine m WHERE m.med_code = t.med_code);

-- ---------- 5. 预约挂号：近 21 天 72 条 ----------
-- 用临时序列表代替 INSERT...WITH（MySQL 8.0.28 不支持 INSERT 前直接跟 WITH）
DROP TEMPORARY TABLE IF EXISTS seq;
CREATE TEMPORARY TABLE seq AS
WITH RECURSIVE cte(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM cte WHERE n < 72)
SELECT n FROM cte;

-- 关键修复：患者必须按角色取真实学生，不能写死 id 区间。
-- 之前写死 5~18，其中 7/8/9 实际是后插入的赵/陈/刘医生，会被错误地当成患者。
DROP TEMPORARY TABLE IF EXISTS student_seq;
CREATE TEMPORARY TABLE student_seq AS
SELECT ROW_NUMBER() OVER (ORDER BY id) AS n, id AS user_id
FROM sys_user
WHERE role = 'STUDENT';

DROP TEMPORARY TABLE IF EXISTS doctor_seq;
CREATE TEMPORARY TABLE doctor_seq AS
SELECT ROW_NUMBER() OVER (ORDER BY id) AS n, id AS doctor_id
FROM doctor;

-- 先取出数量到变量，避免同一临时表在 INSERT...SELECT 中被重复打开（MySQL 1137）
SET @student_count = (SELECT COUNT(*) FROM student_seq);
SET @doctor_count = (SELECT COUNT(*) FROM doctor_seq);

INSERT INTO appointment (user_id, doctor_id, visit_date, period, symptoms, status, create_time)
SELECT
  s.user_id,                                             -- 真实学生 id
  d.doctor_id,                                           -- 真实医生 id
  -- 平方分布：越近的日期预约越密集，趋势图呈自然上升曲线
  DATE_SUB(CURDATE(), INTERVAL FLOOR(POW((seq.n - 1) / 71, 2) * 21) DAY),
  IF(seq.n % 2 = 0, '上午', '下午'),
  ELT(((seq.n - 1) % 8) + 1,
      '发热、咳嗽三天', '头痛、头晕一周', '腹痛、腹泻', '咽喉肿痛',
      '皮肤过敏、红疹', '视力下降', '运动后踝关节疼痛', '失眠、焦虑'),
  -- 状态分布：n%3 与 n%6 互质，可让每位医生都分到待接诊
  CASE WHEN seq.n % 11 = 0 THEN 'CANCELLED'
       WHEN seq.n % 3 = 0 OR seq.n % 7 = 0 THEN 'PENDING'
       ELSE 'FINISHED' END,
  DATE_SUB(NOW(), INTERVAL FLOOR(POW((seq.n - 1) / 71, 2) * 21) DAY)
FROM seq
JOIN student_seq s ON s.n = ((seq.n - 1) % @student_count) + 1
JOIN doctor_seq d ON d.n = ((seq.n - 1) % @doctor_count) + 1;

-- ---------- 6. 就诊记录：为已完成的预约生成 ----------
INSERT INTO medical_record (appointment_id, user_id, doctor_id, diagnosis, advice, visit_time)
SELECT a.id, a.user_id, a.doctor_id,
  ELT(((a.id - 1) % 8) + 1,
      '上呼吸道感染', '紧张性头痛', '急性胃肠炎', '急性咽炎',
      '过敏性皮炎', '视疲劳', '软组织挫伤', '神经衰弱'),
  ELT(((a.id - 1) % 8) + 1,
      '多饮水、注意休息，三日复诊', '规律作息，避免长时间用眼，必要时复诊',
      '清淡饮食，口服补液，症状加重随诊', '含漱液漱口，忌辛辣，一周复诊',
      '避免接触过敏原，外用抗过敏药膏', '注意用眼卫生，每40分钟远眺',
      '24小时内冷敷，限制活动，一周复诊', '调整作息，适度运动，两周复诊'),
  DATE_ADD(a.visit_date, INTERVAL (8 + (a.id % 8)) HOUR)
FROM appointment a
WHERE a.status = 'FINISHED' AND a.is_deleted = 0;

-- ---------- 7. 处方明细：每条就诊记录 1~2 种药 ----------
DROP TEMPORARY TABLE IF EXISTS seq2;
CREATE TEMPORARY TABLE seq2 AS SELECT 1 AS n UNION ALL SELECT 2 AS n;

INSERT INTO prescription (record_id, med_id, quantity, usage_text)
SELECT r.id,
       1 + (((r.id * 3 + s.n) - 1) % 15),
       1 + (r.id % 3),
       ELT((((r.id * 3 + s.n) - 1) % 15) + 1,
           '每日三次，每次一袋，温水冲服', '每日两次，每次一粒，饭后服用',
           '每日三次，每次两粒，饭后服用', '每日一次，每次一片',
           '每日三次，每次一袋', '外用，每日两次，涂抹患处',
           '外用，每日两次', '每日三次，每次两粒',
           '每日一次，每次一片，睡前服用', '每日三次，每次一袋，腹泻时服用',
           '舌下含服，必要时使用', '每日两次，每次八丸',
           '每日两次，每次十丸', '外用消毒，每日2~3次', '按需佩戴')
FROM medical_record r
JOIN seq2 s ON s.n = 1 OR (s.n = 2 AND r.id % 2 = 0);

-- ---------- 8. 补充公告 ----------
INSERT INTO notice (title, content, publisher, top_flag)
SELECT t.title, t.content, t.publisher, t.top_flag
FROM (
  SELECT '校医院开放夜间门诊的通知' AS title,
         '自12月起，内科每周三、周五延长门诊至20:00，方便同学课后就诊。' AS content,
         '校医院' AS publisher, 1 AS top_flag UNION ALL
  SELECT '冬季呼吸道疾病防护指南',
         '近期气温下降，请注意保暖、勤通风、戴口罩。出现发热伴咳嗽请及时到内科就诊。',
         '校医院', 0 UNION ALL
  SELECT '关于药品库存管理的说明',
         '常用药品已补充到位，如需特殊药品请提前与药房联系。',
         '药房', 0
) t
WHERE NOT EXISTS (SELECT 1 FROM notice n WHERE n.title = t.title);

-- ---------- 9. 数据核对 ----------
SELECT 'sys_user' tbl, COUNT(*) n FROM sys_user
UNION ALL SELECT 'dept', COUNT(*) FROM dept
UNION ALL SELECT 'doctor', COUNT(*) FROM doctor
UNION ALL SELECT 'appointment', COUNT(*) FROM appointment
UNION ALL SELECT 'medical_record', COUNT(*) FROM medical_record
UNION ALL SELECT 'prescription', COUNT(*) FROM prescription
UNION ALL SELECT 'medicine', COUNT(*) FROM medicine
UNION ALL SELECT 'notice', COUNT(*) FROM notice;
