package org.example.hospital.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import jakarta.annotation.Resource;
import org.example.hospital.common.PageResult;
import org.example.hospital.common.Result;
import org.example.hospital.entity.Medicine;
import org.example.hospital.service.IMedicineService;
import org.springframework.web.bind.annotation.*;

/**
 * Medicine 管理
 */
@RestController
@RequestMapping("/medicine")
public class MedicineController {

    @Resource
    private IMedicineService service;

    @GetMapping("/list")
    public Result<PageResult<Medicine>> list(@RequestParam(defaultValue = "1") Integer current,
                                         @RequestParam(defaultValue = "10") Integer size,
                                         Medicine query) {
        IPage<Medicine> page = service.page(new Page<>(current, size));
        return Result.ok(PageResult.of(page));
    }

    @GetMapping("/{id}")
    public Result<Medicine> get(@PathVariable Long id) {
        return Result.ok(service.getById(id));
    }

    @PostMapping
    public Result<?> save(@RequestBody Medicine entity) {
        service.save(entity);
        return Result.ok();
    }

    @PutMapping
    public Result<?> update(@RequestBody Medicine entity) {
        service.updateById(entity);
        return Result.ok();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        service.removeById(id);
        return Result.ok();
    }
}
