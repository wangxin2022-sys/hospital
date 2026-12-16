package org.example.hospital.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import jakarta.annotation.Resource;
import org.example.hospital.common.PageResult;
import org.example.hospital.common.Result;
import org.example.hospital.entity.SysUser;
import org.example.hospital.service.ISysUserService;
import org.springframework.web.bind.annotation.*;

/**
 * SysUser 管理
 */
@RestController
@RequestMapping("/user")
public class SysUserController {

    @Resource
    private ISysUserService service;

    @GetMapping("/list")
    public Result<PageResult<SysUser>> list(@RequestParam(defaultValue = "1") Integer current,
                                         @RequestParam(defaultValue = "10") Integer size,
                                         SysUser query) {
        IPage<SysUser> page = service.page(new Page<>(current, size));
        return Result.ok(PageResult.of(page));
    }

    @GetMapping("/{id}")
    public Result<SysUser> get(@PathVariable Long id) {
        return Result.ok(service.getById(id));
    }

    @PostMapping
    public Result<?> save(@RequestBody SysUser entity) {
        if (entity.getPassword() == null || entity.getPassword().isBlank()) {
            entity.setPassword("123456");
        }
        if (entity.getStatus() == null) {
            entity.setStatus(1);
        }
        service.save(entity);
        return Result.ok();
    }

    @PutMapping
    public Result<?> update(@RequestBody SysUser entity) {
        service.updateById(entity);
        return Result.ok();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        service.removeById(id);
        return Result.ok();
    }
}
