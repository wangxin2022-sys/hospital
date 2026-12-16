package org.example.hospital.controller;

import jakarta.annotation.Resource;
import org.example.hospital.common.Result;
import org.example.hospital.entity.*;
import org.example.hospital.service.*;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

/**
 * 首页看板统计：核心指标 + 趋势 + 分布 + 告警 + 最新动态
 */
@RestController
@RequestMapping("/dashboard")
public class DashboardController {

    @Resource private ISysUserService userService;
    @Resource private IDoctorService doctorService;
    @Resource private IDeptService deptService;
    @Resource private IAppointmentService appointmentService;
    @Resource private IMedicineService medicineService;
    @Resource private IMedicalRecordService recordService;
    @Resource private INoticeService noticeService;

    @GetMapping("/stats")
    public Result<Map<String, Object>> stats() {
        Map<String, Object> m = new HashMap<>();

        // 核心指标
        m.put("userCount", userService.count());
        m.put("doctorCount", doctorService.count());
        m.put("appointmentCount", appointmentService.count());
        m.put("medicineCount", medicineService.count());
        m.put("recordCount", recordService.count());

        List<Appointment> apps = appointmentService.lambdaQuery()
                .eq(Appointment::getIsDeleted, 0).list();
        LocalDate today = LocalDate.now();
        m.put("todayAppointmentCount", apps.stream().filter(a -> today.equals(a.getVisitDate())).count());
        m.put("pendingCount", apps.stream().filter(a -> "PENDING".equals(a.getStatus())).count());
        m.put("finishedCount", apps.stream().filter(a -> "FINISHED".equals(a.getStatus())).count());
        m.put("cancelledCount", apps.stream().filter(a -> "CANCELLED".equals(a.getStatus())).count());

        long lowStock = medicineService.lambdaQuery()
                .eq(Medicine::getIsDeleted, 0).lt(Medicine::getStock, 10).count();
        m.put("lowStockCount", lowStock);
        m.put("stockAlertCount", medicineService.lambdaQuery()
                .eq(Medicine::getIsDeleted, 0).le(Medicine::getStock, 5).count());

        // 近 14 天预约趋势（缺失日期补 0）
        Map<LocalDate, Long> byDate = apps.stream()
                .filter(a -> a.getVisitDate() != null)
                .collect(Collectors.groupingBy(Appointment::getVisitDate, Collectors.counting()));
        List<Map<String, Object>> trend = new ArrayList<>();
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("MM-dd");
        for (int i = 13; i >= 0; i--) {
            LocalDate d = today.minusDays(i);
            Map<String, Object> row = new HashMap<>();
            row.put("date", d.format(fmt));
            row.put("count", byDate.getOrDefault(d, 0L));
            trend.add(row);
        }
        m.put("appointmentTrend", trend);

        // 科室预约分布（按医生所属科室归类）
        Map<Long, String> deptNames = deptService.list().stream()
                .filter(d -> d.getId() != null && d.getDeptName() != null)
                .collect(Collectors.toMap(Dept::getId, Dept::getDeptName, (a, b) -> a));
        Map<Long, Long> doctorDept = doctorService.list().stream()
                .filter(d -> d.getId() != null && d.getDeptId() != null)
                .collect(Collectors.toMap(Doctor::getId, Doctor::getDeptId, (a, b) -> a));
        Map<String, Long> deptCount = apps.stream()
                .map(a -> deptNames.getOrDefault(doctorDept.getOrDefault(a.getDoctorId(), -1L), "未分配"))
                .collect(Collectors.groupingBy(name -> name, Collectors.counting()));
        List<Map<String, Object>> deptDist = deptCount.entrySet().stream()
                .sorted((a, b) -> Long.compare(b.getValue(), a.getValue()))
                .map(e -> {
                    Map<String, Object> row = new HashMap<>();
                    row.put("name", e.getKey());
                    row.put("value", e.getValue());
                    return row;
                }).collect(Collectors.toList());
        m.put("deptDistribution", deptDist);

        // 预约状态分布
        Map<String, Long> statusCount = apps.stream()
                .collect(Collectors.groupingBy(a -> a.getStatus() == null ? "UNKNOWN" : a.getStatus(), Collectors.counting()));
        List<Map<String, Object>> statusDist = statusCount.entrySet().stream().map(e -> {
            Map<String, Object> row = new HashMap<>();
            row.put("name", e.getKey());
            row.put("value", e.getValue());
            return row;
        }).collect(Collectors.toList());
        m.put("statusDistribution", statusDist);

        // 库存预警药品（前 5）
        List<Map<String, Object>> lowStockMeds = medicineService.lambdaQuery()
                .eq(Medicine::getIsDeleted, 0).lt(Medicine::getStock, 10)
                .orderByAsc(Medicine::getStock).list()
                .stream().limit(5).map(med -> {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", med.getId());
                    row.put("medName", med.getMedName());
                    row.put("stock", med.getStock());
                    return row;
                }).collect(Collectors.toList());
        m.put("lowStockMedicines", lowStockMeds);

        // 最新公告（置顶优先）
        List<Map<String, Object>> notices = noticeService.lambdaQuery()
                .eq(Notice::getIsDeleted, 0).eq(Notice::getStatus, 1)
                .orderByDesc(Notice::getTopFlag).orderByDesc(Notice::getCreateTime).list()
                .stream().limit(5).map(n -> {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", n.getId());
                    row.put("title", n.getTitle());
                    row.put("publisher", n.getPublisher());
                    row.put("topFlag", n.getTopFlag());
                    row.put("createTime", n.getCreateTime() == null ? "" : n.getCreateTime().toString());
                    return row;
                }).collect(Collectors.toList());
        m.put("notices", notices);

        // 最近预约动态（含学生/医生姓名）
        Map<Long, String> userNames = userService.list().stream()
                .filter(u -> u.getId() != null && u.getRealName() != null)
                .collect(Collectors.toMap(SysUser::getId, SysUser::getRealName, (a, b) -> a));
        Map<Long, String> doctorNames = doctorService.list().stream()
                .filter(d -> d.getId() != null && d.getRealName() != null)
                .collect(Collectors.toMap(Doctor::getId, Doctor::getRealName, (a, b) -> a));
        List<Map<String, Object>> recent = apps.stream()
                .sorted(Comparator.comparing(Appointment::getCreateTime,
                        Comparator.nullsLast(Comparator.reverseOrder())))
                .limit(6).map(a -> {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", a.getId());
                    row.put("studentName", userNames.getOrDefault(a.getUserId(), "-"));
                    row.put("doctorName", doctorNames.getOrDefault(a.getDoctorId(), "-"));
                    row.put("visitDate", a.getVisitDate() == null ? "" : a.getVisitDate().toString());
                    row.put("period", a.getPeriod());
                    row.put("status", a.getStatus());
                    row.put("symptoms", a.getSymptoms());
                    return row;
                }).collect(Collectors.toList());
        m.put("recentAppointments", recent);

        return Result.ok(m);
    }
}
