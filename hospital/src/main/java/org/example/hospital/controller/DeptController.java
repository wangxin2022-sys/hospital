package org.example.hospital.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import jakarta.annotation.Resource;
import org.example.hospital.common.PageResult;
import org.example.hospital.common.Result;
import org.example.hospital.entity.Dept;
import org.example.hospital.service.IDeptService;
import org.springframework.web.bind.annotation.*;

/**
 * Dept 管理
 */
@RestController
@RequestMapping("/dept")
public class DeptController {

    @Resource
    private IDeptService service;

    @GetMapping("/list")
    public Result<PageResult<Dept>> list(@RequestParam(defaultValue = "1") Integer current,
                                         @RequestParam(defaultValue = "10") Integer size,
                                         Dept query) {
        IPage<Dept> page = service.page(new Page<>(current, size));
        return Result.ok(PageResult.of(page));
    }

    @GetMapping("/{id}")
    public Result<Dept> get(@PathVariable Long id) {
        return Result.ok(service.getById(id));
    }

    @PostMapping
    public Result<?> save(@RequestBody Dept entity) {
        service.save(entity);
        return Result.ok();
    }

    @PutMapping
    public Result<?> update(@RequestBody Dept entity) {
        service.updateById(entity);
        return Result.ok();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        service.removeById(id);
        return Result.ok();
    }
}
