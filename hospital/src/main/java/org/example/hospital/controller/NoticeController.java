package org.example.hospital.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import jakarta.annotation.Resource;
import org.example.hospital.common.PageResult;
import org.example.hospital.common.Result;
import org.example.hospital.entity.Notice;
import org.example.hospital.service.INoticeService;
import org.springframework.web.bind.annotation.*;

/**
 * Notice 管理
 */
@RestController
@RequestMapping("/notice")
public class NoticeController {

    @Resource
    private INoticeService service;

    @GetMapping("/list")
    public Result<PageResult<Notice>> list(@RequestParam(defaultValue = "1") Integer current,
                                         @RequestParam(defaultValue = "10") Integer size,
                                         Notice query) {
        IPage<Notice> page = service.page(new Page<>(current, size));
        return Result.ok(PageResult.of(page));
    }

    @GetMapping("/{id}")
    public Result<Notice> get(@PathVariable Long id) {
        return Result.ok(service.getById(id));
    }

    @PostMapping
    public Result<?> save(@RequestBody Notice entity) {
        service.save(entity);
        return Result.ok();
    }

    @PutMapping
    public Result<?> update(@RequestBody Notice entity) {
        service.updateById(entity);
        return Result.ok();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        service.removeById(id);
        return Result.ok();
    }
}
