package org.example.hospital.controller;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import jakarta.annotation.Resource;
import org.example.hospital.common.Result;
import org.example.hospital.entity.Prescription;
import org.example.hospital.service.IPrescriptionService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 处方明细
 */
@RestController
@RequestMapping("/prescription")
public class PrescriptionController {

    @Resource
    private IPrescriptionService service;

    @GetMapping("/byRecord/{recordId}")
    public Result<List<Prescription>> byRecord(@PathVariable Long recordId) {
        return Result.ok(service.list(Wrappers.<Prescription>lambdaQuery()
                .eq(Prescription::getRecordId, recordId)));
    }

    @PostMapping
    public Result<?> save(@RequestBody Prescription entity) {
        service.save(entity);
        return Result.ok();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        service.removeById(id);
        return Result.ok();
    }
}
