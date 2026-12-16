package org.example.hospital.common;

import lombok.extern.slf4j.Slf4j;
import org.springframework.validation.BindException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.servlet.resource.NoResourceFoundException;

/**
 * 全局异常处理
 */
@Slf4j
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(BizException.class)
    public Result<?> handleBiz(BizException e) {
        return Result.fail(e.getCode(), e.getMessage());
    }

    @ExceptionHandler(BindException.class)
    public Result<?> handleBind(BindException e) {
        String msg = e.getBindingResult().getFieldErrors().stream()
                .findFirst().map(f -> f.getField() + ": " + f.getDefaultMessage())
                .orElse("参数校验失败");
        return Result.fail(400, msg);
    }

    /** 请求地址写错，例如 /api/dashboard/stats&size=5 少了 ? */
    @ExceptionHandler(NoResourceFoundException.class)
    public Result<?> handleNoResource(NoResourceFoundException e) {
        log.warn("接口不存在：{}", e.getMessage());
        return Result.fail(404, "接口不存在：" + e.getMessage());
    }

    /** 空指针这类没有错误文案的异常，给出可读提示，避免页面只看到 null */
    @ExceptionHandler(NullPointerException.class)
    public Result<?> handleNpe(NullPointerException e) {
        log.error("空指针异常", e);
        return Result.fail("系统异常：存在为空的参数或数据，请检查必填项或查看后端日志");
    }

    @ExceptionHandler(Exception.class)
    public Result<?> handleOther(Exception e) {
        log.error("系统异常", e);
        String msg = e.getMessage();
        if (msg == null || msg.isBlank()) {
            msg = e.getClass().getSimpleName() + "，请查看后端日志";
        }
        return Result.fail("系统异常：" + msg);
    }
}
