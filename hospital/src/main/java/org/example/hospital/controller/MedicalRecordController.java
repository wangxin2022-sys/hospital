package org.example.hospital.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import jakarta.annotation.Resource;
import org.example.hospital.common.PageResult;
import org.example.hospital.common.Result;
import org.example.hospital.entity.Appointment;
import org.example.hospital.entity.MedicalRecord;
import org.example.hospital.service.IAppointmentService;
import org.example.hospital.service.IMedicalRecordService;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;

/**
 * 就诊记录（医生诊断 + 开处方）
 */
@RestController
@RequestMapping("/medicalRecord")
public class MedicalRecordController {

    @Resource
    private IMedicalRecordService service;
    @Resource
    private IAppointmentService appointmentService;

    @GetMapping("/list")
    public Result<PageResult<MedicalRecord>> list(@RequestParam(defaultValue = "1") Integer current,
                                                  @RequestParam(defaultValue = "10") Integer size,
                                                  @RequestParam(required = false) Long userId,
                                                  @RequestParam(required = false) Long doctorId) {
        IPage<MedicalRecord> page = service.page(new Page<>(current, size),
                Wrappers.<MedicalRecord>lambdaQuery()
                        .eq(userId != null, MedicalRecord::getUserId, userId)
                        .eq(doctorId != null, MedicalRecord::getDoctorId, doctorId)
                        .orderByDesc(MedicalRecord::getVisitTime));
        return Result.ok(PageResult.of(page));
    }

    /** 新增就诊记录，同时把对应预约置为已完成 */
    @PostMapping
    public Result<?> save(@RequestBody MedicalRecord entity) {
        if (entity.getVisitTime() == null) {
            entity.setVisitTime(LocalDateTime.now());
        }
        service.save(entity);
        if (entity.getAppointmentId() != null) {
            Appointment a = appointmentService.getById(entity.getAppointmentId());
            if (a != null) {
                a.setStatus("FINISHED");
                appointmentService.updateById(a);
            }
        }
        return Result.ok();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        service.removeById(id);
        return Result.ok();
    }
}
