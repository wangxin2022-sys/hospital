package org.example.hospital.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import jakarta.annotation.Resource;
import org.example.hospital.common.PageResult;
import org.example.hospital.common.Result;
import org.example.hospital.entity.Doctor;
import org.example.hospital.service.IDoctorService;
import org.springframework.web.bind.annotation.*;

/**
 * Doctor 管理
 */
@RestController
@RequestMapping("/doctor")
public class DoctorController {

    @Resource
    private IDoctorService service;

    @GetMapping("/list")
    public Result<PageResult<Doctor>> list(@RequestParam(defaultValue = "1") Integer current,
                                         @RequestParam(defaultValue = "10") Integer size,
                                         Doctor query) {
        IPage<Doctor> page = service.page(new Page<>(current, size));
        return Result.ok(PageResult.of(page));
    }

    @GetMapping("/{id}")
    public Result<Doctor> get(@PathVariable Long id) {
        return Result.ok(service.getById(id));
    }

    @PostMapping
    public Result<?> save(@RequestBody Doctor entity) {
        service.save(entity);
        return Result.ok();
    }

    @PutMapping
    public Result<?> update(@RequestBody Doctor entity) {
        service.updateById(entity);
        return Result.ok();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        service.removeById(id);
        return Result.ok();
    }
}
