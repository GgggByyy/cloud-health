package com.healthfamily.controller;

import com.healthfamily.dto.ApiResponse;
import com.healthfamily.dto.ShareRequest;
import com.healthfamily.entity.SharePermission;
import com.healthfamily.service.ShareService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/share")
public class ShareController {

    @Autowired
    private ShareService shareService;

    @PostMapping
    public ApiResponse<SharePermission> share(HttpServletRequest request,
                                               @Valid @RequestBody ShareRequest shareRequest) {
        Long userId = (Long) request.getAttribute("userId");
        SharePermission result = shareService.share(userId, shareRequest);
        return ApiResponse.success(result);
    }

    @GetMapping("/my-shared")
    public ApiResponse<List<SharePermission>> getMyShared(HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        List<SharePermission> list = shareService.getMyShared(userId);
        return ApiResponse.success(list);
    }

    @GetMapping("/shared-to-me")
    public ApiResponse<List<SharePermission>> getSharedToMe(HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        List<SharePermission> list = shareService.getSharedToMe(userId);
        return ApiResponse.success(list);
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> cancel(HttpServletRequest request,
                                     @PathVariable("id") Long shareId) {
        Long userId = (Long) request.getAttribute("userId");
        shareService.cancel(userId, shareId);
        return ApiResponse.success();
    }
}
