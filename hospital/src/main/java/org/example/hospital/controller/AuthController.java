package org.example.hospital.controller;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import jakarta.annotation.Resource;
import org.example.hospital.common.BizException;
import org.example.hospital.common.Result;
import org.example.hospital.entity.SysUser;
import org.example.hospital.service.ISysUserService;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;
import java.util.Objects;

/**
 * 登录认证
 */
@RestController
@RequestMapping("/auth")
public class AuthController {

    @Resource
    private ISysUserService userService;

    @PostMapping("/login")
    public Result<Map<String, Object>> login(@RequestParam String username,
                                             @RequestParam String password) {
        SysUser user = userService.getOne(Wrappers.<SysUser>lambdaQuery()
                .eq(SysUser::getUsername, username));
        if (user == null || !Objects.equals(user.getPassword(), password)) {
            throw new BizException("账号或密码错误");
        }
        if (user.getStatus() == null || user.getStatus() != 1) {
            throw new BizException("账号已停用");
        }
        // 不返回密码
        user.setPassword(null);
        Map<String, Object> data = new HashMap<>();
        data.put("userInfo", user);
        return Result.ok(data);
    }
}
