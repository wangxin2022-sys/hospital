package org.example.hospital.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import jakarta.annotation.Resource;
import org.example.hospital.common.BizException;
import org.example.hospital.common.PageResult;
import org.example.hospital.common.Result;
import org.example.hospital.entity.Appointment;
import org.example.hospital.service.IAppointmentService;
import org.springframework.web.bind.annotation.*;

/**
 * 预约挂号
 */
@RestController
@RequestMapping("/appointment")
public class AppointmentController {

    @Resource
    private IAppointmentService service;

    @GetMapping("/list")
    public Result<PageResult<Appointment>> list(@RequestParam(defaultValue = "1") Integer current,
                                                @RequestParam(defaultValue = "10") Integer size,
                                                @RequestParam(required = false) Long userId,
                                                @RequestParam(required = false) Long doctorId,
                                                @RequestParam(required = false) String status) {
        IPage<Appointment> page = service.page(new Page<>(current, size),
                Wrappers.<Appointment>lambdaQuery()
                        .eq(userId != null, Appointment::getUserId, userId)
                        .eq(doctorId != null, Appointment::getDoctorId, doctorId)
                        .eq(status != null && !status.isBlank(), Appointment::getStatus, status)
                        .orderByDesc(Appointment::getVisitDate));
        return Result.ok(PageResult.of(page));
    }

    @PostMapping
    public Result<?> save(@RequestBody Appointment entity) {
        if (entity.getStatus() == null) {
            entity.setStatus("PENDING");
        }
        service.save(entity);
        return Result.ok();
    }

    /** 完成就诊：状态改为 FINISHED（医生端） */
    @PutMapping("/finish/{id}")
    public Result<?> finish(@PathVariable Long id) {
        Appointment a = service.getById(id);
        if (a == null) {
            throw new BizException("预约不存在");
        }
        a.setStatus("FINISHED");
        service.updateById(a);
        return Result.ok();
    }

    /** 取消预约 */
    @PutMapping("/cancel/{id}")
    public Result<?> cancel(@PathVariable Long id) {
        Appointment a = service.getById(id);
        if (a == null) {
            throw new BizException("预约不存在");
        }
        a.setStatus("CANCELLED");
        service.updateById(a);
        return Result.ok();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        service.removeById(id);
        return Result.ok();
    }
}
