package com.healthfamily.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.healthfamily.dto.ApiResponse;
import com.healthfamily.dto.PageResult;
import com.healthfamily.entity.AlertRecord;
import com.healthfamily.service.AlertService;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/alert")
public class AlertController {

    @Autowired
    private AlertService alertService;

    @GetMapping("/list")
    public ApiResponse<PageResult<AlertRecord>> getList(HttpServletRequest request,
                                                     @RequestParam(required = false) Long memberId,
                                                     @RequestParam(required = false) Integer isRead,
                                                     @RequestParam(defaultValue = "1") int page,
                                                     @RequestParam(defaultValue = "10") int size) {
        Long userId = (Long) request.getAttribute("userId");
        Page<AlertRecord> mpPage = alertService.getList(userId, memberId, isRead, page, size);
        return ApiResponse.success(PageResult.from(mpPage));
    }

    @PutMapping("/{id}/read")
    public ApiResponse<Void> markRead(HttpServletRequest request,
                                       @PathVariable("id") Long alertId) {
        Long userId = (Long) request.getAttribute("userId");
        alertService.markRead(userId, alertId);
        return ApiResponse.success();
    }

    @GetMapping("/unread-count")
    public ApiResponse<Long> getUnreadCount(HttpServletRequest request,
                                             @RequestParam(required = false) Long memberId) {
        Long userId = (Long) request.getAttribute("userId");
        long count = alertService.getUnreadCount(userId, memberId);
        return ApiResponse.success(count);
    }
}
