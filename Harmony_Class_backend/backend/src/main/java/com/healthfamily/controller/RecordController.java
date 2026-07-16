package com.healthfamily.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.healthfamily.dto.ApiResponse;
import com.healthfamily.dto.PageResult;
import com.healthfamily.entity.HealthRecord;
import com.healthfamily.service.RecordService;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/record")
public class RecordController {

    @Autowired
    private RecordService recordService;

    @PostMapping
    public ApiResponse<HealthRecord> add(HttpServletRequest request,
                                          @RequestBody HealthRecord record) {
        Long userId = (Long) request.getAttribute("userId");
        HealthRecord result = recordService.add(userId, record);
        return ApiResponse.success(result);
    }

    @GetMapping("/list")
    public ApiResponse<PageResult<HealthRecord>> getList(HttpServletRequest request,
                                                      @RequestParam(required = false) Long memberId,
                                                      @RequestParam(required = false) String recordType,
                                                      @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime startDate,
                                                      @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime endDate,
                                                      @RequestParam(defaultValue = "1") int page,
                                                      @RequestParam(defaultValue = "10") int size) {
        Long userId = (Long) request.getAttribute("userId");
        Page<HealthRecord> mpPage = recordService.getList(userId, memberId, recordType, startDate, endDate, page, size);
        return ApiResponse.success(PageResult.from(mpPage));
    }

    @PutMapping("/{id}")
    public ApiResponse<HealthRecord> update(HttpServletRequest request,
                                             @PathVariable("id") Long recordId,
                                             @RequestBody HealthRecord record) {
        Long userId = (Long) request.getAttribute("userId");
        HealthRecord result = recordService.update(userId, recordId, record);
        return ApiResponse.success(result);
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(HttpServletRequest request,
                                     @PathVariable("id") Long recordId) {
        Long userId = (Long) request.getAttribute("userId");
        recordService.delete(userId, recordId);
        return ApiResponse.success();
    }

    @GetMapping("/stats")
    public ApiResponse<Map<String, Object>> getStats(HttpServletRequest request,
                                                       @RequestParam Long memberId,
                                                       @RequestParam String recordType,
                                                       @RequestParam(defaultValue = "week") String period) {
        Long userId = (Long) request.getAttribute("userId");
        Map<String, Object> stats = recordService.getStats(userId, memberId, recordType, period);
        return ApiResponse.success(stats);
    }
}
